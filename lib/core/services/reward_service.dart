import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/reward_model.dart';
import 'ad_service.dart';

/// خدمة إدارة المكافآت والنقاط
class RewardService {
  static RewardService? _instance;
  static RewardService get instance => _instance ??= RewardService._();
  RewardService._();

  static const String _rewardsKey = 'user_rewards';
  static const String _summaryKey = 'reward_summary';
  static const String _lastLoginKey = 'last_login_date';

  final Uuid _uuid = const Uuid();

  /// إعدادات النقاط لكل نوع مكافأة
  static const Map<RewardType, int> _rewardPoints = {
    RewardType.orderCompleted: 10,
    RewardType.highRating: 5,
    RewardType.quickResponse: 3,
    RewardType.profileComplete: 20,
    RewardType.videoWatched: 2,
    RewardType.dailyLogin: 1,
    RewardType.referral: 50,
    RewardType.firstOrder: 25,
    RewardType.loyaltyBonus: 100,
  };

  /// منح مكافأة للمستخدم
  Future<RewardModel?> awardReward({
    required String userId,
    required RewardType type,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final points = _rewardPoints[type] ?? 0;
      final rewardDetails = _getRewardDetails(type);

      final reward = RewardModel(
        id: _uuid.v4(),
        userId: userId,
        type: type,
        points: points,
        title: rewardDetails['title'] ?? 'مكافأة',
        description: rewardDetails['description'] ?? 'وصف المكافأة',
        earnedAt: DateTime.now(),
        metadata: metadata,
      );

      // حفظ المكافأة
      await _saveReward(reward);
      
      // تحديث ملخص النقاط
      await _updateUserSummary(userId, points);

      print('🎉 تم منح مكافأة: ${reward.title} (+${reward.points} نقطة)');
      
      return reward;
    } catch (e) {
      print('❌ خطأ في منح المكافأة: $e');
      return null;
    }
  }

