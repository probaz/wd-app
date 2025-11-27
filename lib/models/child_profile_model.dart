class ChildProfile {
  final String childId;
  final String parentId;
  final String firstName;
  final String lastName;
  final DateTime dateOfBirth;
  final String? gender;
  final String? photoUrl;

  // Medical Information
  final List<String> allergies;
  final List<String> medications;
  final String? medicalConditions;
  final String? doctorName;
  final String? doctorPhone;
  final String? bloodType;

  // Emergency Contacts
  final List<EmergencyContact> emergencyContacts;

  // Authorized Persons for Pickup
  final List<AuthorizedPerson> authorizedPersons;

  // Dietary Information
  final List<String> dietaryRestrictions;
  final String? foodPreferences;

  // Additional Notes
  final String? specialNeeds;
  final String? behavioralNotes;
  final String? additionalInfo;

  // Timestamps
  final DateTime createdAt;
  final DateTime? updatedAt;

  ChildProfile({
    required this.childId,
    required this.parentId,
    required this.firstName,
    required this.lastName,
    required this.dateOfBirth,
    this.gender,
    this.photoUrl,
    this.allergies = const [],
    this.medications = const [],
    this.medicalConditions,
    this.doctorName,
    this.doctorPhone,
    this.bloodType,
    this.emergencyContacts = const [],
    this.authorizedPersons = const [],
    this.dietaryRestrictions = const [],
    this.foodPreferences,
    this.specialNeeds,
    this.behavioralNotes,
    this.additionalInfo,
    required this.createdAt,
    this.updatedAt,
  });

  String get fullName => '$firstName $lastName';

  int get age {
    final today = DateTime.now();
    int age = today.year - dateOfBirth.year;
    if (today.month < dateOfBirth.month ||
        (today.month == dateOfBirth.month && today.day < dateOfBirth.day)) {
      age--;
    }
    return age;
  }

  bool get hasAllergies => allergies.isNotEmpty;
  bool get hasMedications => medications.isNotEmpty;
  bool get hasDietaryRestrictions => dietaryRestrictions.isNotEmpty;
  bool get hasSpecialNeeds => specialNeeds != null && specialNeeds!.isNotEmpty;

  factory ChildProfile.fromJson(Map<String, dynamic> json) {
    return ChildProfile(
      childId: json['_id'] ?? json['childId'] ?? '',
      parentId: json['parentId'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      dateOfBirth: DateTime.parse(json['dateOfBirth']),
      gender: json['gender'],
      photoUrl: json['photoUrl'],
      allergies: json['allergies'] != null
          ? List<String>.from(json['allergies'])
          : [],
      medications: json['medications'] != null
          ? List<String>.from(json['medications'])
          : [],
      medicalConditions: json['medicalConditions'],
      doctorName: json['doctorName'],
      doctorPhone: json['doctorPhone'],
      bloodType: json['bloodType'],
      emergencyContacts: json['emergencyContacts'] != null
          ? (json['emergencyContacts'] as List)
              .map((e) => EmergencyContact.fromJson(e))
              .toList()
          : [],
      authorizedPersons: json['authorizedPersons'] != null
          ? (json['authorizedPersons'] as List)
              .map((e) => AuthorizedPerson.fromJson(e))
              .toList()
          : [],
      dietaryRestrictions: json['dietaryRestrictions'] != null
          ? List<String>.from(json['dietaryRestrictions'])
          : [],
      foodPreferences: json['foodPreferences'],
      specialNeeds: json['specialNeeds'],
      behavioralNotes: json['behavioralNotes'],
      additionalInfo: json['additionalInfo'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'childId': childId,
      'parentId': parentId,
      'firstName': firstName,
      'lastName': lastName,
      'dateOfBirth': dateOfBirth.toIso8601String(),
      'gender': gender,
      'photoUrl': photoUrl,
      'allergies': allergies,
      'medications': medications,
      'medicalConditions': medicalConditions,
      'doctorName': doctorName,
      'doctorPhone': doctorPhone,
      'bloodType': bloodType,
      'emergencyContacts': emergencyContacts.map((e) => e.toJson()).toList(),
      'authorizedPersons': authorizedPersons.map((e) => e.toJson()).toList(),
      'dietaryRestrictions': dietaryRestrictions,
      'foodPreferences': foodPreferences,
      'specialNeeds': specialNeeds,
      'behavioralNotes': behavioralNotes,
      'additionalInfo': additionalInfo,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}

class EmergencyContact {
  final String contactId;
  final String name;
  final String relationship;
  final String phone;
  final String? alternatePhone;
  final String? email;
  final bool isPrimary;

  EmergencyContact({
    required this.contactId,
    required this.name,
    required this.relationship,
    required this.phone,
    this.alternatePhone,
    this.email,
    this.isPrimary = false,
  });

  factory EmergencyContact.fromJson(Map<String, dynamic> json) {
    return EmergencyContact(
      contactId: json['_id'] ?? json['contactId'] ?? '',
      name: json['name'] ?? '',
      relationship: json['relationship'] ?? '',
      phone: json['phone'] ?? '',
      alternatePhone: json['alternatePhone'],
      email: json['email'],
      isPrimary: json['isPrimary'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'contactId': contactId,
      'name': name,
      'relationship': relationship,
      'phone': phone,
      'alternatePhone': alternatePhone,
      'email': email,
      'isPrimary': isPrimary,
    };
  }
}

class AuthorizedPerson {
  final String personId;
  final String name;
  final String relationship;
  final String phone;
  final String? email;
  final String? photoUrl;
  final String? idNumber; // ID/License number for verification
  final bool canPickup;
  final bool canAuthorizeEmergency;
  final String? notes;
  final DateTime addedAt;
  final bool isVerified;

  AuthorizedPerson({
    required this.personId,
    required this.name,
    required this.relationship,
    required this.phone,
    this.email,
    this.photoUrl,
    this.idNumber,
    this.canPickup = true,
    this.canAuthorizeEmergency = false,
    this.notes,
    required this.addedAt,
    this.isVerified = false,
  });

  factory AuthorizedPerson.fromJson(Map<String, dynamic> json) {
    return AuthorizedPerson(
      personId: json['_id'] ?? json['personId'] ?? '',
      name: json['name'] ?? '',
      relationship: json['relationship'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'],
      photoUrl: json['photoUrl'],
      idNumber: json['idNumber'],
      canPickup: json['canPickup'] ?? true,
      canAuthorizeEmergency: json['canAuthorizeEmergency'] ?? false,
      notes: json['notes'],
      addedAt: DateTime.parse(json['addedAt'] ?? DateTime.now().toIso8601String()),
      isVerified: json['isVerified'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'personId': personId,
      'name': name,
      'relationship': relationship,
      'phone': phone,
      'email': email,
      'photoUrl': photoUrl,
      'idNumber': idNumber,
      'canPickup': canPickup,
      'canAuthorizeEmergency': canAuthorizeEmergency,
      'notes': notes,
      'addedAt': addedAt.toIso8601String(),
      'isVerified': isVerified,
    };
  }
}

class PickupRecord {
  final String recordId;
  final String childId;
  final String pickedUpBy;
  final String pickedUpByName;
  final DateTime pickupTime;
  final String? verificationMethod; // id_check, pin, biometric
  final String? staffMemberId;
  final String? staffMemberName;
  final String? notes;
  final String? photoUrl; // Photo taken during pickup for security

  PickupRecord({
    required this.recordId,
    required this.childId,
    required this.pickedUpBy,
    required this.pickedUpByName,
    required this.pickupTime,
    this.verificationMethod,
    this.staffMemberId,
    this.staffMemberName,
    this.notes,
    this.photoUrl,
  });

  factory PickupRecord.fromJson(Map<String, dynamic> json) {
    return PickupRecord(
      recordId: json['_id'] ?? json['recordId'] ?? '',
      childId: json['childId'] ?? '',
      pickedUpBy: json['pickedUpBy'] ?? '',
      pickedUpByName: json['pickedUpByName'] ?? '',
      pickupTime: DateTime.parse(json['pickupTime']),
      verificationMethod: json['verificationMethod'],
      staffMemberId: json['staffMemberId'],
      staffMemberName: json['staffMemberName'],
      notes: json['notes'],
      photoUrl: json['photoUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'recordId': recordId,
      'childId': childId,
      'pickedUpBy': pickedUpBy,
      'pickedUpByName': pickedUpByName,
      'pickupTime': pickupTime.toIso8601String(),
      'verificationMethod': verificationMethod,
      'staffMemberId': staffMemberId,
      'staffMemberName': staffMemberName,
      'notes': notes,
      'photoUrl': photoUrl,
    };
  }
}
