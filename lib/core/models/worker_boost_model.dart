import 'package:equatable/equatable.dart';

enum WorkerBoostType {
  priorityListing,
  featuredProfile,
  visibilityBoost,
  quickNotify,
  premiumFeatures,
  topBanner,
  urgentRequests,
  extendedProfile,
}

enum BoostLevel {
  basic,
  premium,
  ultimate,
}

class WorkerBoostModel extends Equatable {
  final String id;
  final String workerId;
  final WorkerBoostType type;
  final BoostLevel level;
  final String title;
  final String description;
  final String benefits;
  final int requiredAds;
  final Duration duration;
  final DateTime? activatedAt;
  final DateTime? expiresAt;
  final bool isActive;
  final int adsWatched;
  final Map<String, dynamic>? metadata;

  const WorkerBoostModel({
    required this.id,
    required this.workerId,
    required this.type,
    required this.level,
    required this.title,
    required this.description,
    required this.benefits,
    required this.requiredAds,
    required this.duration,
    this.activatedAt,
    this.expiresAt,
    this.isActive = false,
    this.adsWatched = 0,
    this.metadata,
  });

  bool get isExpired {
    if (expiresAt == null) return false;
    return DateTime.now().isAfter(expiresAt!);
  }

  double get progressPercentage {
    if (requiredAds == 0) return 1.0;
    return (adsWatched / requiredAds).clamp(0.0, 1.0);
  }

  bool get isCompleted {
    return adsWatched >= requiredAds;
  }

  String get iconName {
    switch (type) {
      case WorkerBoostType.priorityListing:
        return '🔝';
      case WorkerBoostType.featuredProfile:
        return '⭐';
      case WorkerBoostType.visibilityBoost:
        return '👀';
      case WorkerBoostType.quickNotify:
        return '⚡';
      case WorkerBoostType.premiumFeatures:
        return '💎';
      case WorkerBoostType.topBanner:
        return '📣';
      case WorkerBoostType.urgentRequests:
        return '🚨';
      case WorkerBoostType.extendedProfile:
        return '📋';
    }
  }

  int get colorValue {
    switch (level) {
      case BoostLevel.basic:
        return 0xFF4CAF50;
      case BoostLevel.premium:
        return 0xFF2196F3;
      case BoostLevel.ultimate:
        return 0xFF9C27B0;
    }
  }

  WorkerBoostModel copyWith({
    String? id,
    String? workerId,
    WorkerBoostType? type,
    BoostLevel? level,
    String? title,
    String? description,
    String? benefits,
    int? requiredAds,
    Duration? duration,
    DateTime? activatedAt,
    DateTime? expiresAt,
    bool? isActive,
    int? adsWatched,
    Map<String, dynamic>? metadata,
  }) {
    return WorkerBoostModel(
      id: id ?? this.id,
      workerId: workerId ?? this.workerId,
      type: type ?? this.type,
      level: level ?? this.level,
      title: title ?? this.title,
      description: description ?? this.description,
      benefits: benefits ?? this.benefits,
      requiredAds: requiredAds ?? this.requiredAds,
      duration: duration ?? this.duration,
      activatedAt: activatedAt ?? this.activatedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      isActive: isActive ?? this.isActive,
      adsWatched: adsWatched ?? this.adsWatched,
      metadata: metadata ?? this.metadata,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'workerId': workerId,
      'type': type.toString().split('.').last,
      'level': level.toString().split('.').last,
      'title': title,
      'description': description,
      'benefits': benefits,
      'requiredAds': requiredAds,
      'duration': duration.inSeconds,
      'activatedAt': activatedAt?.toIso8601String(),
      'expiresAt': expiresAt?.toIso8601String(),
      'isActive': isActive,
      'adsWatched': adsWatched,
      'metadata': metadata,
    };
  }

  @override
  List<Object?> get props => [
        id,
        workerId,
        type,
        level,
        title,
        description,
        benefits,
        requiredAds,
        duration,
        activatedAt,
        expiresAt,
        isActive,
        adsWatched,
        metadata,
      ];
}

class WorkerBoostTemplates {
  static List<Map<String, dynamic>> getAvailableBoosts() {
    return [
      {
        'type': WorkerBoostType.priorityListing,
        'level': BoostLevel.basic,
        'title': 'أولوية القائمة',
        'description': 'اظهر في أول نتائج البحث',
        'benefits': '• ظهور في المقدمة\n• زيادة 300% في المشاهدات\n• المزيد من الطلبات',
        'required_ads': 1,
        'duration_hours': 1,
      },
      {
        'type': WorkerBoostType.featuredProfile,
        'level': BoostLevel.premium,
        'title': 'ملف مميز',
        'description': 'شارة "متميز" وإبراز خاص',
        'benefits': '• شارة ذهبية\n• إطار مميز\n• ثقة أكبر من العملاء',
        'required_ads': 3,
        'duration_hours': 24,
      },
      {
        'type': WorkerBoostType.visibilityBoost,
        'level': BoostLevel.basic,
        'title': 'زيادة الظهور',
        'description': '+50% في نتائج البحث',
        'benefits': '• ظهور أكثر\n• وصول أوسع\n• فرص إضافية',
        'required_ads': 2,
        'duration_hours': 6,
      },
      {
        'type': WorkerBoostType.premiumFeatures,
        'level': BoostLevel.ultimate,
        'title': 'ميزات مميزة',
        'description': 'اكسب ميزات الاشتراك المدفوع',
        'benefits': '• إحصائيات متقدمة\n• دعم فوري\n• أدوات التسويق',
        'required_ads': 5,
        'duration_hours': 48,
      },
      {
        'type': WorkerBoostType.urgentRequests,
        'level': BoostLevel.premium,
        'title': 'أولوية الطلبات العاجلة',
        'description': 'تنبيهات فورية للطلبات المهمة',
        'benefits': '• إشعارات فورية\n• أولوية الرد\n• طلبات عاجلة',
        'required_ads': 3,
        'duration_hours': 12,
      },
    ];
  }
}