  /// الحصول على ملخص نقاط المستخدم
  Future<UserRewardSummary> getUserSummary(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final summaryJson = prefs.getString('${_summaryKey}_$userId');
      
      if (summaryJson != null) {
        final summaryData = jsonDecode(summaryJson);
        return UserRewardSummary.fromJson(summaryData);
      }

      // إنشاء ملخص جديد للمستخدم
      final newSummary = UserRewardSummary(
        userId: userId,
        totalPoints: 0,
        usedPoints: 0,
        availablePoints: 0,
        totalRewards: 0,
        lastUpdated: DateTime.now(),
        recentRewards: [],
      );

      await _saveSummary(newSummary);
      return newSummary;
    } catch (e) {
      print('❌ خطأ في جلب ملخص المكافآت: $e');
      return UserRewardSummary(
        userId: userId,
        totalPoints: 0,
        usedPoints: 0,
        availablePoints: 0,
        totalRewards: 0,
        lastUpdated: DateTime.now(),
        recentRewards: [],
      );
    }
  }

  /// الحصول على جميع مكافآت المستخدم
  Future<List<RewardModel>> getUserRewards(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rewardsJson = prefs.getStringList('${_rewardsKey}_$userId') ?? [];
      
      return rewardsJson
          .map((json) => RewardModel.fromJson(jsonDecode(json)))
          .toList()
        ..sort((a, b) => b.earnedAt.compareTo(a.earnedAt));
    } catch (e) {
      print('❌ خطأ في جلب المكافآت: $e');
      return [];
    }
  }

  /// استخدام النقاط (صرف)
  Future<bool> usePoints({
    required String userId,
    required int points,
    required String description,
  }) async {
    try {
      final summary = await getUserSummary(userId);
      
      if (summary.availablePoints < points) {
        print('⚠️ نقاط غير كافية. المطلوب: $points، المتاح: ${summary.availablePoints}');
        return false;
      }

      final updatedSummary = summary.copyWith(
        usedPoints: summary.usedPoints + points,
        availablePoints: summary.availablePoints - points,
        lastUpdated: DateTime.now(),
      );

      await _saveSummary(updatedSummary);
      print('✅ تم استخدام $points نقطة: $description');
      
      return true;
    } catch (e) {
      print('❌ خطأ في استخدام النقاط: $e');
      return false;
    }
  }

  /// التحقق من تسجيل الدخول اليومي
  Future<bool> checkDailyLogin(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastLoginStr = prefs.getString('${_lastLoginKey}_$userId');
      final today = DateTime.now();
      final todayStr = '${today.year}-${today.month}-${today.day}';

      if (lastLoginStr != todayStr) {
        // منح مكافأة تسجيل الدخول اليومي
        await awardReward(
          userId: userId,
          type: RewardType.dailyLogin,
        );
        
        await prefs.setString('${_lastLoginKey}_$userId', todayStr);
        return true;
      }
      
      return false;
    } catch (e) {
      print('❌ خطأ في التحقق من تسجيل الدخول اليومي: $e');
      return false;
    }
  }

  /// مشاهدة إعلان فيديو للحصول على نقاط
  Future<void> watchRewardedVideo(String userId) async {
    try {
      if (AdService.instance.isRewardedAdReady) {
        await AdService.instance.showRewardedAd(
          onRewardEarned: (amount, type) async {
            // منح مكافأة مشاهدة الفيديو
            await awardReward(
              userId: userId,
              type: RewardType.videoWatched,
              metadata: {'video_type': type, 'reward_amount': amount},
            );
          },
          onAdClosed: () {
            print('تم إغلاق إعلان الفيديو');
          },
        );
      } else {
        print('⚠️ إعلان الفيديو غير جاهز');
      }
    } catch (e) {
      print('❌ خطأ في مشاهدة إعلان الفيديو: $e');
    }
  }

  /// الحصول على تفاصيل المكافأة
  Map<String, String> _getRewardDetails(RewardType type) {
    switch (type) {
      case RewardType.orderCompleted:
        return {
          'title': 'إكمال طلب',
          'description': 'تم إكمال طلب بنجاح',
        };
      case RewardType.highRating:
        return {
          'title': 'تقييم ممتاز',
          'description': 'حصلت على تقييم 5 نجوم',
        };
      case RewardType.quickResponse:
        return {
          'title': 'استجابة سريعة',
          'description': 'رد سريع على الطلبات',
        };
      case RewardType.profileComplete:
        return {
          'title': 'ملف شخصي مكتمل',
          'description': 'إكمال جميع بيانات الملف الشخصي',
        };
      case RewardType.videoWatched:
        return {
          'title': 'مشاهدة إعلان',
          'description': 'مشاهدة إعلان فيديو كامل',
        };
      case RewardType.dailyLogin:
        return {
          'title': 'تسجيل دخول يومي',
          'description': 'تسجيل الدخول اليومي',
        };
      case RewardType.referral:
        return {
          'title': 'إحالة مستخدم',
          'description': 'إحالة مستخدم جديد للتطبيق',
        };
      case RewardType.firstOrder:
        return {
          'title': 'أول طلب',
          'description': 'إكمال أول طلب بنجاح',
        };
      case RewardType.loyaltyBonus:
        return {
          'title': 'مكافأة الولاء',
          'description': 'مكافأة خاصة للمستخدمين المخلصين',
        };
    }
  }

  /// حفظ المكافأة محلياً
  Future<void> _saveReward(RewardModel reward) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = '${_rewardsKey}_${reward.userId}';
      final rewards = prefs.getStringList(key) ?? [];
      
      rewards.add(jsonEncode(reward.toJson()));
      await prefs.setStringList(key, rewards);
    } catch (e) {
      print('❌ خطأ في حفظ المكافأة: $e');
    }
  }

  /// تحديث ملخص المستخدم
  Future<void> _updateUserSummary(String userId, int newPoints) async {
    try {
      final currentSummary = await getUserSummary(userId);
      final rewards = await getUserRewards(userId);
      
      final updatedSummary = currentSummary.copyWith(
        totalPoints: currentSummary.totalPoints + newPoints,
        availablePoints: currentSummary.availablePoints + newPoints,
        totalRewards: rewards.length,
        lastUpdated: DateTime.now(),
        recentRewards: rewards.take(5).toList(),
      );

      await _saveSummary(updatedSummary);
    } catch (e) {
      print('❌ خطأ في تحديث ملخص المستخدم: $e');
    }
  }

  /// حفظ ملخص المستخدم
  Future<void> _saveSummary(UserRewardSummary summary) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = '${_summaryKey}_${summary.userId}';
      await prefs.setString(key, jsonEncode(summary.toJson()));
    } catch (e) {
      print('❌ خطأ في حفظ ملخص المكافآت: $e');
    }
  }

  /// مسح جميع بيانات المكافآت للمستخدم (للاختبار)
  Future<void> clearUserRewards(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('${_rewardsKey}_$userId');
      await prefs.remove('${_summaryKey}_$userId');
      await prefs.remove('${_lastLoginKey}_$userId');
      print('✅ تم مسح جميع بيانات المكافآت للمستخدم: $userId');
    } catch (e) {
      print('❌ خطأ في مسح بيانات المكافآت: $e');
    }
  }

  /// الحصول على أفضل المستخدمين (مُوك للعرض)
  Future<List<Map<String, dynamic>>> getTopUsers() async {
    // بيانات وهمية للعرض
    return [
      {
        'name': 'أحمد محمد',
        'points': 1250,
        'avatar': 'assets/images/user1.png',
        'rank': 1,
      },
      {
        'name': 'فاطمة علي',
        'points': 980,
        'avatar': 'assets/images/user2.png',
        'rank': 2,
      },
      {
        'name': 'محمد حسن',
        'points': 875,
        'avatar': 'assets/images/user3.png',
        'rank': 3,
      },
    ];
  }
}