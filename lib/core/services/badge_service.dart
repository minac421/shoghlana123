import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/badge_model.dart';
import '../models/reward_model.dart';
import 'reward_service.dart';

/// خدمة إدارة الشارات للصنايعية
class BadgeService {
  static BadgeService? _instance;
  static BadgeService get instance => _instance ??= BadgeService._();
  BadgeService._();

  static const String _badgesKey = 'worker_badges';
  static const String _statsKey = 'worker_stats';
  
  final Uuid _uuid = const Uuid();

  /// منح شارة جديدة للصنايعي
  Future<BadgeModel?> awardBadge({
    required String workerId,
    required BadgeType badgeType,
    BadgeLevel level = BadgeLevel.bronze,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      // تحقق من عدم وجود الشارة مسبقاً
      final existingBadges = await getWorkerBadges(workerId);
      final hasExisting = existingBadges.any((b) => b.type == badgeType && !b.isExpired);
      
      if (hasExisting) {
        print('⚠️ الصنايعي يملك هذه الشارة بالفعل: ${badgeType.toString()}');
        return null;
      }

      final badgeInfo = _getBadgeInfo(badgeType, level);
      
      final badge = BadgeModel(
        id: _uuid.v4(),
        type: badgeType,
        level: level,
        title: badgeInfo['title'],
        description: badgeInfo['description'],
        iconPath: badgeInfo['iconPath'],
        color: badgeInfo['color'],
        earnedAt: DateTime.now(),
        criteria: BadgeCriteria.getCriteria()[badgeType],
        isActive: true,
        expiryDate: badgeType == BadgeType.monthlyStart 
            ? DateTime.now().add(const Duration(days: 30))
            : null,
      );

      await _saveBadge(workerId, badge);
      
      // منح نقاط مكافأة للشارة
      await RewardService.instance.awardReward(
        userId: workerId,
        type: RewardType.loyaltyBonus, // استخدام مكافأة خاصة للشارات
        metadata: {
          'badge_type': badgeType.toString(),
          'badge_level': level.toString(),
        },
      );

      print('🏆 تم منح شارة جديدة: ${badge.title} للصنايعي $workerId');
      return badge;
    } catch (e) {
      print('❌ خطأ في منح الشارة: $e');
      return null;
    }
  }

  /// الحصول على جميع شارات الصنايعي
  Future<List<BadgeModel>> getWorkerBadges(String workerId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final badgesJson = prefs.getStringList('${_badgesKey}_$workerId') ?? [];
      
      return badgesJson
          .map((json) => BadgeModel.fromJson(jsonDecode(json)))
          .where((badge) => badge.isActive && !badge.isExpired)
          .toList()
        ..sort((a, b) => b.earnedAt.compareTo(a.earnedAt));
    } catch (e) {
      print('❌ خطأ في جلب الشارات: $e');
      return [];
    }
  }

  /// الحصول على معلومات الشارة
  Map<String, dynamic> _getBadgeInfo(BadgeType type, BadgeLevel level) {
    final levelColors = {
      BadgeLevel.bronze: const Color(0xFFCD7F32),
      BadgeLevel.silver: const Color(0xFFC0C0C0),
      BadgeLevel.gold: const Color(0xFFFFD700),
      BadgeLevel.platinum: const Color(0xFFE5E4E2),
    };

    final baseInfo = {
      BadgeType.expert: {
        'title': 'صنايعي خبير',
        'description': 'خبرة واسعة في المجال',
        'iconPath': 'assets/icons/badge_expert.png',
      },
      BadgeType.trusted: {
        'title': 'موثوق',
        'description': 'مستوى عالي من الثقة والموثوقية',
        'iconPath': 'assets/icons/badge_trusted.png',
      },
      BadgeType.featured: {
        'title': 'متميز',
        'description': 'أداء متميز في المنطقة',
        'iconPath': 'assets/icons/badge_featured.png',
      },
    };

    final info = baseInfo[type] ?? {
      'title': 'شارة',
      'description': 'شارة خاصة',
      'iconPath': 'assets/icons/badge_default.png',
    };
    
    return {
      'title': '${info['title']} ${_getLevelText(level)}',
      'description': info['description'],
      'iconPath': info['iconPath'],
      'color': levelColors[level]!,
    };
  }

  String _getLevelText(BadgeLevel level) {
    switch (level) {
      case BadgeLevel.bronze:
        return 'برونزي';
      case BadgeLevel.silver:
        return 'فضي';
      case BadgeLevel.gold:
        return 'ذهبي';
      case BadgeLevel.platinum:
        return 'بلاتيني';
    }
  }

  /// حفظ الشارة محلياً
  Future<void> _saveBadge(String workerId, BadgeModel badge) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = '${_badgesKey}_$workerId';
      final badges = prefs.getStringList(key) ?? [];
      
      badges.add(jsonEncode(badge.toJson()));
      await prefs.setStringList(key, badges);
    } catch (e) {
      print('❌ خطأ في حفظ الشارة: $e');
    }
  }

  /// الحصول على الصنايعية المتميزين (للعرض في الصفحة الرئيسية)
  Future<List<Map<String, dynamic>>> getFeaturedWorkers() async {
    // بيانات وهمية للصنايعية المتميزين مع الشارات
    return [
      {
        'id': 'worker_1',
        'name': 'أحمد محمد',
        'service': 'سباكة',
        'rating': 4.9,
        'completedOrders': 150,
        'responseTime': '15 دقيقة',
        'badges': await _createMockBadges('worker_1', [
          BadgeType.featured,
          BadgeType.trusted,
          BadgeType.expert,
        ]),
        'imageUrl': 'assets/images/worker1.jpg',
      },
      {
        'id': 'worker_2',
        'name': 'فاطمة علي',
        'service': 'كهرباء',
        'rating': 4.8,
        'completedOrders': 89,
        'responseTime': '20 دقيقة',
        'badges': await _createMockBadges('worker_2', [
          BadgeType.topRated,
          BadgeType.fastResponse,
        ]),
        'imageUrl': 'assets/images/worker2.jpg',
      },
    ];
  }

  /// إنشاء شارات وهمية للعرض
  Future<List<BadgeModel>> _createMockBadges(String workerId, List<BadgeType> types) async {
    final badges = <BadgeModel>[];
    
    for (final type in types) {
      final badgeInfo = _getBadgeInfo(type, BadgeLevel.gold);
      final badge = BadgeModel(
        id: _uuid.v4(),
        type: type,
        level: BadgeLevel.gold,
        title: badgeInfo['title'],
        description: badgeInfo['description'],
        iconPath: badgeInfo['iconPath'],
        color: badgeInfo['color'],
        earnedAt: DateTime.now().subtract(Duration(days: Random().nextInt(30))),
        isActive: true,
      );
      badges.add(badge);
    }
    
    return badges;
  }
} 