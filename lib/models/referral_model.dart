class Referral {
  final String referralId;
  final String referralCode;
  final String referrerId;
  final String refereeId;
  final String? refereeName;
  final String? refereeEmail;
  final String status;
  final ReferralReward? referrerReward;
  final ReferralReward? refereeReward;
  final QualifyingPurchase? qualifyingPurchase;
  final DateTime createdAt;
  final DateTime? completedAt;

  Referral({
    required this.referralId,
    required this.referralCode,
    required this.referrerId,
    required this.refereeId,
    this.refereeName,
    this.refereeEmail,
    required this.status,
    this.referrerReward,
    this.refereeReward,
    this.qualifyingPurchase,
    required this.createdAt,
    this.completedAt,
  });

  factory Referral.fromJson(Map<String, dynamic> json) {
    return Referral(
      referralId: json['_id'] ?? json['referralId'],
      referralCode: json['referralCode'],
      referrerId: json['referrer'] is String
          ? json['referrer']
          : json['referrer']?['_id'] ?? '',
      refereeId: json['referee'] is String
          ? json['referee']
          : json['referee']?['_id'] ?? '',
      refereeName: json['referee'] is Map
          ? '${json['referee']['firstName'] ?? ''} ${json['referee']['lastName'] ?? ''}'.trim()
          : null,
      refereeEmail: json['referee'] is Map ? json['referee']['email'] : null,
      status: json['status'] ?? 'pending',
      referrerReward: json['referrerReward'] != null
          ? ReferralReward.fromJson(json['referrerReward'])
          : null,
      refereeReward: json['refereeReward'] != null
          ? ReferralReward.fromJson(json['refereeReward'])
          : null,
      qualifyingPurchase: json['qualifyingPurchase'] != null
          ? QualifyingPurchase.fromJson(json['qualifyingPurchase'])
          : null,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'])
          : null,
    );
  }

  String get statusDisplay {
    switch (status) {
      case 'pending':
        return 'Pending';
      case 'completed':
        return 'Completed';
      case 'rewarded':
        return 'Rewarded';
      case 'expired':
        return 'Expired';
      default:
        return status;
    }
  }

  bool get isPending => status == 'pending';
  bool get isCompleted => status == 'completed' || status == 'rewarded';
}

class ReferralReward {
  final String type;
  final double? amount;
  final String? voucherType;
  final String? voucherCode;
  final double? discountPercentage;
  final double? maxDiscountAmount;
  final String status;
  final DateTime? issuedAt;
  final DateTime? redeemedAt;

  ReferralReward({
    required this.type,
    this.amount,
    this.voucherType,
    this.voucherCode,
    this.discountPercentage,
    this.maxDiscountAmount,
    required this.status,
    this.issuedAt,
    this.redeemedAt,
  });

  factory ReferralReward.fromJson(Map<String, dynamic> json) {
    return ReferralReward(
      type: json['type'],
      amount: json['amount']?.toDouble(),
      voucherType: json['voucherType'],
      voucherCode: json['voucherCode'],
      discountPercentage: json['discountPercentage']?.toDouble(),
      maxDiscountAmount: json['maxDiscountAmount']?.toDouble(),
      status: json['status'] ?? 'pending',
      issuedAt: json['issuedAt'] != null
          ? DateTime.parse(json['issuedAt'])
          : null,
      redeemedAt: json['redeemedAt'] != null
          ? DateTime.parse(json['redeemedAt'])
          : null,
    );
  }

  String get typeDisplay {
    switch (type) {
      case 'points':
        return 'Loyalty Points';
      case 'voucher':
        return 'Voucher';
      case 'discount':
        return 'Discount';
      case 'cash':
        return 'Cash Reward';
      default:
        return type;
    }
  }

  String get rewardDescription {
    switch (type) {
      case 'points':
        return '${amount?.toInt() ?? 0} points';
      case 'voucher':
        return '\$${amount?.toStringAsFixed(2) ?? '0.00'} ${voucherType ?? 'voucher'}';
      case 'discount':
        return '${discountPercentage?.toStringAsFixed(0) ?? 0}% off';
      case 'cash':
        return '\$${amount?.toStringAsFixed(2) ?? '0.00'}';
      default:
        return 'Reward';
    }
  }
}

class QualifyingPurchase {
  final String purchaseType;
  final double amount;
  final String? purchaseId;
  final DateTime? purchaseDate;

  QualifyingPurchase({
    required this.purchaseType,
    required this.amount,
    this.purchaseId,
    this.purchaseDate,
  });

  factory QualifyingPurchase.fromJson(Map<String, dynamic> json) {
    return QualifyingPurchase(
      purchaseType: json['purchaseType'],
      amount: (json['amount'] ?? 0).toDouble(),
      purchaseId: json['purchaseId'],
      purchaseDate: json['purchaseDate'] != null
          ? DateTime.parse(json['purchaseDate'])
          : null,
    );
  }
}

class ReferralStats {
  final String? referralCode;
  final int totalReferrals;
  final int pendingReferrals;
  final int completedReferrals;
  final double totalRewardsEarned;
  final RewardBreakdown rewardBreakdown;

  ReferralStats({
    this.referralCode,
    required this.totalReferrals,
    required this.pendingReferrals,
    required this.completedReferrals,
    required this.totalRewardsEarned,
    required this.rewardBreakdown,
  });

  factory ReferralStats.fromJson(Map<String, dynamic> json) {
    return ReferralStats(
      referralCode: json['referralCode'],
      totalReferrals: json['totalReferrals'] ?? 0,
      pendingReferrals: json['pendingReferrals'] ?? 0,
      completedReferrals: json['completedReferrals'] ?? 0,
      totalRewardsEarned: (json['totalRewardsEarned'] ?? 0).toDouble(),
      rewardBreakdown: json['rewardBreakdown'] != null
          ? RewardBreakdown.fromJson(json['rewardBreakdown'])
          : RewardBreakdown(points: 0, vouchers: 0, discounts: 0, cash: 0),
    );
  }
}

class RewardBreakdown {
  final int points;
  final int vouchers;
  final int discounts;
  final double cash;

  RewardBreakdown({
    required this.points,
    required this.vouchers,
    required this.discounts,
    required this.cash,
  });

  factory RewardBreakdown.fromJson(Map<String, dynamic> json) {
    return RewardBreakdown(
      points: json['points'] ?? 0,
      vouchers: json['vouchers'] ?? 0,
      discounts: json['discounts'] ?? 0,
      cash: (json['cash'] ?? 0).toDouble(),
    );
  }
}

class ReferralLeaderboardEntry {
  final int rank;
  final String customerId;
  final String customerName;
  final int totalReferrals;
  final double totalRewards;
  final String? tier;

  ReferralLeaderboardEntry({
    required this.rank,
    required this.customerId,
    required this.customerName,
    required this.totalReferrals,
    required this.totalRewards,
    this.tier,
  });

  factory ReferralLeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return ReferralLeaderboardEntry(
      rank: json['rank'] ?? 0,
      customerId: json['customerId'] ?? json['_id'],
      customerName: json['customerName'] ?? 'Unknown',
      totalReferrals: json['totalReferrals'] ?? 0,
      totalRewards: (json['totalRewards'] ?? 0).toDouble(),
      tier: json['tier'],
    );
  }
}
