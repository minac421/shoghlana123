import 'package:truecaller_sdk/truecaller_sdk.dart';
import 'package:flutter/material.dart';
import 'dart:async';

/// خدمة Truecaller للتحقق من الهاتف
/// تدعم نوعين من التحقق:
/// 1. التحقق الفوري (للمستخدمين الذين لديهم تطبيق Truecaller)
/// 2. Flash Call (للمستخدمين الذين ليس لديهم التطبيق)
class TruecallerService {
  static TruecallerService? _instance;
  static TruecallerService get instance {
    _instance ??= TruecallerService._internal();
    return _instance!;
  }

  TruecallerService._internal();

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  StreamSubscription<TcSdkCallback>? _streamSubscription;

  /// تهيئة Truecaller SDK
  Future<bool> initialize({
    required int buttonColor,
    required int buttonTextColor,
    String? privacyPolicyUrl,
    String? termsOfServiceUrl,
  }) async {
    if (_isInitialized) return true;

    try {
      // تهيئة SDK مع OAuth للتحقق من جميع المستخدمين
      TcSdk.initializeSDK(
        sdkOption: TcSdkOptions.OPTION_VERIFY_ALL_USERS,
        consentHeadingOption: TcSdkOptions.SDK_CONSENT_HEADING_LOG_IN_TO,
        footerType: TcSdkOptions.FOOTER_TYPE_ANOTHER_MOBILE_NO,
        ctaText: TcSdkOptions.CTA_TEXT_PROCEED,
        buttonShapeOption: TcSdkOptions.BUTTON_SHAPE_ROUNDED,
        buttonColor: buttonColor,
        buttonTextColor: buttonTextColor,
      );

      _isInitialized = true;
      return true;
    } catch (e) {
      print('فشل في تهيئة Truecaller SDK: $e');
      return false;
    }
  }

  /// التحقق من إمكانية استخدام Truecaller
  Future<bool> isUsable() async {
    try {
      return await TcSdk.isOAuthFlowUsable;
    } catch (e) {
      print('خطأ في التحقق من إمكانية الاستخدام: $e');
      return false;
    }
  }

  /// التحقق الفوري (للمستخدمين الذين لديهم Truecaller)
  Future<TruecallerVerificationResult> instantVerification() async {
    if (!_isInitialized) {
      return TruecallerVerificationResult.error('لم يتم تهيئة Truecaller');
    }

    try {
      final usable = await isUsable();
      if (!usable) {
        return TruecallerVerificationResult.error(
            'Truecaller غير متاح على هذا الجهاز');
      }

      final completer = Completer<TruecallerVerificationResult>();

      // الاستماع للنتائج
      _streamSubscription = TcSdk.streamCallbackData.listen((callback) {
        switch (callback.result) {
          case TcSdkCallbackResult.success:
            final oAuthData = callback.tcOAuthData;
            if (oAuthData != null) {
              completer.complete(TruecallerVerificationResult.success(
                phoneNumber:
                    oAuthData.authorizationCode, // سيحتاج معالجة إضافية
                firstName: '',
                lastName: '',
                email: '',
              ));
            } else {
              completer.complete(TruecallerVerificationResult.error(
                  'لم يتم الحصول على البيانات'));
            }
            break;
          case TcSdkCallbackResult.failure:
            completer.complete(TruecallerVerificationResult.error(
              _getErrorMessage(callback.error),
            ));
            break;
          case TcSdkCallbackResult.verification:
            completer.complete(TruecallerVerificationResult.error(
              'يتطلب التحقق اليدوي',
            ));
            break;
          default:
            completer.complete(
                TruecallerVerificationResult.error('نتيجة غير متوقعة'));
        }
      });

      // إعداد OAuth
      await _setupOAuthFlow();

      // بدء التحقق
      TcSdk.getAuthorizationCode;

      return completer.future;
    } catch (e) {
      return TruecallerVerificationResult.error(_getErrorMessage(e));
    }
  }

