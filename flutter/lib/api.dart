import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'config.dart';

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

typedef ApiResponse = ({int status, Map<String, dynamic> data});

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
      final http.Response response = method == 'GET'
          ? await http.get(uri, headers: headers).timeout(_timeout)
          : await http.post(uri, headers: headers, body: jsonEncode(body ?? {})).timeout(_timeout);

      Map<String, dynamic> data = {};
      try {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is Map<String, dynamic>) data = decoded;
      } catch (_) {
        // respuesta sin JSON
      }
      return (status: response.statusCode, data: data);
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
