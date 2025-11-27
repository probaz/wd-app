class LoyaltyAccount {
  final String accountId;
  final String userId;
  final int totalPoints;
  final int availablePoints;
  final int redeemedPoints;
  final String tier; // bronze, silver, gold, platinum
  final DateTime createdAt;
  final DateTime? lastActivityAt;

  LoyaltyAccount({
    required this.accountId,
    required this.userId,
    required this.totalPoints,
    required this.availablePoints,
    required this.redeemedPoints,
    required this.tier,
    required this.createdAt,
    this.lastActivityAt,
  });

  factory LoyaltyAccount.fromJson(Map<String, dynamic> json) {
    return LoyaltyAccount(
      accountId: json['_id'] ?? json['accountId'] ?? '',
      userId: json['userId'] ?? '',
      totalPoints: json['totalPoints'] ?? 0,
      availablePoints: json['availablePoints'] ?? 0,
      redeemedPoints: json['redeemedPoints'] ?? 0,
      tier: json['tier'] ?? 'bronze',
      createdAt: DateTime.parse(json['createdAt']),
      lastActivityAt: json['lastActivityAt'] != null
          ? DateTime.parse(json['lastActivityAt'])
          : null,
    );
  }

  String get tierDisplayName {
    switch (tier) {
      case 'bronze':
        return 'Bronze Member';
      case 'silver':
        return 'Silver Member';
      case 'gold':
        return 'Gold Member';
      case 'platinum':
        return 'Platinum Member';
      default:
        return tier;
    }
  }

  int get pointsToNextTier {
    switch (tier) {
      case 'bronze':
        return 500 - totalPoints; // 500 points for silver
      case 'silver':
        return 1000 - totalPoints; // 1000 points for gold
      case 'gold':
        return 2000 - totalPoints; // 2000 points for platinum
      default:
        return 0; // Already at max tier
    }
  }

  String? get nextTier {
    switch (tier) {
      case 'bronze':
        return 'silver';
      case 'silver':
        return 'gold';
      case 'gold':
        return 'platinum';
      default:
        return null;
    }
  }

  bool get canUpgradeTier => pointsToNextTier > 0 && pointsToNextTier <= totalPoints;
}

class LoyaltyTransaction {
  final String transactionId;
  final String accountId;
  final String type; // earn, redeem, adjustment, bonus
  final int points;
  final String description;
  final String? referenceType; // booking, purchase, referral, etc.
  final String? referenceId;
  final DateTime createdAt;

  LoyaltyTransaction({
    required this.transactionId,
    required this.accountId,
    required this.type,
    required this.points,
    required this.description,
    this.referenceType,
    this.referenceId,
    required this.createdAt,
  });

  factory LoyaltyTransaction.fromJson(Map<String, dynamic> json) {
    return LoyaltyTransaction(
      transactionId: json['_id'] ?? json['transactionId'] ?? '',
      accountId: json['accountId'] ?? '',
      type: json['type'] ?? '',
      points: json['points'] ?? 0,
      description: json['description'] ?? '',
      referenceType: json['referenceType'],
      referenceId: json['referenceId'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  bool get isEarned => type == 'earn' || type == 'bonus';
  bool get isRedeemed => type == 'redeem';
}

class RewardOption {
  final String rewardId;
  final String name;
  final String description;
  final int pointsCost;
  final String category; // discount, voucher, upgrade, product
  final String? imageUrl;
  final Map<String, dynamic>? metadata;
  final bool isAvailable;
  final int? stockLimit;
  final int? stockRemaining;

  RewardOption({
    required this.rewardId,
    required this.name,
    required this.description,
    required this.pointsCost,
    required this.category,
    this.imageUrl,
    this.metadata,
    this.isAvailable = true,
    this.stockLimit,
    this.stockRemaining,
  });

  factory RewardOption.fromJson(Map<String, dynamic> json) {
    return RewardOption(
      rewardId: json['_id'] ?? json['rewardId'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      pointsCost: json['pointsCost'] ?? 0,
      category: json['category'] ?? '',
      imageUrl: json['imageUrl'],
      metadata: json['metadata'],
      isAvailable: json['isAvailable'] ?? true,
      stockLimit: json['stockLimit'],
      stockRemaining: json['stockRemaining'],
    );
  }

  bool get isOutOfStock => stockLimit != null && stockRemaining != null && stockRemaining! <= 0;
  bool get isLimitedStock => stockLimit != null && stockRemaining != null && stockRemaining! < 10;
}

class RedemptionResult {
  final bool success;
  final String message;
  final String? redemptionId;
  final int? pointsRedeemed;
  final int? remainingPoints;
  final String? voucherCode;
  final DateTime? expiresAt;

  RedemptionResult({
    required this.success,
    required this.message,
    this.redemptionId,
    this.pointsRedeemed,
    this.remainingPoints,
    this.voucherCode,
    this.expiresAt,
  });

  factory RedemptionResult.fromJson(Map<String, dynamic> json) {
    return RedemptionResult(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      redemptionId: json['redemptionId'],
      pointsRedeemed: json['pointsRedeemed'],
      remainingPoints: json['remainingPoints'],
      voucherCode: json['voucherCode'],
      expiresAt: json['expiresAt'] != null
          ? DateTime.parse(json['expiresAt'])
          : null,
    );
  }
}
