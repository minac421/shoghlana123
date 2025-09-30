import 'package:flutter/material.dart';
import 'package:equatable/equatable.dart';

/// أنواع الشارات المختلفة للصنايعية
enum BadgeType {
  expert,           // خبير - أكثر من 100 طلب مكتمل
  trusted,          // موثوق - تقييم أعلى من 4.5 مع 50+ طلب
  featured,         // متميز - أعلى المقيمين في المنطقة
  fastResponse,     // سريع الاستجابة - متوسط رد أقل من 30 دقيقة
  topRated,         // الأعلى تقييماً - تقييم 4.8+
  monthlyStart,     // نجم الشهر - الأفضل هذا الشهر
  verified,         // مُتحقق منه - مستندات معتمدة
  professional,     // محترف - شهادات مهنية
  loyal,            // مخلص - أكثر من سنة في التطبيق
  adSupporter,      // داعم الإعلانات - يشاهد الإعلانات بانتظام
}

/// مستوى الشارة
enum BadgeLevel {
  bronze,   // برونزي
  silver,   // فضي  
  gold,     // ذهبي
  platinum, // بلاتيني
}

/// نموذج الشارة
class BadgeModel extends Equatable {
  final String id;
  final BadgeType type;
  final BadgeLevel level;
  final String title;
  final String description;
  final String iconPath;
  final Color color;
  final DateTime earnedAt;
  final Map<String, dynamic>? criteria; // معايير الحصول على الشارة
  final bool isActive;
  final DateTime? expiryDate; // بعض الشارات مؤقتة

  const BadgeModel({
    required this.id,
    required this.type,
    required this.level,
    required this.title,
    required this.description,
    required this.iconPath,
    required this.color,
    required this.earnedAt,
    this.criteria,
    this.isActive = true,
    this.expiryDate,
  });

  factory BadgeModel.fromJson(Map<String, dynamic> json) {
    return BadgeModel(
      id: json['id'] as String,
      type: BadgeType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
        orElse: () => BadgeType.verified,
      ),
      level: BadgeLevel.values.firstWhere(
        (e) => e.toString().split('.').last == json['level'],
        orElse: () => BadgeLevel.bronze,
      ),
      title: json['title'] as String,
      description: json['description'] as String,
      iconPath: json['icon_path'] as String,
      color: Color(json['color'] as int),
      earnedAt: DateTime.parse(json['earned_at'] as String),
      criteria: json['criteria'] as Map<String, dynamic>?,
      isActive: json['is_active'] as bool? ?? true,
      expiryDate: json['expiry_date'] != null 
          ? DateTime.parse(json['expiry_date'] as String) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.toString().split('.').last,
      'level': level.toString().split('.').last,
      'title': title,
      'description': description,
      'icon_path': iconPath,
      'color': color.value,
      'earned_at': earnedAt.toIso8601String(),
      'criteria': criteria,
      'is_active': isActive,
      'expiry_date': expiryDate?.toIso8601String(),
    };
  }

  /// تحقق من انتهاء صلاحية الشارة
  bool get isExpired {
    if (expiryDate == null) return false;
    return DateTime.now().isAfter(expiryDate!);
  }

  /// الحصول على أيقونة الشارة
  IconData get iconData {
    switch (type) {
      case BadgeType.expert:
        return Icons.psychology;
      case BadgeType.trusted:
        return Icons.verified_user;
      case BadgeType.featured:
        return Icons.star;
      case BadgeType.fastResponse:
        return Icons.flash_on;
      case BadgeType.topRated:
        return Icons.thumb_up;
      case BadgeType.monthlyStart:
        return Icons.emoji_events;
      case BadgeType.verified:
        return Icons.verified;
      case BadgeType.professional:
        return Icons.school;
      case BadgeType.loyal:
        return Icons.favorite;
      case BadgeType.adSupporter:
        return Icons.visibility;
    }
  }

  /// الحصول على نص مختصر للشارة
  String get shortTitle {
    switch (type) {
      case BadgeType.expert:
        return 'خبير';
      case BadgeType.trusted:
        return 'موثوق';
      case BadgeType.featured:
        return 'متميز';
      case BadgeType.fastResponse:
        return 'سريع';
      case BadgeType.topRated:
        return 'مُقيم عالياً';
      case BadgeType.monthlyStart:
        return 'نجم الشهر';
      case BadgeType.verified:
        return 'مُتحقق';
      case BadgeType.professional:
        return 'محترف';
      case BadgeType.loyal:
        return 'مخلص';
      case BadgeType.adSupporter:
        return 'داعم';
    }
  }

  @override
  List<Object?> get props => [
        id,
        type,
        level,
        title,
        description,
        iconPath,
        color,
        earnedAt,
        criteria,
        isActive,
        expiryDate,
      ];
}

