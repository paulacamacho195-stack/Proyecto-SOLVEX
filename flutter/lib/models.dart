/// Modelos que reflejan el JSON de la API de Laravel (Resources y controladores).

num _n(Object? v, [num fallback = 0]) {
  if (v is num) return v;
  return num.tryParse('$v') ?? fallback;
}

String _s(Object? v, [String fallback = '']) => v == null ? fallback : '$v';

DateTime? _d(Object? v) => v is String ? DateTime.tryParse(v)?.toLocal() : null;

List<String> _ls(Object? v) => v is List ? v.map((e) => '$e').toList() : <String>[];

/// GET /api/services
class Service {
  final String name;
  final String description;
  final List<String> items;
  final String? image;

  const Service({required this.name, required this.description, required this.items, this.image});

  factory Service.fromJson(Map<String, dynamic> j) => Service(
        name: _s(j['name']),
        description: _s(j['description']),
        items: _ls(j['items']),
        image: j['image'] is String && (j['image'] as String).isNotEmpty ? j['image'] as String : null,
      );
}

/// GET /api/specialists (SpecialistResource)
class Specialist {
  final String id; // TEC-xxxxxx
  final String name;
  final String initials;
  final String phone;
  final String email;
  final String coverage;
  final String specialty;
  final String description;
  final double rating;
  final int reviews;
  final String status; // Disponible | En Ruta | Ocupado
  final List<String> tools;
  final List<String> photos;

  const Specialist({
    required this.id,
    required this.name,
    required this.initials,
    required this.phone,
    required this.email,
    required this.coverage,
    required this.specialty,
    required this.description,
    required this.rating,
    required this.reviews,
    required this.status,
    required this.tools,
    required this.photos,
  });

  factory Specialist.fromJson(Map<String, dynamic> j) {
    final name = _s(j['name']);
    return Specialist(
      id: _s(j['id']),
      name: name,
      initials: _s(j['initials'], name.isNotEmpty ? name.substring(0, 1).toUpperCase() : '?'),
      phone: _s(j['phone']),
      email: _s(j['email']),
      coverage: _s(j['coverage']),
      specialty: _s(j['specialty']),
      description: _s(j['description']),
      rating: _n(j['rating']).toDouble(),
      reviews: _n(j['reviews']).toInt(),
      status: _s(j['status'], 'Disponible'),
      tools: _ls(j['tools']),
      photos: _ls(j['photos']),
    );
  }
}

/// GET /api/reviews
class Review {
  final String name;
  final String initials;
  final int rating;
  final String title;
  final String text;
  final DateTime? date;

  const Review({
    required this.name,
    required this.initials,
    required this.rating,
    required this.title,
    required this.text,
    this.date,
  });

  factory Review.fromJson(Map<String, dynamic> j) => Review(
        name: _s(j['name']),
        initials: _s(j['initials']),
        rating: _n(j['rating']).toInt(),
        title: _s(j['title']),
        text: _s(j['text']),
        date: _d(j['date']),
      );
}

class ChatMessage {
  final String id;
  final String sender; // cliente | técnico
  final String text;
  final DateTime? time;
  final String? attachment;

  const ChatMessage({required this.id, required this.sender, required this.text, this.time, this.attachment});

  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
        id: _s(j['id']),
        sender: _s(j['sender']),
        text: _s(j['text']),
        time: _d(j['time']),
        attachment: j['attachment'] is String && (j['attachment'] as String).isNotEmpty ? j['attachment'] as String : null,
      );
}

/// ServiceRequestResource
class ServiceRequest {
  static const statusPending = 'Pendiente de revisión';
  static const statusTalking = 'En conversación';
  static const statusToConfirm = 'Pendiente de confirmación';
  static const statusAccepted = 'Aceptada';
  static const statusInProgress = 'En proceso';
  static const statusDone = 'Finalizada';
  static const statusCancelled = 'Rechazada o cancelada';

  final String id; // SVX-2026-0152
  final String clientName;
  final String? technicianId;
  final String? technicianName;
  final String service;
  final String description;
  final String address;
  final String contactPhone;
  final String contactEmail;
  final DateTime? createdAt;
  final List<String> photos;
  final String status;
  final List<ChatMessage> messages;
  final String? feedback;

  const ServiceRequest({
    required this.id,
    required this.clientName,
    required this.technicianId,
    required this.technicianName,
    required this.service,
    required this.description,
    required this.address,
    required this.contactPhone,
    required this.contactEmail,
    required this.createdAt,
    required this.photos,
    required this.status,
    required this.messages,
    required this.feedback,
  });

  factory ServiceRequest.fromJson(Map<String, dynamic> j) => ServiceRequest(
        id: _s(j['id']),
        clientName: _s(j['clientName']),
        technicianId: j['technicianId'] as String?,
        technicianName: j['technicianName'] as String?,
        service: _s(j['service']),
        description: _s(j['description']),
        address: _s(j['address']),
        contactPhone: _s(j['contactPhone']),
        contactEmail: _s(j['contactEmail']),
        createdAt: _d(j['createdAt']),
        photos: _ls(j['photos']),
        status: _s(j['status'], statusPending),
        messages: (j['messages'] is List)
            ? (j['messages'] as List).whereType<Map>().map((m) => ChatMessage.fromJson(Map<String, dynamic>.from(m))).toList()
            : <ChatMessage>[],
        feedback: j['feedback'] is String && (j['feedback'] as String).isNotEmpty ? j['feedback'] as String : null,
      );

  bool get isDone => status == statusDone;
  bool get isCancelled => status == statusCancelled;
  bool get isActive => !isDone && !isCancelled;

  /// El cliente puede cancelar mientras el servicio no haya terminado.
  bool get canCancel => status == statusPending || status == statusTalking || status == statusToConfirm || status == statusAccepted;

  bool get canConfirm => status == statusToConfirm;

  /// El chat funciona mientras la solicitud siga abierta.
  bool get canChat => isActive && technicianId != null;
}

/// GET /api/complaints
class Complaint {
  final String id; // PQR-2026-0185
  final String type;
  final String subject;
  final String? order;
  final String status; // Recibido | En revisión | Resuelto
  final DateTime? date;

  const Complaint({
    required this.id,
    required this.type,
    required this.subject,
    required this.order,
    required this.status,
    required this.date,
  });

  factory Complaint.fromJson(Map<String, dynamic> j) => Complaint(
        id: _s(j['id']),
        type: _s(j['type']),
        subject: _s(j['subject']),
        order: j['order'] is String && (j['order'] as String).isNotEmpty ? j['order'] as String : null,
        status: _s(j['status'], 'Recibido'),
        date: _d(j['date']),
      );
}
