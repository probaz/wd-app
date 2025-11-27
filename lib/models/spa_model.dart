class Treatment {
  final String id;
  final String name;
  final String description;
  final double price;
  final int duration;
  final String category;
  final List<String> benefits;
  final String? image;

  Treatment({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.duration,
    required this.category,
    this.benefits = const [],
    this.image,
  });

  factory Treatment.fromJson(Map<String, dynamic> json) {
    final pricing = json['pricing'] ?? {};
    final duration = json['duration'] ?? pricing['duration'] ?? 60;
    final priceValue = json['price'] ??
        pricing['memberPrice'] ??
        pricing['basePrice'] ??
        0;

    List<String> extractBenefits(dynamic benefits) {
      if (benefits is List) {
        return benefits.map((item) => item.toString()).toList();
      }
      return [];
    }

    return Treatment(
      id: json['id'] ?? json['_id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: (priceValue as num).toDouble(),
      duration: duration is int ? duration : int.tryParse(duration.toString()) ?? 60,
      category: json['category'] ?? json['subcategory'] ?? '',
      benefits: extractBenefits(json['benefits']),
      image: json['image'] ??
          (json['images'] is List && json['images'].isNotEmpty
              ? json['images'][0]['url']
              : null),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'duration': duration,
      'category': category,
      'benefits': benefits,
      'image': image,
    };
  }
}

class Therapist {
  final String id;
  final String name;
  final String specialization;
  final int experience;
  final double rating;
  final String? image;
  final bool isAvailable;

  Therapist({
    required this.id,
    required this.name,
    required this.specialization,
    required this.experience,
    this.rating = 5.0,
    this.image,
    this.isAvailable = true,
  });

  factory Therapist.fromJson(Map<String, dynamic> json) {
    final firstName = json['firstName'] ?? '';
    final lastName = json['lastName'] ?? '';
    final fullName = json['name'] ?? '$firstName $lastName'.trim();
    return Therapist(
      id: json['id'] ?? json['_id'] ?? '',
      name: fullName.isNotEmpty ? fullName : 'Therapist',
      specialization: json['specialization'] ?? json['position'] ?? 'Therapist',
      experience: json['experienceYears'] ?? json['experience'] ?? 0,
      rating: (json['rating'] ?? 5.0).toDouble(),
      image: json['image'] ?? json['profileImage'],
      isAvailable: json['isAvailable'] ?? json['hasActiveSchedule'] ?? true,
    );
  }
}

class SpaBooking {
  final String id;
  final String treatmentId;
  final String treatmentName;
  final String therapistId;
  final String therapistName;
  final DateTime dateTime;
  final int duration;
  final double price;
  final String status;
  final String? notes;

  SpaBooking({
    required this.id,
    required this.treatmentId,
    required this.treatmentName,
    required this.therapistId,
    required this.therapistName,
    required this.dateTime,
    required this.duration,
    required this.price,
    required this.status,
    this.notes,
  });

  factory SpaBooking.fromJson(Map<String, dynamic> json) {
    return SpaBooking(
      id: json['id'] ?? json['_id'] ?? '',
      treatmentId: json['treatmentId'] ?? json['treatment']?['_id'] ?? '',
      treatmentName: json['treatmentName'] ?? json['treatment']?['name'] ?? '',
      therapistId: json['therapistId'] ?? json['therapist']?['_id'] ?? '',
      therapistName: json['therapistName'] ?? json['therapist']?['name'] ?? '',
      dateTime: DateTime.parse(json['dateTime'] ?? DateTime.now().toString()),
      duration: json['duration'] ?? 60,
      price: (json['price'] ?? 0).toDouble(),
      status: json['status'] ?? 'pending',
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      '_id': id,
      'treatmentId': treatmentId,
      'treatmentName': treatmentName,
      'therapistId': therapistId,
      'therapistName': therapistName,
      'dateTime': dateTime.toIso8601String(),
      'duration': duration,
      'price': price,
      'status': status,
      'notes': notes,
    };
  }
}
