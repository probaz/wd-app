class Booking {
  final String id;
  final String type; // 'gym', 'spa', 'childcare'
  final String title;
  final DateTime dateTime;
  final String? instructor;
  final String? therapist;
  final String? childName;
  final String status; // 'confirmed', 'pending', 'completed', 'cancelled'
  final String? notes;
  final Map<String, dynamic>? metadata;

  Booking({
    required this.id,
    required this.type,
    required this.title,
    required this.dateTime,
    this.instructor,
    this.therapist,
    this.childName,
    required this.status,
    this.notes,
    this.metadata,
  });

  bool get isUpcoming => dateTime.isAfter(DateTime.now()) && status == 'confirmed';
  bool get isPast => dateTime.isBefore(DateTime.now());
  bool get canCancel => isUpcoming && status == 'confirmed';

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'] ?? json['_id'] ?? '',
      type: json['type'] ?? '',
      title: json['title'] ?? '',
      dateTime: DateTime.parse(json['dateTime'] ?? DateTime.now().toString()),
      instructor: json['instructor'],
      therapist: json['therapist'],
      childName: json['childName'],
      status: json['status'] ?? 'pending',
      notes: json['notes'],
      metadata: json['metadata'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'title': title,
      'dateTime': dateTime.toIso8601String(),
      'instructor': instructor,
      'therapist': therapist,
      'childName': childName,
      'status': status,
      'notes': notes,
      'metadata': metadata,
    };
  }

  Booking copyWith({
    String? status,
    String? notes,
    Map<String, dynamic>? metadata,
  }) {
    return Booking(
      id: id,
      type: type,
      title: title,
      dateTime: dateTime,
      instructor: instructor,
      therapist: therapist,
      childName: childName,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      metadata: metadata ?? this.metadata,
    );
  }
}
