class Voucher {
  final String voucherId;
  final String customerId;
  final String type; // childcare, spa
  final String source; // gym_membership, premium_membership, purchase, promotion
  final String status; // available, redeemed, expired, cancelled
  final double? value; // For value-based vouchers
  final String? serviceType; // For service-specific vouchers
  final DateTime createdAt;
  final DateTime expiresAt;
  final DateTime? redeemedAt;
  final String? redeemedBy;
  final String? redeemedAtLocation; // spa, childcare
  final String? bookingId; // Linked booking if redeemed
  final bool isTransferable;
  final String? notes;

  Voucher({
    required this.voucherId,
    required this.customerId,
    required this.type,
    required this.source,
    required this.status,
    this.value,
    this.serviceType,
    required this.createdAt,
    required this.expiresAt,
    this.redeemedAt,
    this.redeemedBy,
    this.redeemedAtLocation,
    this.bookingId,
    this.isTransferable = false,
    this.notes,
  });

  factory Voucher.fromJson(Map<String, dynamic> json) {
    return Voucher(
      voucherId: json['voucherId'] as String,
      customerId: json['customerId'] as String,
      type: json['type'] as String,
      source: json['source'] as String,
      status: json['status'] as String,
      value: json['value'] != null ? (json['value'] as num).toDouble() : null,
      serviceType: json['serviceType'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      expiresAt: DateTime.parse(json['expiresAt'] as String),
      redeemedAt: json['redeemedAt'] != null ? DateTime.parse(json['redeemedAt'] as String) : null,
      redeemedBy: json['redeemedBy'] as String?,
      redeemedAtLocation: json['redeemedAtLocation'] as String?,
      bookingId: json['bookingId'] as String?,
      isTransferable: json['isTransferable'] as bool? ?? false,
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'voucherId': voucherId,
      'customerId': customerId,
      'type': type,
      'source': source,
      'status': status,
      'value': value,
      'serviceType': serviceType,
      'createdAt': createdAt.toIso8601String(),
      'expiresAt': expiresAt.toIso8601String(),
      'redeemedAt': redeemedAt?.toIso8601String(),
      'redeemedBy': redeemedBy,
      'redeemedAtLocation': redeemedAtLocation,
      'bookingId': bookingId,
      'isTransferable': isTransferable,
      'notes': notes,
    };
  }

  // Computed properties
  bool get isAvailable => status == 'available' && !isExpired;
  bool get isRedeemed => status == 'redeemed';
  bool get isExpired => DateTime.now().isAfter(expiresAt) && status == 'available';
  bool get isExpiringSoon => expiresAt.difference(DateTime.now()).inDays <= 3 && status == 'available';

  String get displayName {
    if (type == 'childcare') {
      return 'Childcare Voucher - 1 Hour';
    } else if (type == 'spa' && serviceType != null) {
      return 'Spa Voucher - $serviceType';
    } else if (type == 'spa' && value != null) {
      return 'Spa Voucher - \$${value!.toStringAsFixed(2)}';
    } else {
      return 'Voucher';
    }
  }

  String get sourceDisplay {
    switch (source) {
      case 'gym_membership':
        return 'Gym Membership (Daily)';
      case 'premium_membership':
        return 'Premium Membership (Monthly)';
      case 'purchase':
        return 'Purchased';
      case 'promotion':
        return 'Promotional';
      default:
        return source;
    }
  }

  int get daysUntilExpiry => expiresAt.difference(DateTime.now()).inDays;
}

// For grouping vouchers
class VoucherGroup {
  final String type;
  final List<Voucher> vouchers;

  VoucherGroup({
    required this.type,
    required this.vouchers,
  });

  int get availableCount => vouchers.where((v) => v.isAvailable).length;
  int get redeemedCount => vouchers.where((v) => v.isRedeemed).length;
  int get expiredCount => vouchers.where((v) => v.isExpired).length;
}
