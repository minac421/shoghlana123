import 'package:equatable/equatable.dart';

/// أنواع المكافآت المختلفة
enum RewardType {
  orderCompleted,    // إكمال طلب
  highRating,        // تقييم عالي (5 نجوم)
  quickResponse,     // الرد السريع
  profileComplete,   // إكمال البروفايل
  videoWatched,      // مشاهدة إعلان فيديو
  dailyLogin,        // تسجيل الدخول اليومي
  referral,          // إحالة مستخدم جديد
  firstOrder,        // أول طلب
  loyaltyBonus,      // مكافأة الولاء
}

/// نموذج المكافأة الواحدة
class RewardModel extends Equatable {
  final String id;
  final String userId;
  final RewardType type;
  final int points;
  final String title;
  final String description;
  final DateTime earnedAt;
  final Map<String, dynamic>? metadata;

  const RewardModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.points,
    required this.title,
    required this.description,
    required this.earnedAt,
    this.metadata,
  });

  factory RewardModel.fromJson(Map<String, dynamic> json) {
    return RewardModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      type: RewardType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
        orElse: () => RewardType.orderCompleted,
      ),
      points: json['points'] as int,
      title: json['title'] as String,
      description: json['description'] as String,
      earnedAt: DateTime.parse(json['earned_at'] as String),
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'type': type.toString().split('.').last,
      'points': points,
      'title': title,
      'description': description,
      'earned_at': earnedAt.toIso8601String(),
      'metadata': metadata,
    };
  }

  RewardModel copyWith({
    String? id,
    String? userId,
    RewardType? type,
    int? points,
    String? title,
    String? description,
    DateTime? earnedAt,
    Map<String, dynamic>? metadata,
  }) {
    return RewardModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      points: points ?? this.points,
      title: title ?? this.title,
      description: description ?? this.description,
      earnedAt: earnedAt ?? this.earnedAt,
      metadata: metadata ?? this.metadata,
    );
  }

  /// الحصول على أيقونة المكافأة
  String get iconPath {
    switch (type) {
      case RewardType.orderCompleted:
        return 'assets/icons/reward_order.png';
      case RewardType.highRating:
        return 'assets/icons/reward_star.png';
      case RewardType.quickResponse:
        return 'assets/icons/reward_speed.png';
      case RewardType.profileComplete:
        return 'assets/icons/reward_profile.png';
      case RewardType.videoWatched:
        return 'assets/icons/reward_video.png';
      case RewardType.dailyLogin:
        return 'assets/icons/reward_login.png';
      case RewardType.referral:
        return 'assets/icons/reward_referral.png';
      case RewardType.firstOrder:
        return 'assets/icons/reward_first.png';
      case RewardType.loyaltyBonus:
        return 'assets/icons/reward_loyalty.png';
    }
  }

  /// لون المكافأة
  int get colorValue {
    switch (type) {
      case RewardType.orderCompleted:
        return 0xFF4CAF50; // أخضر
      case RewardType.highRating:
        return 0xFFFFB300; // ذهبي
      case RewardType.quickResponse:
        return 0xFF2196F3; // أزرق
      case RewardType.profileComplete:
        return 0xFF9C27B0; // بنفسجي
      case RewardType.videoWatched:
        return 0xFFFF5722; // برتقالي
      case RewardType.dailyLogin:
        return 0xFF00BCD4; // سماوي
      case RewardType.referral:
        return 0xFFE91E63; // وردي
      case RewardType.firstOrder:
        return 0xFFFF9800; // برتقالي ذهبي
      case RewardType.loyaltyBonus:
        return 0xFF673AB7; // بنفسجي غامق
    }
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        type,
        points,
        title,
        description,
        earnedAt,
        metadata,
      ];
}

/// نموذج ملخص النقاط والمكافآت للمستخدم
class UserRewardSummary extends Equatable {
  final String userId;
  final int totalPoints;
  final int usedPoints;
  final int availablePoints;
  final int totalRewards;
  final DateTime lastUpdated;
  final List<RewardModel> recentRewards;

  const UserRewardSummary({
    required this.userId,
    required this.totalPoints,
    required this.usedPoints,
    required this.availablePoints,
    required this.totalRewards,
    required this.lastUpdated,
    required this.recentRewards,
  });

  factory UserRewardSummary.fromJson(Map<String, dynamic> json) {
    return UserRewardSummary(
      userId: json['user_id'] as String,
      totalPoints: json['total_points'] as int,
      usedPoints: json['used_points'] as int,
      availablePoints: json['available_points'] as int,
      totalRewards: json['total_rewards'] as int,
      lastUpdated: DateTime.parse(json['last_updated'] as String),
      recentRewards: (json['recent_rewards'] as List)
          .map((reward) => RewardModel.fromJson(reward))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'total_points': totalPoints,
      'used_points': usedPoints,
      'available_points': availablePoints,
      'total_rewards': totalRewards,
      'last_updated': lastUpdated.toIso8601String(),
      'recent_rewards': recentRewards.map((reward) => reward.toJson()).toList(),
    };
  }

  UserRewardSummary copyWith({
    String? userId,
    int? totalPoints,
    int? usedPoints,
    int? availablePoints,
    int? totalRewards,
    DateTime? lastUpdated,
    List<RewardModel>? recentRewards,
  }) {
    return UserRewardSummary(
      userId: userId ?? this.userId,
      totalPoints: totalPoints ?? this.totalPoints,
      usedPoints: usedPoints ?? this.usedPoints,
      availablePoints: availablePoints ?? this.availablePoints,
      totalRewards: totalRewards ?? this.totalRewards,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      recentRewards: recentRewards ?? this.recentRewards,
    );
  }

  @override
  List<Object> get props => [
        userId,
        totalPoints,
        usedPoints,
        availablePoints,
        totalRewards,
        lastUpdated,
        recentRewards,
      ];
} 