  /// Flash Call (للمستخدمين الذين ليس لديهم Truecaller)
  Future<TruecallerVerificationResult> requestFlashCall(
      String phoneNumber) async {
    if (!_isInitialized) {
      return TruecallerVerificationResult.error('لم يتم تهيئة Truecaller');
    }

    try {
      final completer = Completer<TruecallerVerificationResult>();

      // الاستماع للنتائج
      _streamSubscription = TcSdk.streamCallbackData.listen((callback) {
        switch (callback.result) {
          case TcSdkCallbackResult.missedCallInitiated:
            completer.complete(
                TruecallerVerificationResult.flashCallInitiated(phoneNumber));
            break;
          case TcSdkCallbackResult.otpInitiated:
            completer.complete(
                TruecallerVerificationResult.flashCallInitiated(phoneNumber));
            break;
          case TcSdkCallbackResult.verificationComplete:
            completer.complete(TruecallerVerificationResult.success(
              phoneNumber: phoneNumber,
              firstName: '',
              lastName: '',
              email: '',
            ));
            break;
          case TcSdkCallbackResult.exception:
            completer.complete(TruecallerVerificationResult.error(
              _getErrorMessage(callback.exception),
            ));
            break;
          default:
            // استمرار الاستماع للنتائج الأخرى
            break;
        }
      });

      // بدء التحقق بالهاتف
      TcSdk.requestVerification(phoneNumber: phoneNumber);

      return completer.future;
    } catch (e) {
      return TruecallerVerificationResult.error(_getErrorMessage(e));
    }
  }

  /// التحقق الذكي - يحدد النوع المناسب تلقائياً
  Future<TruecallerVerificationResult> smartVerification(
      String phoneNumber) async {
    if (!_isInitialized) {
      return TruecallerVerificationResult.error('لم يتم تهيئة Truecaller');
    }

    try {
      final usable = await isUsable();

      if (usable) {
        // التحقق الفوري
        return await instantVerification();
      } else {
        // Flash Call
        return await requestFlashCall(phoneNumber);
      }
    } catch (e) {
      return TruecallerVerificationResult.error(_getErrorMessage(e));
    }
  }

  /// إعداد OAuth flow
  Future<void> _setupOAuthFlow() async {
    try {
      // تعيين OAuth state
      TcSdk.setOAuthState('shoglana_${DateTime.now().millisecondsSinceEpoch}');

      // تعيين OAuth scopes
      TcSdk.setOAuthScopes(['profile', 'phone', 'openid']);

      // إنشاء code verifier
      final codeVerifier = await TcSdk.generateRandomCodeVerifier;

      // إنشاء code challenge
      final codeChallenge = await TcSdk.generateCodeChallenge(codeVerifier);

      if (codeChallenge != null) {
        TcSdk.setCodeChallenge(codeChallenge);
      }
    } catch (e) {
      print('خطأ في إعداد OAuth: $e');
    }
  }

  /// إكمال التحقق للمكالمة الفائتة
  Future<TruecallerVerificationResult> completeMissedCallVerification(
    String firstName,
    String lastName,
  ) async {
    try {
      TcSdk.verifyMissedCall(firstName: firstName, lastName: lastName);
      return TruecallerVerificationResult.success(
        phoneNumber: '',
        firstName: firstName,
        lastName: lastName,
        email: '',
      );
    } catch (e) {
      return TruecallerVerificationResult.error(_getErrorMessage(e));
    }
  }

  /// إكمال التحقق بـ OTP
  Future<TruecallerVerificationResult> completeOtpVerification(
    String firstName,
    String lastName,
    String otp,
  ) async {
    try {
      TcSdk.verifyOtp(firstName: firstName, lastName: lastName, otp: otp);
      return TruecallerVerificationResult.success(
        phoneNumber: '',
        firstName: firstName,
        lastName: lastName,
        email: '',
      );
    } catch (e) {
      return TruecallerVerificationResult.error(_getErrorMessage(e));
    }
  }

