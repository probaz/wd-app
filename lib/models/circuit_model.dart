class CircuitSession {
  final String sessionId;
  final String customerId;
  final String customerName;
  final DateTime startTime;
  final DateTime? endTime;
  final String status; // queued, in_progress, completed, cancelled
  final int queuePosition;
  final DateTime? scheduledStartTime;

  // Session data
  final List<CircuitRound> rounds;
  final CircuitSummary? summary;
  final CircuitPerformance? performance;

  // Loyalty
  final int? loyaltyPointsAwarded;

  final DateTime createdAt;

  CircuitSession({
    required this.sessionId,
    required this.customerId,
    required this.customerName,
    required this.startTime,
    this.endTime,
    required this.status,
    this.queuePosition = 0,
    this.scheduledStartTime,
    this.rounds = const [],
    this.summary,
    this.performance,
    this.loyaltyPointsAwarded,
    required this.createdAt,
  });

  factory CircuitSession.fromJson(Map<String, dynamic> json) {
    return CircuitSession(
      sessionId: json['_id'] ?? json['sessionId'] ?? '',
      customerId: json['customerId'] ?? '',
      customerName: json['customerName'] ?? '',
      startTime: DateTime.parse(json['startTime']),
      endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
      status: json['status'] ?? 'queued',
      queuePosition: json['queuePosition'] ?? 0,
      scheduledStartTime: json['scheduledStartTime'] != null
          ? DateTime.parse(json['scheduledStartTime'])
          : null,
      rounds: json['rounds'] != null
          ? (json['rounds'] as List).map((r) => CircuitRound.fromJson(r)).toList()
          : [],
      summary: json['summary'] != null
          ? CircuitSummary.fromJson(json['summary'])
          : null,
      performance: json['performance'] != null
          ? CircuitPerformance.fromJson(json['performance'])
          : null,
      loyaltyPointsAwarded: json['loyaltyPointsAwarded'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Duration? get duration {
    if (endTime != null) {
      return endTime!.difference(startTime);
    }
    return null;
  }

  bool get isCompleted => status == 'completed';
  bool get isInProgress => status == 'in_progress';
  bool get isQueued => status == 'queued';
}

class CircuitRound {
  final int roundNumber;
  final List<CircuitStation> stations;
  final DateTime startTime;
  final DateTime? endTime;

  CircuitRound({
    required this.roundNumber,
    required this.stations,
    required this.startTime,
    this.endTime,
  });

  factory CircuitRound.fromJson(Map<String, dynamic> json) {
    return CircuitRound(
      roundNumber: json['roundNumber'] ?? 0,
      stations: json['stations'] != null
          ? (json['stations'] as List).map((s) => CircuitStation.fromJson(s)).toList()
          : [],
      startTime: DateTime.parse(json['startTime']),
      endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
    );
  }

  Duration? get duration {
    if (endTime != null) {
      return endTime!.difference(startTime);
    }
    return null;
  }
}

class CircuitStation {
  final String stationName;
  final int repetitions;
  final int timeAtStation; // seconds
  final String intensity; // low, medium, high

  CircuitStation({
    required this.stationName,
    required this.repetitions,
    required this.timeAtStation,
    required this.intensity,
  });

  factory CircuitStation.fromJson(Map<String, dynamic> json) {
    return CircuitStation(
      stationName: json['stationName'] ?? '',
      repetitions: json['repetitions'] ?? 0,
      timeAtStation: json['timeAtStation'] ?? 0,
      intensity: json['intensity'] ?? 'medium',
    );
  }
}

class CircuitSummary {
  final int totalRounds;
  final int totalRepetitions;
  final double averageRoundTime; // seconds
  final int totalTimeSeconds;
  final int caloriesBurned;

  CircuitSummary({
    required this.totalRounds,
    required this.totalRepetitions,
    required this.averageRoundTime,
    required this.totalTimeSeconds,
    required this.caloriesBurned,
  });

  factory CircuitSummary.fromJson(Map<String, dynamic> json) {
    return CircuitSummary(
      totalRounds: json['totalRounds'] ?? 0,
      totalRepetitions: json['totalRepetitions'] ?? 0,
      averageRoundTime: (json['averageRoundTime'] ?? 0).toDouble(),
      totalTimeSeconds: json['totalTimeSeconds'] ?? 0,
      caloriesBurned: json['caloriesBurned'] ?? 0,
    );
  }

  String get formattedTotalTime {
    final duration = Duration(seconds: totalTimeSeconds);
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
}

class CircuitPerformance {
  final double repsPerMinute;
  final double consistencyScore; // 0-100
  final double improvementRate; // percentage
  final bool isPersonalBest;

  CircuitPerformance({
    required this.repsPerMinute,
    required this.consistencyScore,
    required this.improvementRate,
    required this.isPersonalBest,
  });

  factory CircuitPerformance.fromJson(Map<String, dynamic> json) {
    return CircuitPerformance(
      repsPerMinute: (json['repsPerMinute'] ?? 0).toDouble(),
      consistencyScore: (json['consistencyScore'] ?? 0).toDouble(),
      improvementRate: (json['improvementRate'] ?? 0).toDouble(),
      isPersonalBest: json['isPersonalBest'] ?? false,
    );
  }
}

class CircuitQueueStatus {
  final int position;
  final int totalInQueue;
  final DateTime? estimatedStartTime;
  final int estimatedWaitMinutes;

  CircuitQueueStatus({
    required this.position,
    required this.totalInQueue,
    this.estimatedStartTime,
    required this.estimatedWaitMinutes,
  });

  factory CircuitQueueStatus.fromJson(Map<String, dynamic> json) {
    return CircuitQueueStatus(
      position: json['position'] ?? 0,
      totalInQueue: json['totalInQueue'] ?? 0,
      estimatedStartTime: json['estimatedStartTime'] != null
          ? DateTime.parse(json['estimatedStartTime'])
          : null,
      estimatedWaitMinutes: json['estimatedWaitMinutes'] ?? 0,
    );
  }
}

class LeaderboardEntry {
  final String customerId;
  final String customerName;
  final String? photoUrl;
  final int rank;
  final dynamic score; // Could be int, double, or Duration
  final String metric; // What is being measured
  final Map<String, dynamic>? additionalStats;

  LeaderboardEntry({
    required this.customerId,
    required this.customerName,
    this.photoUrl,
    required this.rank,
    required this.score,
    required this.metric,
    this.additionalStats,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      customerId: json['customerId'] ?? '',
      customerName: json['customerName'] ?? json['name'] ?? '',
      photoUrl: json['photoUrl'],
      rank: json['rank'] ?? 0,
      score: json['score'],
      metric: json['metric'] ?? '',
      additionalStats: json['stats'],
    );
  }

  bool get isTopThree => rank <= 3;
}

class CustomerRanking {
  final String category; // circuit, gym, spa, loyalty
  final int rank;
  final int totalParticipants;
  final dynamic score;
  final double percentile;

  CustomerRanking({
    required this.category,
    required this.rank,
    required this.totalParticipants,
    required this.score,
    required this.percentile,
  });

  factory CustomerRanking.fromJson(Map<String, dynamic> json) {
    return CustomerRanking(
      category: json['category'] ?? '',
      rank: json['rank'] ?? 0,
      totalParticipants: json['totalParticipants'] ?? 0,
      score: json['score'],
      percentile: (json['percentile'] ?? 0).toDouble(),
    );
  }
}
