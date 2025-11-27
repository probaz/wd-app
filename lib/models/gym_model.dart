class GymClass {
  final String id;
  final String name;
  final String description;
  final String instructorName;
  final String? instructorId;
  final DateTime startTime;
  final DateTime endTime;
  final int capacity;
  final int enrolled;
  final String difficulty;
  final int duration;
  final String status;
  final String location;
  final List<String> tags;

  GymClass({
    required this.id,
    required this.name,
    required this.description,
    required this.instructorName,
    required this.instructorId,
    required this.startTime,
    required this.endTime,
    required this.capacity,
    required this.enrolled,
    required this.difficulty,
    required this.duration,
    required this.status,
    required this.location,
    required this.tags,
  });

  bool get isFull => capacity > 0 && enrolled >= capacity;
  int get spotsAvailable => capacity > enrolled ? capacity - enrolled : 0;
  bool get isPast => endTime.isBefore(DateTime.now());
  bool get isBookable => status == 'scheduled' && !isFull && !isPast;

  static DateTime _parseDate(dynamic value) {
    if (value == null) {
      return DateTime.now();
    }
    if (value is DateTime) {
      return value;
    }
    return DateTime.tryParse(value.toString()) ?? DateTime.now();
  }

  static String _buildInstructorName(dynamic instructor) {
    if (instructor is Map<String, dynamic>) {
      final firstName = instructor['firstName']?.toString() ?? '';
      final lastName = instructor['lastName']?.toString() ?? '';
      final combined = '$firstName $lastName'.trim();
      if (combined.isNotEmpty) {
        return combined;
      }
      return instructor['email']?.toString() ??
          instructor['position']?.toString() ??
          'TBD Instructor';
    }

    if (instructor != null) {
      final value = instructor.toString();
      if (value.isNotEmpty) {
        return value;
      }
    }
    return 'TBD Instructor';
  }

  factory GymClass.fromJson(Map<String, dynamic> json) {
    final instructor = json['instructor'];
    final start = _parseDate(json['startTime']);
    final end = _parseDate(json['endTime']);
    final inferredDuration = json['duration'] ??
        end.difference(start).inMinutes.abs();

    return GymClass(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      instructorName: _buildInstructorName(instructor),
      instructorId: instructor is Map<String, dynamic>
          ? instructor['_id']?.toString()
          : instructor?.toString(),
      startTime: start,
      endTime: end,
      capacity: (json['capacity'] ?? json['maxParticipants'] ?? 0) is num
          ? (json['capacity'] ?? json['maxParticipants'] ?? 0).round()
          : int.tryParse((json['capacity'] ?? '0').toString()) ?? 0,
      enrolled: (json['enrolled'] ??
              json['enrolledCount'] ??
              json['enrolledMembers'] ??
              json['booked'] ??
              0) is num
          ? (json['enrolled'] ??
                  json['enrolledCount'] ??
                  json['enrolledMembers'] ??
                  json['booked'] ??
                  0)
              .round()
          : int.tryParse(
                  (json['enrolled'] ??
                          json['enrolledCount'] ??
                          json['enrolledMembers'] ??
                          json['booked'] ??
                          '0')
                      .toString()) ??
              0,
      difficulty: json['difficulty']?.toString() ??
          (json['metadata']?['level']?.toString()) ??
          'All Levels',
      duration: inferredDuration is num
          ? inferredDuration.round()
          : int.tryParse(inferredDuration.toString()) ??
              end.difference(start).inMinutes,
      status: json['status']?.toString() ?? 'scheduled',
      location: json['location']?.toString() ?? 'The Ring',
      tags: (json['tags'] as List?)
              ?.map((tag) => tag.toString())
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'instructor': instructorId,
      'instructorName': instructorName,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'capacity': capacity,
      'enrolled': enrolled,
      'difficulty': difficulty,
      'duration': duration,
      'status': status,
      'location': location,
      'tags': tags,
    };
  }
}

class CircuitQueueStatus {
  final int position;
  final int estimatedWaitTime;
  final bool isActive;

  CircuitQueueStatus({
    required this.position,
    required this.estimatedWaitTime,
    required this.isActive,
  });

  factory CircuitQueueStatus.fromJson(Map<String, dynamic> json) {
    return CircuitQueueStatus(
      position: json['position'] ?? 0,
      estimatedWaitTime: json['estimatedWaitTime'] ?? 0,
      isActive: json['isActive'] ?? false,
    );
  }
}
