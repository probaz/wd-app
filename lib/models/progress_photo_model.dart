// Gym Progress Photo Model
class GymProgressPhoto {
  final String photoId;
  final String customerId;
  final DateTime date;
  final String photoType; // front, back, side, progress
  final String photoUrl;

  // Measurements
  final double? weight;
  final double? bodyFat;
  final double? chest;
  final double? waist;
  final double? hips;
  final double? biceps;
  final double? thighs;

  // Metadata
  final String? notes;
  final bool isPublic;
  final bool hasConsent;
  final DateTime createdAt;

  GymProgressPhoto({
    required this.photoId,
    required this.customerId,
    required this.date,
    required this.photoType,
    required this.photoUrl,
    this.weight,
    this.bodyFat,
    this.chest,
    this.waist,
    this.hips,
    this.biceps,
    this.thighs,
    this.notes,
    this.isPublic = false,
    this.hasConsent = false,
    required this.createdAt,
  });

  factory GymProgressPhoto.fromJson(Map<String, dynamic> json) {
    return GymProgressPhoto(
      photoId: json['_id'] ?? json['photoId'] ?? '',
      customerId: json['customerId'] ?? '',
      date: DateTime.parse(json['date']),
      photoType: json['photoType'] ?? 'progress',
      photoUrl: json['photoUrl'] ?? '',
      weight: json['weight']?.toDouble(),
      bodyFat: json['bodyFat']?.toDouble(),
      chest: json['chest']?.toDouble(),
      waist: json['waist']?.toDouble(),
      hips: json['hips']?.toDouble(),
      biceps: json['biceps']?.toDouble(),
      thighs: json['thighs']?.toDouble(),
      notes: json['notes'],
      isPublic: json['isPublic'] ?? false,
      hasConsent: json['hasConsent'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

// Spa Progress Photo Model
class SpaProgressPhoto {
  final String photoId;
  final String customerId;
  final String sessionId;
  final String treatmentType;
  final String stage; // before, after
  final DateTime capturedAt;

  // Photos for different angles
  final Map<String, String> photos; // angle -> photoUrl

  // Skin Analysis
  final SkinAnalysis? skinAnalysis;

  // Session Info
  final String? therapistId;
  final String? therapistName;
  final List<String> productsUsed;
  final String? therapistNotes;
  final String? sharedNotes;

  // Consent
  final bool hasConsent;
  final bool isVisible;

  final DateTime createdAt;

  SpaProgressPhoto({
    required this.photoId,
    required this.customerId,
    required this.sessionId,
    required this.treatmentType,
    required this.stage,
    required this.capturedAt,
    required this.photos,
    this.skinAnalysis,
    this.therapistId,
    this.therapistName,
    this.productsUsed = const [],
    this.therapistNotes,
    this.sharedNotes,
    this.hasConsent = false,
    this.isVisible = false,
    required this.createdAt,
  });

  factory SpaProgressPhoto.fromJson(Map<String, dynamic> json) {
    final photosMap = <String, String>{};
    if (json['photos'] != null) {
      final photos = json['photos'] as Map<String, dynamic>;
      photos.forEach((key, value) {
        if (value != null) photosMap[key] = value.toString();
      });
    }

    return SpaProgressPhoto(
      photoId: json['_id'] ?? json['photoId'] ?? '',
      customerId: json['customerId'] ?? '',
      sessionId: json['sessionId'] ?? '',
      treatmentType: json['treatmentType'] ?? '',
      stage: json['stage'] ?? 'before',
      capturedAt: DateTime.parse(json['capturedAt']),
      photos: photosMap,
      skinAnalysis: json['skinAnalysis'] != null
          ? SkinAnalysis.fromJson(json['skinAnalysis'])
          : null,
      therapistId: json['therapistId'],
      therapistName: json['therapistName'],
      productsUsed: json['productsUsed'] != null
          ? List<String>.from(json['productsUsed'])
          : [],
      therapistNotes: json['therapistNotes'],
      sharedNotes: json['sharedNotes'],
      hasConsent: json['hasConsent'] ?? false,
      isVisible: json['isVisible'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

class SkinAnalysis {
  final String skinType; // normal, dry, oily, combination, sensitive
  final List<String> concerns;
  final List<String> improvements;
  final String? recommendations;

  // Measurements
  final Map<String, dynamic> measurements;

  SkinAnalysis({
    required this.skinType,
    this.concerns = const [],
    this.improvements = const [],
    this.recommendations,
    this.measurements = const {},
  });

  factory SkinAnalysis.fromJson(Map<String, dynamic> json) {
    return SkinAnalysis(
      skinType: json['skinType'] ?? 'normal',
      concerns: json['concerns'] != null
          ? List<String>.from(json['concerns'])
          : [],
      improvements: json['improvements'] != null
          ? List<String>.from(json['improvements'])
          : [],
      recommendations: json['recommendations'],
      measurements: json['measurements'] ?? {},
    );
  }
}

class ProgressComparison {
  final SpaProgressPhoto? before;
  final SpaProgressPhoto? after;
  final String treatmentType;
  final int sessionCount;
  final DateTime firstSession;
  final DateTime? lastSession;
  final List<String> improvements;

  ProgressComparison({
    this.before,
    this.after,
    required this.treatmentType,
    required this.sessionCount,
    required this.firstSession,
    this.lastSession,
    this.improvements = const [],
  });

  factory ProgressComparison.fromJson(Map<String, dynamic> json) {
    return ProgressComparison(
      before: json['before'] != null
          ? SpaProgressPhoto.fromJson(json['before'])
          : null,
      after: json['after'] != null
          ? SpaProgressPhoto.fromJson(json['after'])
          : null,
      treatmentType: json['treatmentType'] ?? '',
      sessionCount: json['sessionCount'] ?? 0,
      firstSession: DateTime.parse(json['firstSession']),
      lastSession: json['lastSession'] != null
          ? DateTime.parse(json['lastSession'])
          : null,
      improvements: json['improvements'] != null
          ? List<String>.from(json['improvements'])
          : [],
    );
  }

  bool get hasBeforePhoto => before != null;
  bool get hasAfterPhoto => after != null;
  bool get isComplete => hasBeforePhoto && hasAfterPhoto;
}