  /// تحويل رسالة الخطأ لنص مفهوم
  String _getErrorMessage(dynamic error) {
    if (error != null && error.code != null) {
      switch (error.code) {
        case 0:
          return 'خطأ داخلي في Truecaller';
        case 1:
          return 'خطأ في الاتصال بالإنترنت';
        case 2:
          return 'قام المستخدم بإلغاء العملية';
        case 3:
          return 'مفتاح الشريك غير صحيح';
        case 4:
        case 10:
          return 'المستخدم غير مُتحقق في Truecaller';
        case 5:
          return 'خطأ داخلي في تطبيق Truecaller';
        case 11:
          return 'تطبيق Truecaller غير مُثبت';
        case 12:
          return 'معلومات الشريك فارغة';
        case 13:
          return 'قام المستخدم بإلغاء العملية أثناء التحقق';
        case 14:
          return 'قام المستخدم بالضغط على "استخدام رقم آخر"';
        default:
          return 'حدث خطأ: ${error.message ?? error.toString()}';
      }
    }
    return 'حدث خطأ غير متوقع: ${error.toString()}';
  }

  /// تنظيف الموارد
  void dispose() {
    _streamSubscription?.cancel();
    _streamSubscription = null;
  }
}

/// نتيجة التحقق من Truecaller
class TruecallerVerificationResult {
  final TruecallerVerificationStatus status;
  final String? errorMessage;
  final String? phoneNumber;
  final String? firstName;
  final String? lastName;
  final String? email;
  final bool? isAmbassador;
  final String? companyName;
  final String? jobTitle;
  final String? city;
  final String? twitterId;
  final String? facebookId;
  final int? timeUsed;
  final bool? isSimChanged;
  final int? verificationTimestamp;
  final String? requestNonce;

  TruecallerVerificationResult._({
    required this.status,
    this.errorMessage,
    this.phoneNumber,
    this.firstName,
    this.lastName,
    this.email,
    this.isAmbassador,
    this.companyName,
    this.jobTitle,
    this.city,
    this.twitterId,
    this.facebookId,
    this.timeUsed,
    this.isSimChanged,
    this.verificationTimestamp,
    this.requestNonce,
  });

  /// نجح التحقق الفوري
  factory TruecallerVerificationResult.success({
    required String phoneNumber,
    String? firstName,
    String? lastName,
    String? email,
    bool? isAmbassador,
    String? companyName,
    String? jobTitle,
    String? city,
    String? twitterId,
    String? facebookId,
    int? timeUsed,
    bool? isSimChanged,
    int? verificationTimestamp,
    String? requestNonce,
  }) {
    return TruecallerVerificationResult._(
      status: TruecallerVerificationStatus.success,
      phoneNumber: phoneNumber,
      firstName: firstName,
      lastName: lastName,
      email: email,
      isAmbassador: isAmbassador,
      companyName: companyName,
      jobTitle: jobTitle,
      city: city,
      twitterId: twitterId,
      facebookId: facebookId,
      timeUsed: timeUsed,
      isSimChanged: isSimChanged,
      verificationTimestamp: verificationTimestamp,
      requestNonce: requestNonce,
    );
  }

  /// تم بدء Flash Call
  factory TruecallerVerificationResult.flashCallInitiated(String phoneNumber) {
    return TruecallerVerificationResult._(
      status: TruecallerVerificationStatus.flashCallInitiated,
      phoneNumber: phoneNumber,
    );
  }

  /// خطأ في التحقق
  factory TruecallerVerificationResult.error(String errorMessage) {
    return TruecallerVerificationResult._(
      status: TruecallerVerificationStatus.error,
      errorMessage: errorMessage,
    );
  }

  /// إلغاء من قبل المستخدم
  factory TruecallerVerificationResult.cancelled() {
    return TruecallerVerificationResult._(
      status: TruecallerVerificationStatus.cancelled,
    );
  }

  bool get isSuccess => status == TruecallerVerificationStatus.success;
  bool get isFlashCallInitiated =>
      status == TruecallerVerificationStatus.flashCallInitiated;
  bool get isError => status == TruecallerVerificationStatus.error;
  bool get isCancelled => status == TruecallerVerificationStatus.cancelled;

  /// الحصول على الاسم الكامل
  String get fullName {
    if (firstName != null && lastName != null) {
      return '$firstName $lastName'.trim();
    }
    return firstName ?? lastName ?? '';
  }
}

/// حالة التحقق من Truecaller
enum TruecallerVerificationStatus {
  success,
  flashCallInitiated,
  error,
  cancelled,
}
