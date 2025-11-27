String _asString(dynamic value, [String fallback = '']) {
  if (value == null) return fallback;
  if (value is String) return value;
  return value.toString();
}

double _asDouble(dynamic value, [double fallback = 0.0]) {
  if (value == null) return fallback;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString()) ?? fallback;
}

double? _asNullableDouble(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}

int _asInt(dynamic value, [int fallback = 0]) {
  if (value == null) return fallback;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString()) ?? fallback;
}

DateTime _parseDate(dynamic value, {DateTime? fallback}) {
  if (value == null) return fallback ?? DateTime.now();
  if (value is DateTime) return value;
  if (value is String && value.isNotEmpty) {
    return DateTime.tryParse(value) ?? fallback ?? DateTime.now();
  }
  return fallback ?? DateTime.now();
}

class Membership {
  final String membershipId;
  final String membershipNumber;
  final String userId;
  final String type; // standard, premium
  final String status; // active, inactive, suspended, cancelled
  final DateTime startDate;
  final DateTime? endDate;
  final DateTime renewalDate;
  final double monthlyFee;
  final double? depositAmount;
  final double? depositRefunded;
  final DateTime? depositRefundDate;
  final int consecutiveMonths;
  final Map<String, dynamic>? benefits;
  final String? cancellationReason;
  final DateTime? cancelledAt;
  final List<MembershipHistory> history;

  String get displayId => membershipNumber.isNotEmpty ? membershipNumber : membershipId;

  Membership({
    required this.membershipId,
    required this.membershipNumber,
    required this.userId,
    required this.type,
    required this.status,
    required this.startDate,
    this.endDate,
    required this.renewalDate,
    required this.monthlyFee,
    this.depositAmount,
    this.depositRefunded,
    this.depositRefundDate,
    this.consecutiveMonths = 0,
    this.benefits,
    this.cancellationReason,
    this.cancelledAt,
    this.history = const [],
  });

  factory Membership.fromJson(Map<String, dynamic> json) {
    String _extractUserId(dynamic value) {
      if (value == null) return '';
      if (value is String) return value;
      if (value is Map<String, dynamic>) {
        return (value['_id'] ?? value['id'] ?? value['customerId'] ?? '').toString();
      }
      return value.toString();
    }

    final id = _asString(json['membershipId'] ?? json['_id']);
    final number = _asString(
      json['membershipNumber'] ?? json['membershipCode'] ?? json['membershipId'],
    );

    return Membership(
      membershipId: id,
      membershipNumber: number.isNotEmpty ? number : id,
      userId: _extractUserId(json['userId'] ?? json['customer']),
      type: _asString(json['type'], 'standard'),
      status: _asString(json['status'], 'active'),
      startDate: _parseDate(json['startDate']),
      endDate: json['endDate'] != null ? _parseDate(json['endDate']) : null,
      renewalDate: _parseDate(json['renewalDate'], fallback: DateTime.now().add(const Duration(days: 30))),
      monthlyFee: _asDouble(json['monthlyFee']),
      depositAmount: _asNullableDouble(json['depositAmount']),
      depositRefunded: _asNullableDouble(json['depositRefunded']),
      depositRefundDate: json['depositRefundDate'] != null ? _parseDate(json['depositRefundDate']) : null,
      consecutiveMonths: _asInt(json['consecutiveMonths']),
      benefits: json['benefits'] is Map<String, dynamic>
          ? Map<String, dynamic>.from(json['benefits'] as Map<String, dynamic>)
          : null,
      cancellationReason: _asString(json['cancellationReason']).isNotEmpty ? _asString(json['cancellationReason']) : null,
      cancelledAt: json['cancelledAt'] != null ? _parseDate(json['cancelledAt']) : null,
      history: json['history'] is List
          ? (json['history'] as List).map((h) => MembershipHistory.fromJson(h as Map<String, dynamic>)).toList()
          : [],
    );
  }

