class User {
  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final String? phone;
  final String? membershipType;
  final int loyaltyPoints;
  final String? profileImage;
  final String? qrCode;

  User({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.phone,
    this.membershipType,
    this.loyaltyPoints = 0,
    this.profileImage,
    this.qrCode,
  });

  String get fullName => '$firstName $lastName';

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? json['_id'] ?? '',
      email: json['email'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      phone: json['phone'],
      membershipType: json['membershipType'],
      loyaltyPoints: json['loyaltyPoints'] ?? 0,
      profileImage: json['profileImage'],
      qrCode: json['qrCode'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'phone': phone,
      'membershipType': membershipType,
      'loyaltyPoints': loyaltyPoints,
      'profileImage': profileImage,
      'qrCode': qrCode,
    };
  }

  User copyWith({
    String? id,
    String? email,
    String? firstName,
    String? lastName,
    String? phone,
    String? membershipType,
    int? loyaltyPoints,
    String? profileImage,
    String? qrCode,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phone: phone ?? this.phone,
      membershipType: membershipType ?? this.membershipType,
      loyaltyPoints: loyaltyPoints ?? this.loyaltyPoints,
      profileImage: profileImage ?? this.profileImage,
      qrCode: qrCode ?? this.qrCode,
    );
  }
}
