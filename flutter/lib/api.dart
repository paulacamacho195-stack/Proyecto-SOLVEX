import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'config.dart';
import 'models.dart';

class ApiException implements Exception {
  final String message;
  final int? status;
  const ApiException(this.message, {this.status});

  @override
  String toString() => message;
}

class SessionUser {
  final String code;
  final String login;
  final String name;
  final String email;
  final String role;
  final String? phone;

  const SessionUser({
    required this.code,
    required this.login,
    required this.name,
    required this.email,
    required this.role,
    this.phone,
  });

  factory SessionUser.fromJson(Map<String, dynamic> json) => SessionUser(
        code: '${json['id']}',
        login: '${json['login']}',
        name: '${json['name']}',
        email: '${json['email']}',
        role: '${json['role']}',
        phone: json['phone'] as String?,
      );
}

typedef ApiResponse = ({int status, Map<String, dynamic> data, Object? raw});

/// Cliente de la API de Laravel (/api). Guarda el token de Sanctum en el telefono.
class Api {
  static const _tokenKey = 'solvex_token';
  static const _timeout = Duration(seconds: 20);
  static const _connectionError =
      'No pudimos conectar con el servidor. Verifica que Laravel esté en ejecución.';

  static String? _token;

  static Future<ApiResponse> _request(String method, String path, {Map<String, dynamic>? body}) async {
    final uri = Uri.parse('${AppConfig.baseUrl}/api$path');
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (_token != null) 'Authorization': 'Bearer $_token',
    };