  // Computed properties
  bool get isActive => status == 'active';
  bool get isPremium => type == 'premium';
  bool get isStandard => type == 'standard';
  bool get isEligibleForDepositRefund => consecutiveMonths >= 3 && depositAmount != null && depositRefunded == null;
  bool get isDueForRenewal => DateTime.now().isAfter(renewalDate.subtract(const Duration(days: 7)));

  int get daysUntilRenewal => renewalDate.difference(DateTime.now()).inDays;

  String get displayType => type == 'premium' ? 'Premium' : 'Standard';

  String get statusDisplay {
    switch (status) {
      case 'active':
        return 'Active';
      case 'inactive':
        return 'Inactive';
      case 'suspended':
        return 'Suspended';
      case 'cancelled':
        return 'Cancelled';
      default:
        return status;
    }
  }

  List<String> get benefitsList {
    if (benefits == null) return [];
    return (benefits!['list'] as List?)?.map((b) => b.toString()).toList() ?? [];
  }
}

class MembershipHistory {
  final String historyId;
  final String action; // created, renewed, upgraded, downgraded, suspended, reactivated, cancelled
  final DateTime date;
  final String? previousType;
  final String? newType;
  final double? amount;
  final String? notes;
  final String? performedBy;

  MembershipHistory({
    required this.historyId,
    required this.action,
    required this.date,
    this.previousType,
    this.newType,
    this.amount,
    this.notes,
    this.performedBy,
  });

  factory MembershipHistory.fromJson(Map<String, dynamic> json) {
    final previous = _asString(json['previousType']);
    final next = _asString(json['newType']);
    final notes = _asString(json['notes']);
    final actor = _asString(json['performedBy']);

    return MembershipHistory(
      historyId: _asString(json['historyId'] ?? json['_id']),
      action: _asString(json['action'], 'update'),
      date: _parseDate(json['date']),
      previousType: previous.isNotEmpty ? previous : null,
      newType: next.isNotEmpty ? next : null,
      amount: _asNullableDouble(json['amount']),
      notes: notes.isNotEmpty ? notes : null,
      performedBy: actor.isNotEmpty ? actor : null,
    );
  }

  String get displayAction {
    switch (action) {
      case 'created':
        return 'Membership Created';
      case 'renewed':
        return 'Renewed';
      case 'upgraded':
        return 'Upgraded to $newType';
      case 'downgraded':
        return 'Downgraded to $newType';
      case 'suspended':
        return 'Suspended';
      case 'reactivated':
        return 'Reactivated';
      case 'cancelled':
        return 'Cancelled';
      default:
        return action;
    }
  }
}

// Membership upgrade/downgrade options
class MembershipOption {
  final String type;
  final String name;
  final String description;
  final double monthlyFee;
  final double? depositAmount;
  final List<String> benefits;
  final bool recommended;

  MembershipOption({
    required this.type,
    required this.name,
    required this.description,
    required this.monthlyFee,
    this.depositAmount,
    required this.benefits,
    this.recommended = false,
  });

  static List<MembershipOption> getAllOptions() {
    return [
      MembershipOption(
        type: 'standard',
        name: 'Standard Membership',
        description: 'Perfect for regular gym-goers',
        monthlyFee: 50.0,
        depositAmount: 50.0, // Refundable after 3 months
        benefits: [
          'Unlimited gym access',
          'All group classes',
          'Circuit training',
          'Daily 1-hour childcare voucher',
          'Complimentary gloves & wraps',
        ],
      ),
      MembershipOption(
        type: 'premium',
        name: 'Premium Membership',
        description: 'The ultimate wellness experience',
        monthlyFee: 100.0,
        depositAmount: null, // No deposit required
        benefits: [
          'All Standard benefits',
          'No deposit required',
          '2 monthly spa vouchers',
          'Priority class booking',
          'Exclusive events access',
          'Free guest passes (2 per month)',
        ],
        recommended: true,
      ),
    ];
  }
}
