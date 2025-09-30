import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:flutter/foundation.dart';

/// خدمة إدارة الإعلانات في التطبيق
/// 
/// ⚠️ ملاحظة: تم تعطيل الإعلانات مؤقتاً في main.dart لتجنب crash التطبيق
/// 
/// لتفعيل الإعلانات:
/// 1. قم بإلغاء التعليق عن السطر في main.dart: await AdService.instance.initialize();
/// 2. استبدل App ID في AndroidManifest.xml بالمعرف الحقيقي من AdMob
/// 3. استبدل Unit IDs في هذا الملف بالمعرفات الحقيقية
class AdService {
  static AdService? _instance;
  static AdService get instance => _instance ??= AdService._();
  AdService._();

  // حالة تهيئة الإعلانات
  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  // معرفات وحدات الإعلانات (Test IDs)
  static const String _bannerAdUnitId = kDebugMode 
    ? 'ca-app-pub-3940256099942544/6300978111' // Test Banner ID
    : 'ca-app-pub-xxxxxxxxxxxxxxxx/yyyyyyyyyy'; // Production Banner ID

  static const String _interstitialAdUnitId = kDebugMode
    ? 'ca-app-pub-3940256099942544/1033173712' // Test Interstitial ID  
    : 'ca-app-pub-xxxxxxxxxxxxxxxx/yyyyyyyyyy'; // Production Interstitial ID

  static const String _rewardedAdUnitId = kDebugMode
    ? 'ca-app-pub-3940256099942544/5224354917' // Test Rewarded ID
    : 'ca-app-pub-xxxxxxxxxxxxxxxx/yyyyyyyyyy'; // Production Rewarded ID

  // الإعلانات المحملة
  InterstitialAd? _interstitialAd;
  RewardedAd? _rewardedAd;

  /// تهيئة خدمة الإعلانات
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      await MobileAds.instance.initialize();
      _isInitialized = true;
      print('✅ تم تهيئة خدمة الإعلانات بنجاح');
      
      // تحميل الإعلانات مسبقاً
      _loadInterstitialAd();
      _loadRewardedAd();
      
    } catch (e) {
      print('❌ خطأ في تهيئة الإعلانات: $e');
    }
  }

  /// إنشاء إعلان banner
  BannerAd createBannerAd({
    required AdSize adSize,
    required void Function(Ad, LoadAdError) onAdFailedToLoad,
    required void Function(Ad) onAdLoaded,
  }) {
    return BannerAd(
      adUnitId: _bannerAdUnitId,
      size: adSize,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: onAdLoaded,
        onAdFailedToLoad: onAdFailedToLoad,
        onAdOpened: (ad) => print('🎯 تم فتح إعلان Banner'),
        onAdClosed: (ad) => print('❌ تم إغلاق إعلان Banner'),
      ),
    );
  }

  /// تحميل Interstitial Ad
  Future<void> _loadInterstitialAd() async {
    if (!_isInitialized) return;
    
    await InterstitialAd.load(
      adUnitId: _interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          print('✅ تم تحميل Interstitial Ad');
          
          _interstitialAd!.setImmersiveMode(true);
        },
        onAdFailedToLoad: (error) {
          print('❌ فشل تحميل Interstitial Ad: $error');
          _interstitialAd = null;
        },
      ),
    );
  }

  /// عرض Interstitial Ad
  Future<void> showInterstitialAd({
    required VoidCallback onAdClosed,
  }) async {
    if (_interstitialAd == null) {
      print('⚠️ Interstitial Ad غير جاهز');
      onAdClosed();
      return;
    }

    _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _interstitialAd = null;
        onAdClosed();
        _loadInterstitialAd(); // تحميل إعلان جديد
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        print('❌ فشل عرض Interstitial Ad: $error');
        ad.dispose();
        _interstitialAd = null;
        onAdClosed();
        _loadInterstitialAd();
      },
    );

    await _interstitialAd!.show();
  }

  /// تحميل Rewarded Video Ad
  Future<void> _loadRewardedAd() async {
    if (!_isInitialized) return;
    
    await RewardedAd.load(
      adUnitId: _rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          print('✅ تم تحميل Rewarded Ad');
        },
        onAdFailedToLoad: (error) {
          print('❌ فشل تحميل Rewarded Ad: $error');
          _rewardedAd = null;
        },
      ),
    );
  }

  /// عرض Rewarded Video Ad
  Future<void> showRewardedAd({
    required Function(int amount, String type) onRewardEarned,
    required VoidCallback onAdClosed,
  }) async {
    if (_rewardedAd == null) {
      print('⚠️ Rewarded Ad غير جاهز');
      onAdClosed();
      return;
    }

    _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _rewardedAd = null;
        onAdClosed();
        _loadRewardedAd(); // تحميل إعلان جديد
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        print('❌ فشل عرض Rewarded Ad: $error');
        ad.dispose();
        _rewardedAd = null;
        onAdClosed();
        _loadRewardedAd();
      },
    );

    await _rewardedAd!.show(
      onUserEarnedReward: (ad, reward) {
        print('🎉 تم كسب مكافأة: ${reward.amount} ${reward.type}');
        onRewardEarned(reward.amount.toInt(), reward.type);
      },
    );
  }

  /// التحقق من توفر Interstitial Ad
  bool get isInterstitialAdReady => _interstitialAd != null;

  /// التحقق من توفر Rewarded Ad  
  bool get isRewardedAdReady => _rewardedAd != null;

  /// تنظيف الموارد
  void dispose() {
    _interstitialAd?.dispose();
    _rewardedAd?.dispose();
    _interstitialAd = null;
    _rewardedAd = null;
  }
}

/// Widget مساعد لعرض Banner Ad
class AdBannerWidget extends StatefulWidget {
  final AdSize adSize;
  final EdgeInsets? margin;

  const AdBannerWidget({
    Key? key,
    this.adSize = AdSize.banner,
    this.margin,
  }) : super(key: key);

  @override
  State<AdBannerWidget> createState() => _AdBannerWidgetState();
}

class _AdBannerWidgetState extends State<AdBannerWidget> {
  BannerAd? _bannerAd;
  bool _isAdLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadAd();
  }

  void _loadAd() {
    _bannerAd = AdService.instance.createBannerAd(
      adSize: widget.adSize,
      onAdLoaded: (ad) {
        setState(() {
          _isAdLoaded = true;
        });
      },
      onAdFailedToLoad: (ad, error) {
        print('❌ فشل تحميل Banner Ad: $error');
        ad.dispose();
        setState(() {
          _isAdLoaded = false;
        });
      },
    );

    _bannerAd!.load();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isAdLoaded || _bannerAd == null) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: widget.margin,
      width: _bannerAd!.size.width.toDouble(),
      height: _bannerAd!.size.height.toDouble(),
      child: AdWidget(ad: _bannerAd!),
    );
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }
} 