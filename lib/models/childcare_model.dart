class EmergencyContact {
  final String name;
  final String relationship;
  final String phone;

  EmergencyContact({
    required this.name,
    required this.relationship,
    required this.phone,
  });

  factory EmergencyContact.fromJson(Map<String, dynamic> json) => EmergencyContact(
        name: json['name'] ?? '',
        relationship: json['relationship'] ?? '',
        phone: json['phone'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'relationship': relationship,
        'phone': phone,
      };
}

class AuthorizedPickupPerson {
  final String name;
  final String relationship;
  final String? phone;
  final bool idVerified;

  AuthorizedPickupPerson({
    required this.name,
    required this.relationship,
    this.phone,
    this.idVerified = false,
  });

  factory AuthorizedPickupPerson.fromJson(Map<String, dynamic> json) => AuthorizedPickupPerson(
        name: json['name'] ?? '',
        relationship: json['relationship'] ?? '',
        phone: json['phone'],
        idVerified: json['idVerified'] ?? false,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'relationship': relationship,
        'phone': phone,
        'idVerified': idVerified,
      };
}

class Child {
  final String id;
  final String childId;
  final String firstName;
  final String lastName;
  final DateTime dateOfBirth;
  final String gender;
  final List<String> allergies;
  final List<String> medicalConditions;
  final List<String> dietaryRestrictions;
  final EmergencyContact? emergencyContact;
  final List<AuthorizedPickupPerson> authorizedPickup;
  final bool indemnityFormSigned;
  final bool photoConsent;
  final String? photoUrl;

  Child({
    required this.id,
    required this.childId,
    required this.firstName,
    required this.lastName,
    required this.dateOfBirth,
    required this.gender,
    this.allergies = const [],
    this.medicalConditions = const [],
    this.dietaryRestrictions = const [],
    this.emergencyContact,
    this.authorizedPickup = const [],
    this.indemnityFormSigned = false,
    this.photoConsent = false,
    this.photoUrl,
  });

  String get displayName {
    final buffer = StringBuffer();
    if (firstName.isNotEmpty) buffer.write(firstName);
    if (lastName.isNotEmpty) {
      if (buffer.isNotEmpty) buffer.write(' ');
      buffer.write(lastName);
    }
    return buffer.isNotEmpty ? buffer.toString() : childId;
  }

  int get age {
    final today = DateTime.now();
    int age = today.year - dateOfBirth.year;
    if (today.month < dateOfBirth.month ||
        (today.month == dateOfBirth.month && today.day < dateOfBirth.day)) {
      age--;
    }
    return age;
  }

  factory Child.fromJson(Map<String, dynamic> json) {
    final childData = json['child'] ?? json;
    final firstName = childData['firstName'] ?? childData['name'] ?? '';
    final lastName = childData['lastName'] ?? childData['surname'] ?? '';

    return Child(
      id: childData['id'] ?? childData['_id'] ?? '',
      childId: childData['childId'] ?? childData['id'] ?? '',
      firstName: firstName,
      lastName: lastName,
      dateOfBirth: DateTime.parse(childData['dateOfBirth'] ?? DateTime.now().toIso8601String()),
      gender: childData['gender'] ?? 'other',
      allergies: _mapStringList(childData['allergies']),
      medicalConditions: _mapStringList(childData['medicalConditions']),
      dietaryRestrictions: _mapStringList(childData['dietaryRestrictions']),
      emergencyContact: childData['emergencyContact'] != null
          ? EmergencyContact.fromJson(childData['emergencyContact'])
          : null,
      authorizedPickup: (childData['authorizedPickup'] as List<dynamic>? ?? [])
          .map((person) => AuthorizedPickupPerson.fromJson(person))
          .toList(),
      indemnityFormSigned: childData['indemnityFormSigned'] ?? false,
      photoConsent: childData['photoConsent'] ?? false,
      photoUrl: childData['photoUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      '_id': id,
      'childId': childId,
      'firstName': firstName,
      'lastName': lastName,
      'dateOfBirth': dateOfBirth.toIso8601String(),
      'gender': gender,
      'allergies': allergies,
      'medicalConditions': medicalConditions,
      'dietaryRestrictions': dietaryRestrictions,
      'emergencyContact': emergencyContact?.toJson(),
      'authorizedPickup': authorizedPickup.map((person) => person.toJson()).toList(),
      'indemnityFormSigned': indemnityFormSigned,
      'photoConsent': photoConsent,
      'photoUrl': photoUrl,
    };
  }

  static List<String> _mapStringList(dynamic value) {
    if (value == null) return [];
    if (value is List) {
      return value.map((e) => e.toString()).where((element) => element.isNotEmpty).toList();
    }
    if (value is String && value.isNotEmpty) {
      return value.split(',').map((e) => e.trim()).where((element) => element.isNotEmpty).toList();
    }
    return [];
  }
}

class ChildcareBooking {
  final String id;
  final String bookingId;
  final String childId;
  final String childName;
  final DateTime date;
  final String scheduledDropOff;
  final String scheduledPickUp;
  final String status;
  final String? checkInTime;
  final String? checkOutTime;
  final double? amountCharged;
  final double? hourlyRate;
  final int? voucherHoursUsed;
  final String? notes;
  final Child? child;
  final Map<String, dynamic>? metadata;

  ChildcareBooking({
    required this.id,
    required this.bookingId,
    required this.childId,
    required this.childName,
    required this.date,
    required this.scheduledDropOff,
    required this.scheduledPickUp,
    required this.status,
    this.checkInTime,
    this.checkOutTime,
    this.amountCharged,
    this.hourlyRate,
    this.voucherHoursUsed,
    this.notes,
    this.child,
    this.metadata,
  });

  DateTime get startTime => _combineTime(date, scheduledDropOff);
  DateTime get endTime => _combineTime(date, scheduledPickUp);

  bool get isUpcoming => startTime.isAfter(DateTime.now());
  bool get isCompleted => status.toLowerCase() == 'checked-out' || status.toLowerCase() == 'completed';

  factory ChildcareBooking.fromJson(Map<String, dynamic> json) {
    final childData = json['child'];
    final embeddedChild = childData is Map<String, dynamic> ? Child.fromJson(childData) : null;
    final parsedDate = DateTime.tryParse(json['date'] ?? '') ?? DateTime.now();

    return ChildcareBooking(
      id: json['id'] ?? json['_id'] ?? '',
      bookingId: json['bookingId'] ?? json['id'] ?? '',
      childId: json['childId'] ?? embeddedChild?.id ?? '',
      childName: json['childName'] ??
          (embeddedChild != null ? embeddedChild.displayName : childData?.toString() ?? ''),
      date: parsedDate,
      scheduledDropOff: json['scheduledDropOff'] ?? json['startTime'] ?? '09:00',
      scheduledPickUp: json['scheduledPickUp'] ?? json['endTime'] ?? '12:00',
      status: (json['status'] ?? 'scheduled').toString().replaceAll('_', '-'),
      checkInTime: json['checkInTime'],
      checkOutTime: json['checkOutTime'],
      amountCharged: (json['amountCharged'] is num) ? (json['amountCharged'] as num).toDouble() : null,
      hourlyRate: (json['hourlyRate'] is num) ? (json['hourlyRate'] as num).toDouble() : null,
      voucherHoursUsed: json['voucherHoursUsed'],
      notes: json['notes'],
      child: embeddedChild,
      metadata: json,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      '_id': id,
      'bookingId': bookingId,
      'childId': childId,
      'childName': childName,
      'date': date.toIso8601String(),
      'scheduledDropOff': scheduledDropOff,
      'scheduledPickUp': scheduledPickUp,
      'status': status,
      'checkInTime': checkInTime,
      'checkOutTime': checkOutTime,
      'amountCharged': amountCharged,
      'hourlyRate': hourlyRate,
      'voucherHoursUsed': voucherHoursUsed,
      'notes': notes,
      'child': child?.toJson(),
      'metadata': metadata,
    };
  }

  static DateTime _combineTime(DateTime base, String time) {
    final timeParts = time.split(':');
    final hours = int.tryParse(timeParts.elementAtOrNull(0) ?? '') ?? 9;
    final minutes = int.tryParse(timeParts.elementAtOrNull(1) ?? '') ?? 0;
    return DateTime(base.year, base.month, base.day, hours, minutes);
  }
}

class Activity {
  final String id;
  final String name;
  final String description;
  final DateTime timestamp;

  Activity({
    required this.id,
    required this.name,
    required this.description,
    required this.timestamp,
  });

  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      id: json['id'] ?? json['_id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      timestamp: DateTime.parse(json['timestamp'] ?? DateTime.now().toString()),
    );
  }
}

extension _ListSafeAccess<T> on List<T> {
  T? elementAtOrNull(int index) {
    if (index < 0 || index >= length) return null;
    return this[index];
  }
}
