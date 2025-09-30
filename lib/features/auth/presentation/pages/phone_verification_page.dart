import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/unified_app_bar.dart';
import '../../../../core/widgets/unified_button.dart';
import '../../../../core/widgets/unified_text_field.dart';
import '../../../../core/services/truecaller_service.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';

class PhoneVerificationPage extends StatefulWidget {
  static const String routeName = '/phone-verification';

  final String? userType;
  final String? prefilledPhone;
  final bool isGoogleUser;

  const PhoneVerificationPage({
    Key? key,
    this.userType,
    this.prefilledPhone,
    this.isGoogleUser = false,
  }) : super(key: key);

  @override
  State<PhoneVerificationPage> createState() => _PhoneVerificationPageState();
}

class _PhoneVerificationPageState extends State<PhoneVerificationPage> {
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isVerifying = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initializeTruecaller();

    // إذا كان هناك رقم مسبق، ضعه في الحقل
    if (widget.prefilledPhone != null) {
      _phoneController.text = widget.prefilledPhone!;
    }
  }

  Future<void> _initializeTruecaller() async {
    try {
      await TruecallerService.instance.initialize(
        buttonColor: AppTheme.primaryColor.value,
        buttonTextColor: Colors.white.value,
        privacyPolicyUrl: "https://shoglana.com/privacy",
        termsOfServiceUrl: "https://shoglana.com/terms",
      );
    } catch (e) {
      print('فشل في تهيئة Truecaller: $e');
    }
  }

  Future<void> _verifyWithTruecaller() async {
    if (!TruecallerService.instance.isInitialized) {
      _showError('لم يتم تهيئة Truecaller بعد');
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isVerifying = true;
      _errorMessage = null;
    });

    try {
      // التحقق من وجود Truecaller app
      final isUsable = await TruecallerService.instance.isUsable();

      if (isUsable) {
        // التحقق الفوري (للمستخدمين الذين لديهم التطبيق)
        final result = await TruecallerService.instance.instantVerification();
        _handleVerificationResult(result);
      } else {
        // Flash Call للمستخدمين الذين ليس لديهم التطبيق
        await _initiateFlashCall();
      }
    } catch (e) {
      _handleVerificationError(e);
    }
  }

  Future<void> _initiateFlashCall() async {
    try {
      // إظهار رسالة للمستخدم
      _showFlashCallDialog();

      // إذا لم يكن لديهم التطبيق، نستخدم Flash Call
      final result = await TruecallerService.instance
          .requestFlashCall(_phoneController.text);
      _handleVerificationResult(result);
    } catch (e) {
      _handleVerificationError(e);
    }
  }

  void _showFlashCallDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('تحقق من الهاتف'),
        content: const Text(
          'سيتم إجراء مكالمة قصيرة على رقمك خلال ثوانٍ قليلة.\n'
          'لا تجب على المكالمة، فقط انتظر حتى تنتهي.\n'
          'سيتم التحقق تلقائياً.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('حسناً'),
          ),
        ],
      ),
    );

    // إغلاق الحوار بعد 10 ثوانٍ
    Future.delayed(const Duration(seconds: 10), () {
      if (mounted) {
        Navigator.pop(context);
      }
    });
  }

  void _handleVerificationResult(TruecallerVerificationResult result) {
    setState(() {
      _isVerifying = false;
    });

    if (result.isSuccess) {
      // التحقق نجح، حفظ البيانات
      _completeVerification(result.phoneNumber ?? _phoneController.text);
    } else if (result.isFlashCallInitiated) {
      // تم بدء Flash Call
      _showSuccessMessage('تم بدء التحقق، انتظر المكالمة القصيرة');
    } else if (result.isError) {
      _showError(result.errorMessage ?? 'حدث خطأ في التحقق');
    }
  }

  void _handleVerificationError(dynamic error) {
    setState(() {
      _isVerifying = false;
    });

    _showError('حدث خطأ في التحقق: ${error.toString()}');
  }

  void _completeVerification(String phoneNumber) {
    // إذا كان المستخدم جاء من Google Sign-in
    if (widget.isGoogleUser) {
      // توجيه لصفحة إكمال البيانات
      Navigator.pushReplacementNamed(
        context,
        '/complete-profile',
        arguments: {
          'phone': phoneNumber,
          'userType': widget.userType,
        },
      );
    } else {
      // المستخدم العادي - إكمال التسجيل
      Navigator.pushReplacementNamed(
        context,
        '/register',
        arguments: {
          'phone': phoneNumber,
          'userType': widget.userType,
        },
      );
    }
  }

  Future<void> _manualVerification() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isVerifying = true;
      _errorMessage = null;
    });

    // محاكاة التحقق اليدوي (يمكن استبداله بـ SMS API)
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _isVerifying = false;
    });

    _completeVerification(_phoneController.text);
  }

  void _showError(String message) {
    setState(() {
      _errorMessage = message;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.errorColor,
      ),
    );
  }

  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.successColor,
      ),
    );
  }

  String? _validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال رقم الهاتف';
    }
    if (!RegExp(r'^01[0125][0-9]{8}$').hasMatch(value)) {
      return 'يرجى إدخال رقم هاتف مصري صحيح';
    }
    return null;
  }

  @override
  void dispose() {
    _phoneController.dispose();
    TruecallerService.instance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: const WhiteAppBar(
        title: 'تحقق من رقم الهاتف',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // شعار التطبيق
                Center(
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.phone_android,
                      size: 40,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // العنوان
                Center(
                  child: Text(
                    'تحقق من رقم هاتفك',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    'سنقوم بإرسال مكالمة قصيرة للتحقق من رقمك',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppTheme.textMedium,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 32),

                // حقل رقم الهاتف
                UnifiedTextField(
                  label: 'رقم الهاتف',
                  controller: _phoneController,
                  hint: '01xxxxxxxxx',
                  prefixIcon: const Icon(Icons.phone),
                  validator: _validatePhone,
                  keyboardType: TextInputType.phone,
                  enabled: !_isVerifying,
                ),
                const SizedBox(height: 24),

                // رسالة الخطأ
                if (_errorMessage != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.errorColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _errorMessage!,
                      style: TextStyle(
                        color: AppTheme.errorColor,
                        fontSize: 14,
                      ),
                    ),
                  ),
                if (_errorMessage != null) const SizedBox(height: 16),

                // زر التحقق السريع مع Truecaller
                if (TruecallerService.instance.isInitialized)
                  UnifiedButton(
                    text: 'تحقق سريع مع Truecaller',
                    onPressed: _verifyWithTruecaller,
                    isLoading: _isVerifying,
                    type: ButtonType.primary,
                    size: ButtonSize.large,
                    icon: Icons.verified_user,
                  ),

                if (TruecallerService.instance.isInitialized)
                  const SizedBox(height: 16),

                // أو
                if (TruecallerService.instance.isInitialized)
                  Center(
                    child: Text(
                      'أو',
                      style: TextStyle(
                        color: AppTheme.textMedium,
                        fontSize: 16,
                      ),
                    ),
                  ),

                if (TruecallerService.instance.isInitialized)
                  const SizedBox(height: 16),

                // زر التحقق العادي
                UnifiedButton(
                  text: 'تحقق عادي (SMS)',
                  onPressed: _manualVerification,
                  isLoading:
                      _isVerifying && !TruecallerService.instance.isInitialized,
                  type: TruecallerService.instance.isInitialized
                      ? ButtonType.secondary
                      : ButtonType.primary,
                  size: ButtonSize.large,
                  icon: Icons.message,
                ),

                const SizedBox(height: 24),

                // ملاحظة
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: AppTheme.primaryColor,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'التحقق السريع يستخدم تطبيق Truecaller للتحقق الفوري. '
                          'إذا لم يكن لديك التطبيق، سيتم إجراء مكالمة قصيرة للتحقق.',
                          style: TextStyle(
                            color: AppTheme.textDark,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
