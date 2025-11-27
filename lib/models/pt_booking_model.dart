class PTBooking {
  final String bookingId;
  final String customerId;
  final Trainer trainer;
  final DateTime sessionDate;
  final String startTime;
  final String endTime;
  final int duration;
  final String sessionType;
  final String? goals;
  final PerformanceMetrics? performanceMetrics;
  final double price;
  final double trainerShare;
  final double gymShare;
  final String status;
  final int? loyaltyPointsAwarded;
  final DateTime? checkInTime;
  final DateTime? actualStartTime;
  final DateTime? actualEndTime;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  PTBooking({
    required this.bookingId,
    required this.customerId,
    required this.trainer,
    required this.sessionDate,
    required this.startTime,
    required this.endTime,
    required this.duration,
    required this.sessionType,
    this.goals,
    this.performanceMetrics,
    required this.price,
    required this.trainerShare,
    required this.gymShare,
    required this.status,
    this.loyaltyPointsAwarded,
    this.checkInTime,
    this.actualStartTime,
    this.actualEndTime,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PTBooking.fromJson(Map<String, dynamic> json) {
    return PTBooking(
      bookingId: json['bookingId'] ?? json['_id'],
      customerId: json['customer'] is String
          ? json['customer']
          : json['customer']?['_id'] ?? '',
      trainer: json['trainer'] is Map
          ? Trainer.fromJson(json['trainer'])
          : Trainer(
              trainerId: json['trainer'],
              name: 'Unknown',
              specialties: [],
              rating: 0,
            ),
      sessionDate: DateTime.parse(json['sessionDate']),
      startTime: json['startTime'],
      endTime: json['endTime'],
      duration: json['duration'],
      sessionType: json['sessionType'],
      goals: json['goals'],
      performanceMetrics: json['performanceMetrics'] != null
          ? PerformanceMetrics.fromJson(json['performanceMetrics'])
          : null,
      price: (json['price'] ?? 0).toDouble(),
      trainerShare: (json['trainerShare'] ?? 0).toDouble(),
      gymShare: (json['gymShare'] ?? 0).toDouble(),
      status: json['status'] ?? 'booked',
      loyaltyPointsAwarded: json['loyaltyPointsAwarded'],
      checkInTime: json['checkInTime'] != null
          ? DateTime.parse(json['checkInTime'])
          : null,
      actualStartTime: json['actualStartTime'] != null
          ? DateTime.parse(json['actualStartTime'])
          : null,
      actualEndTime: json['actualEndTime'] != null
          ? DateTime.parse(json['actualEndTime'])
          : null,
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bookingId': bookingId,
      'customer': customerId,
      'trainer': trainer.trainerId,
      'sessionDate': sessionDate.toIso8601String(),
      'startTime': startTime,
      'endTime': endTime,
      'duration': duration,
      'sessionType': sessionType,
      'goals': goals,
      'performanceMetrics': performanceMetrics?.toJson(),
      'price': price,
      'trainerShare': trainerShare,
      'gymShare': gymShare,
      'status': status,
      'loyaltyPointsAwarded': loyaltyPointsAwarded,
      'checkInTime': checkInTime?.toIso8601String(),
      'actualStartTime': actualStartTime?.toIso8601String(),
      'actualEndTime': actualEndTime?.toIso8601String(),
      'notes': notes,
    };
  }

  bool get canCheckIn {
    if (status != 'booked' && status != 'confirmed') return false;

    final now = DateTime.now();
    final sessionDateTime = DateTime(
      sessionDate.year,
      sessionDate.month,
      sessionDate.day,
      int.parse(startTime.split(':')[0]),
      int.parse(startTime.split(':')[1]),
    );

    final checkInWindow = sessionDateTime.subtract(const Duration(minutes: 30));
    return now.isAfter(checkInWindow) && now.isBefore(sessionDateTime.add(const Duration(minutes: 15)));
  }

  bool get canCancel {
    if (status == 'completed' || status == 'cancelled') return false;

    final now = DateTime.now();
    final sessionDateTime = DateTime(
      sessionDate.year,
      sessionDate.month,
      sessionDate.day,
      int.parse(startTime.split(':')[0]),
      int.parse(startTime.split(':')[1]),
    );

    // 24-hour cancellation policy
    return now.isBefore(sessionDateTime.subtract(const Duration(hours: 24)));
  }

  String get statusDisplay {
    switch (status) {
      case 'booked':
        return 'Booked';
      case 'confirmed':
        return 'Confirmed';
      case 'checked_in':
        return 'Checked In';
      case 'in_progress':
        return 'In Progress';
      case 'completed':
        return 'Completed';
      case 'cancelled':
        return 'Cancelled';
      case 'no_show':
        return 'No Show';
      default:
        return status;
    }
  }
}

class Trainer {
  final String trainerId;
  final String name;
  final String? bio;
  final List<String> specialties;
  final List<String>? certifications;
  final double rating;
  final int? totalSessions;
  final String? photoUrl;
  final bool isActive;

  Trainer({
    required this.trainerId,
    required this.name,
    this.bio,
    required this.specialties,
    this.certifications,
    required this.rating,
    this.totalSessions,
    this.photoUrl,
    this.isActive = true,
  });

  factory Trainer.fromJson(Map<String, dynamic> json) {
    return Trainer(
      trainerId: json['_id'] ?? json['trainerId'],
      name: '${json['firstName'] ?? ''} ${json['lastName'] ?? ''}'.trim(),
      bio: json['bio'],
      specialties: List<String>.from(json['specialties'] ?? []),
      certifications: json['certifications'] != null
          ? List<String>.from(json['certifications'])
          : null,
      rating: (json['rating'] ?? 0).toDouble(),
      totalSessions: json['totalSessions'],
      photoUrl: json['photoUrl'],
      isActive: json['isActive'] ?? true,
    );
  }
}

class PerformanceMetrics {
  final int? exercisesCompleted;
  final int? caloriesBurned;
  final List<String>? personalBests;
  final String? trainerNotes;

  PerformanceMetrics({
    this.exercisesCompleted,
    this.caloriesBurned,
    this.personalBests,
    this.trainerNotes,
  });

  factory PerformanceMetrics.fromJson(Map<String, dynamic> json) {
    return PerformanceMetrics(
      exercisesCompleted: json['exercisesCompleted'],
      caloriesBurned: json['caloriesBurned'],
      personalBests: json['personalBests'] != null
          ? List<String>.from(json['personalBests'])
          : null,
      trainerNotes: json['trainerNotes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'exercisesCompleted': exercisesCompleted,
      'caloriesBurned': caloriesBurned,
      'personalBests': personalBests,
      'trainerNotes': trainerNotes,
    };
  }
}

class TrainerAvailability {
  final String trainerId;
  final DateTime date;
  final List<TimeSlot> availableSlots;

  TrainerAvailability({
    required this.trainerId,
    required this.date,
    required this.availableSlots,
  });

  factory TrainerAvailability.fromJson(Map<String, dynamic> json) {
    return TrainerAvailability(
      trainerId: json['trainerId'],
      date: DateTime.parse(json['date']),
      availableSlots: (json['availableSlots'] as List)
          .map((slot) => TimeSlot.fromJson(slot))
          .toList(),
    );
  }
}

class TimeSlot {
  final String startTime;
  final String endTime;
  final bool isAvailable;

  TimeSlot({
    required this.startTime,
    required this.endTime,
    this.isAvailable = true,
  });

  factory TimeSlot.fromJson(Map<String, dynamic> json) {
    return TimeSlot(
      startTime: json['startTime'],
      endTime: json['endTime'],
      isAvailable: json['isAvailable'] ?? true,
    );
  }

  String get displayTime => '$startTime - $endTime';
}
