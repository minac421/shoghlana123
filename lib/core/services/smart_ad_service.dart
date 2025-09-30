import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// نوع الحافز لمشاهدة الإعلان
enum AdIncentiveType {
  extraPoints,      // نقاط إضافية
  removeAds,        // إزالة الإعلانات مؤقتاً
  discount,         // خصم على الخدمات
  unlockFeature,    // فتح ميزة
}

/// نموذج الحافز للإعلان
class AdIncentive {
  final AdIncentiveType type;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final int value;
  final Duration? duration;

  const AdIncentive({
    required this.type,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    this.value = 0,
    this.duration,
  });
}

/// خدمة الإعلانات الذكية
class SmartAdService {
  static SmartAdService? _instance;
  static SmartAdService get instance => _instance ??= SmartAdService._();
  SmartAdService._();

  static const Duration _minTimeBetweenAds = Duration(minutes: 5);
  static const int _maxAdsPerDay = 50;

  /// الحوافز المتاحة
  List<AdIncentive> getAvailableIncentives() {
    return [
      const AdIncentive(
        type: AdIncentiveType.extraPoints,
        title: 'نقاط إضافية',
        description: 'احصل على 5 نقاط إضافية',
        icon: Icons.stars,
        color: Colors.amber,
        value: 5,
      ),
      const AdIncentive(
        type: AdIncentiveType.removeAds,
        title: 'بدون إعلانات',
        description: 'لا إعلانات لمدة 30 دقيقة',
        icon: Icons.visibility_off,
        color: Colors.green,
        duration: Duration(minutes: 30),
      ),
      const AdIncentive(
        type: AdIncentiveType.discount,
        title: 'خصم 10%',
        description: 'خصم على طلبك التالي',
        icon: Icons.local_offer,
        color: Colors.red,
        value: 10,
        duration: Duration(hours: 24),
      ),
    ];
  }

  /// عرض Native Ad بتصميم مناسب
  Widget buildNativeAd({
    required String title,
    required String description,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Card(
        elevation: 2,
        child: Column(
          children: [
            // تسمية الإعلان
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(8),
                  topRight: Radius.circular(8),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 12,
                    color: Colors.grey.shade600,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'إعلان',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            
            // محتوى الإعلان
            InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    // أيقونة الإعلان
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.blue.shade50,
                      ),
                      child: Icon(
                        Icons.store,
                        color: Colors.blue,
                        size: 30,
                      ),
                    ),
                    
                    const SizedBox(width: 12),
                    
                    // نص الإعلان
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            description,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                            ),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    
                    // زر العمل
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'عرض',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// تحديد ما إذا كان من المناسب عرض إعلان
  bool shouldShowAd({String? context, bool isUserAction = false}) {
    // منطق مبسط - يمكن تطويره لاحقاً
    return true;
  }

  /// تحديد ما إذا كان من المناسب عرض إعلان (async version)
  Future<bool> shouldShowAdAsync({
    String? context,
    bool isUserAction = false,
  }) async {
    if (isUserAction) return true;

    // فحص عدد الإعلانات اليوم
    final todaysAds = await _getTodaysAdCount();
    if (todaysAds >= _maxAdsPerDay) {
      return false;
    }

    // سياقات مناسبة لعرض الإعلانات
    final appropriateContexts = [
      'order_completed',
      'level_up',
      'achievement_unlocked',
      'natural_pause',
    ];

    return context == null || appropriateContexts.contains(context);
  }

  /// تسجيل نقر على إعلان
  Future<void> recordAdClicked() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime.now();
      final todayKey = 'ads_clicked_${now.day}_${now.month}_${now.year}';
      final currentCount = prefs.getInt(todayKey) ?? 0;
      await prefs.setInt(todayKey, currentCount + 1);
    } catch (e) {
      print('Error recording ad click: $e');
    }
  }

  /// تسجيل إغلاق إعلان
  Future<void> recordAdDismissed() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime.now();
      final todayKey = 'ads_dismissed_${now.day}_${now.month}_${now.year}';
      final currentCount = prefs.getInt(todayKey) ?? 0;
      await prefs.setInt(todayKey, currentCount + 1);
    } catch (e) {
      print('Error recording ad dismissal: $e');
    }
  }

  /// عدد الإعلانات اليوم
  Future<int> _getTodaysAdCount() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime.now();
      final todayKey = 'ads_${now.day}_${now.month}_${now.year}';
      return prefs.getInt(todayKey) ?? 0;
    } catch (e) {
      return 0;
    }
  }
}