/// معايير الحصول على الشارات
class BadgeCriteria {
  static Map<BadgeType, Map<String, dynamic>> getCriteria() {
    return {
      BadgeType.expert: {
        'completed_orders': 100,
        'description': 'أكمل 100 طلب أو أكثر',
      },
      BadgeType.trusted: {
        'rating': 4.5,
        'completed_orders': 50,
        'description': 'تقييم 4.5+ مع 50 طلب مكتمل',
      },
      BadgeType.featured: {
        'rating': 4.8,
        'completed_orders': 30,
        'location_rank': 5, // ضمن أفضل 5 في المنطقة
        'description': 'ضمن أفضل 5 صنايعية في منطقتك',
      },
      BadgeType.fastResponse: {
        'avg_response_time': 30, // بالدقائق
        'description': 'متوسط استجابة أقل من 30 دقيقة',
      },
      BadgeType.topRated: {
        'rating': 4.8,
        'completed_orders': 20,
        'description': 'تقييم 4.8+ مع 20 طلب على الأقل',
      },
      BadgeType.monthlyStart: {
        'monthly_rank': 1,
        'description': 'الأفضل هذا الشهر في منطقتك',
        'duration_days': 30, // مؤقتة لشهر
      },
      BadgeType.verified: {
        'documents_verified': true,
        'description': 'مستندات مُتحقق منها',
      },
      BadgeType.professional: {
        'certificates': 1,
        'description': 'شهادة مهنية معتمدة',
      },
      BadgeType.loyal: {
        'days_active': 365,
        'description': 'أكثر من سنة في التطبيق',
      },
      BadgeType.adSupporter: {
        'ads_watched': 50,
        'description': 'شاهد 50 إعلان أو أكثر',
      },
    };
  }
}

/// widget لعرض الشارة
class BadgeWidget extends StatelessWidget {
  final BadgeModel badge;
  final double size;
  final bool showTitle;

  const BadgeWidget({
    Key? key,
    required this.badge,
    this.size = 24,
    this.showTitle = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (badge.isExpired) {
      return const SizedBox.shrink();
    }

    return Tooltip(
      message: badge.description,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: size * 0.25,
          vertical: size * 0.15,
        ),
        decoration: BoxDecoration(
          color: badge.color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(size * 0.6),
          border: Border.all(color: badge.color, width: 0.8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              badge.iconData,
              size: size * 0.7,
              color: badge.color,
            ),
            if (showTitle) ...[
              SizedBox(width: size * 0.15),
              Flexible(
                child: Text(
                  badge.shortTitle,
                  style: TextStyle(
                    color: badge.color,
                    fontSize: size * 0.5,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Widget لعرض مجموعة شارات
class BadgeListWidget extends StatelessWidget {
  final List<BadgeModel> badges;
  final int maxVisible;
  final double size;

  const BadgeListWidget({
    Key? key,
    required this.badges,
    this.maxVisible = 3,
    this.size = 20,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final activeBadges = badges.where((b) => !b.isExpired).toList();
    if (activeBadges.isEmpty) return const SizedBox.shrink();

    final visibleBadges = activeBadges.take(maxVisible).toList();
    final remainingCount = activeBadges.length - maxVisible;

    return Container(
      height: size * 1.5,
      child: Row(
        children: [
          Expanded(
            child: Wrap(
              spacing: 2,
              runSpacing: 2,
              children: [
                ...visibleBadges.map((badge) => BadgeWidget(
                      badge: badge,
                      size: size,
                      showTitle: true,
                    )),
                if (remainingCount > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '+$remainingCount',
                      style: TextStyle(
                        fontSize: size * 0.5,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
} 