    try {
      final payload = jsonEncode(body ?? {});
      final http.Response response = switch (method) {
        'GET' => await http.get(uri, headers: headers).timeout(_timeout),
        'PATCH' => await http.patch(uri, headers: headers, body: payload).timeout(_timeout),
        _ => await http.post(uri, headers: headers, body: payload).timeout(_timeout),
      };

      Map<String, dynamic> data = {};
      Object? raw;
      try {
        raw = jsonDecode(utf8.decode(response.bodyBytes));
        if (raw is Map<String, dynamic>) data = raw;
      } catch (_) {
        // respuesta sin JSON
      }
      return (status: response.statusCode, data: data, raw: raw);
    } catch (_) {
      throw const ApiException(_connectionError);
    }
  }

  static String _firstError(Map<String, dynamic> data, String fallback) {
    final errors = data['errors'];
    if (errors is Map && errors.isNotEmpty) {
      final first = errors.values.first;
      if (first is List && first.isNotEmpty) return '${first.first}';
    }
    final message = data['message'];
    if (message is String && message.isNotEmpty) return message;
    return fallback;
  }

  static Future<void> _saveToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  static Future<void> _clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  /// POST /api/auth/login
  static Future<SessionUser> login(String login, String password) async {
    final res = await _request('POST', '/auth/login', body: {'login': login.trim(), 'password': password});
    if (res.status == 200 && res.data['token'] is String) {
      await _saveToken(res.data['token'] as String);
      return SessionUser.fromJson(res.data['user'] as Map<String, dynamic>);
    }
    if (res.status == 422 || res.status == 401) {
      throw const ApiException('Usuario o contraseña incorrectos. Inténtalo nuevamente');
    }
    throw ApiException(_firstError(res.data, 'No pudimos iniciar sesión. Inténtalo nuevamente.'), status: res.status);
  }

  /// POST /api/auth/register  -> devuelve el usuario asignado (CLI-xxxxxx / TEC-xxxxxx)
  static Future<String> register({
    required String role,
    required String name,
    required String email,
    required String phone,
    required String password,
    String? specialty,
  }) async {
    final res = await _request('POST', '/auth/register', body: {
      'role': role,
      'name': name.trim(),
      'email': email.trim(),
      'phone': phone.trim(),
      if (specialty != null && specialty.isNotEmpty) 'specialty': specialty,
      'password': password,
    });
    if (res.status == 201 && res.data['assignedUser'] is String) {
      return res.data['assignedUser'] as String;
    }
    throw ApiException(_firstError(res.data, 'No pudimos crear tu cuenta. Inténtalo nuevamente.'), status: res.status);
  }

  /// POST /api/auth/recover -> correo enmascarado de la cuenta
  static Future<String> recover(String login) async {
    final res = await _request('POST', '/auth/recover', body: {'login': login.trim()});
    if (res.status == 200 && res.data['email'] is String) return res.data['email'] as String;
    if (res.status == 404) {
      throw const ApiException('No encontramos una cuenta asociada a esa identificación.');
    }
    throw ApiException(_firstError(res.data, 'No pudimos validar la cuenta. Inténtalo nuevamente.'), status: res.status);
  }

  // ---------------------------------------------------------------------------
  // Fase 2 - Panel del cliente
  // ---------------------------------------------------------------------------

  /// Lanza ApiException si la respuesta no es exitosa.
  static void _check(ApiResponse res, String fallback, {int ok = 200}) {
    if (res.status == ok || (ok == 200 && res.status == 201)) return;
    if (res.status == 401) throw ApiException('Tu sesión expiró. Inicia sesión nuevamente.', status: 401);
    throw ApiException(_firstError(res.data, fallback), status: res.status);
  }

  /// Acepta una lista directa o un objeto {"data": [...]}.
  static List<Map<String, dynamic>> _asList(Object? raw) {
    Object? list = raw;
    if (raw is Map && raw['data'] is List) list = raw['data'];
    if (list is! List) return [];
    return list.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
  }

  static Map<String, dynamic> _asMap(ApiResponse res) {
    final data = res.data['data'];
    return data is Map ? Map<String, dynamic>.from(data) : res.data;
  }

  /// GET /api/services (publico)
  static Future<List<Service>> services() async {
    final res = await _request('GET', '/services');
    _check(res, 'No pudimos cargar los servicios.');
    return _asList(res.raw).map(Service.fromJson).toList();
  }

  /// GET /api/specialists?specialty=Gas
  static Future<List<Specialist>> specialists({String? specialty}) async {
    final query = (specialty == null || specialty == 'Todas') ? '' : '?specialty=${Uri.encodeQueryComponent(specialty)}';
    final res = await _request('GET', '/specialists$query');
    _check(res, 'No pudimos cargar los especialistas.');
    return _asList(res.raw).map(Specialist.fromJson).toList();
  }

  /// GET /api/reviews?technician=TEC-0241
  static Future<List<Review>> reviews({String? technician}) async {
    final query = technician == null ? '' : '?technician=${Uri.encodeQueryComponent(technician)}';
    final res = await _request('GET', '/reviews$query');
    _check(res, 'No pudimos cargar las reseñas.');
    return _asList(res.raw).map(Review.fromJson).toList();
  }

  /// GET /api/service-requests (las del cliente)
  static Future<List<ServiceRequest>> serviceRequests() async {
    final res = await _request('GET', '/service-requests');
    _check(res, 'No pudimos cargar tus solicitudes.');
    return _asList(res.raw).map(ServiceRequest.fromJson).toList();
  }

  /// GET /api/service-requests/{code}
  static Future<ServiceRequest> serviceRequest(String code) async {
    final res = await _request('GET', '/service-requests/${Uri.encodeComponent(code)}');
    _check(res, 'No pudimos cargar la solicitud.');
    return ServiceRequest.fromJson(_asMap(res));
  }

  /// POST /api/service-requests
  static Future<ServiceRequest> createServiceRequest({
    required String technician,
    required String service,
    required String description,
    required String address,
    required double latitude,
    required double longitude,
    String? contactPhone,
    String? contactEmail,
    List<String> photos = const [],
  }) async {
    final res = await _request('POST', '/service-requests', body: {
      'technician': technician,
      'service': service,
      'description': description.trim(),
      'address': address.trim(),
      'location': [latitude, longitude],
      if (contactPhone != null && contactPhone.trim().isNotEmpty) 'contact_phone': contactPhone.trim(),
      if (contactEmail != null && contactEmail.trim().isNotEmpty) 'contact_email': contactEmail.trim(),
      if (photos.isNotEmpty) 'photos': photos,
    });
    _check(res, 'No pudimos crear la solicitud. Inténtalo nuevamente.', ok: 201);
    return ServiceRequest.fromJson(_asMap(res));
  }

  /// PATCH /api/service-requests/{code}/status
  static Future<ServiceRequest> updateRequestStatus(String code, String status) async {
    final res = await _request('PATCH', '/service-requests/${Uri.encodeComponent(code)}/status', body: {'status': status});
    _check(res, 'No pudimos actualizar el estado.');
    return ServiceRequest.fromJson(_asMap(res));
  }

  /// PATCH /api/service-requests/{code}/feedback
  static Future<ServiceRequest> sendFeedback(String code, String feedback) async {
    final res = await _request('PATCH', '/service-requests/${Uri.encodeComponent(code)}/feedback', body: {'feedback': feedback.trim()});
    _check(res, 'No pudimos guardar tu opinión.');
    return ServiceRequest.fromJson(_asMap(res));
  }

  /// POST /api/service-requests/{code}/messages
  static Future<ServiceRequest> sendMessage(String code, String text) async {
    final res = await _request('POST', '/service-requests/${Uri.encodeComponent(code)}/messages', body: {'text': text.trim()});
    _check(res, 'No pudimos enviar el mensaje.', ok: 201);
    return ServiceRequest.fromJson(_asMap(res));
  }

  /// POST /api/reviews
  static Future<void> createReview({
    required int rating,
    required String comment,
    String? title,
    String? technician,
    String? serviceRequest,
  }) async {
    final res = await _request('POST', '/reviews', body: {
      'rating': rating,
      'comment': comment.trim(),
      if (title != null && title.trim().isNotEmpty) 'title': title.trim(),
      if (technician != null) 'technician': technician,
      if (serviceRequest != null) 'service_request': serviceRequest,
    });
    _check(res, 'No pudimos guardar tu calificación.', ok: 201);
  }

  /// GET /api/complaints ("mis radicados")
  static Future<List<Complaint>> complaints() async {
    final res = await _request('GET', '/complaints');
    _check(res, 'No pudimos cargar tus radicados.');
    return _asList(res.raw).map(Complaint.fromJson).toList();
  }

  /// POST /api/complaints
  static Future<Complaint> createComplaint({
    required String type,
    required String subject,
    required String details,
    String? order,
  }) async {
    final res = await _request('POST', '/complaints', body: {
      'type': type,
      'subject': subject.trim(),
      'details': details.trim(),
      if (order != null && order.trim().isNotEmpty) 'order': order.trim(),
    });
    _check(res, 'No pudimos radicar tu solicitud.', ok: 201);
    return Complaint.fromJson(res.data);
  }

  /// Recupera la sesion guardada (si el token sigue siendo valido).
  static Future<SessionUser?> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    if (token == null) return null;
    _token = token;
    try {
      final res = await _request('GET', '/auth/me');
      if (res.status == 200) return SessionUser.fromJson(res.data['data'] as Map<String, dynamic>);
      if (res.status == 401) await _clearToken();
    } catch (_) {
      // sin conexion: se mantiene el token para el siguiente intento
    }
    return null;
  }

  static Future<void> logout() async {
    try {
      await _request('POST', '/auth/logout');
    } catch (_) {
      // aun sin conexion se cierra la sesion local
    }
    await _clearToken();
  }
}
