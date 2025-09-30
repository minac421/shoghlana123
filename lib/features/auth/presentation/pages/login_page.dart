import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/unified_app_bar.dart';
import '../../../../core/widgets/unified_button.dart';
import '../../../../core/widgets/unified_text_field.dart';
import '../../../../core/widgets/unified_loading.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../../domain/login_request.dart';
import 'register_page.dart';
import '../../../home/presentation/pages/home_page.dart';
import '../widgets/validation_input_field.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailOrPhoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;

  @override
  void dispose() {
    _emailOrPhoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: const WhiteAppBar(
        title: 'تسجيل الدخول',
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: BlocListener<AuthCubit, AuthState>(
              listener: (context, state) {
                if (state.status == AuthStatus.authenticated) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('تم تسجيل الدخول بنجاح'),
                      backgroundColor: AppTheme.successColor,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );

                  // توجيه المستخدم حسب نوع الحساب
                  if (state.user?.type == 'worker') {
                    Navigator.pushReplacementNamed(context, '/worker');
                  } else {
                    // الافتراضي هو توجيه العميل
                    Navigator.pushReplacementNamed(context, '/home');
                  }
                } else if (state.status == AuthStatus.error) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.errorMessage ?? 'حدث خطأ'),
                      backgroundColor: AppTheme.errorColor,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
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
                      child: Center(
                        child: Icon(
                          Icons.business_center,
                          size: 40,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // العنوان
                  Text(
                    'أهلا بعودتك!',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'يرجى إدخال بياناتك للدخول إلى حسابك',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppTheme.textMedium,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),

                  // نموذج تسجيل الدخول
                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // حقل البريد الإلكتروني أو رقم الهاتف
                        UnifiedTextField(
                          label: 'البريد الإلكتروني أو رقم الهاتف',
                          controller: _emailOrPhoneController,
                          hint: 'example@email.com أو 01xxxxxxxxx',
                          prefixIcon: const Icon(Icons.alternate_email),
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'يرجى إدخال البريد الإلكتروني أو رقم الهاتف';
                            }
                            // التحقق من صحة البريد الإلكتروني
                            bool isValidEmail = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value);
                            // التحقق من صحة رقم الهاتف المصري
                            bool isValidPhone = RegExp(r'^01[0125][0-9]{8}$').hasMatch(value);
                            
                            if (!isValidEmail && !isValidPhone) {
                              return 'يرجى إدخال بريد إلكتروني صحيح أو رقم هاتف مصري صحيح';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // حقل كلمة المرور
                        PasswordTextField(
                          label: 'كلمة المرور',
                          controller: _passwordController,
                          hint: 'أدخل كلمة المرور',
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'يرجى إدخال كلمة المرور';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // رابط نسيت كلمة المرور
                        Align(
                          alignment: Alignment.centerRight,
                          child: UnifiedButton(
                            text: 'نسيت كلمة المرور؟',
                            onPressed: () {
                              // TODO: Navigate to forgot password page
                            },
                            type: ButtonType.text,
                            size: ButtonSize.small,
                            fullWidth: false,
                          ),
                        ),
                        const SizedBox(height: 24),

                        // زر تسجيل الدخول
                        BlocBuilder<AuthCubit, AuthState>(
                          builder: (context, state) {
                            return UnifiedButton(
                              text: 'تسجيل الدخول',
                              onPressed: () {
                                if (_formKey.currentState?.validate() ??
                                    false) {
                                  // تحديد نوع البيانات المدخلة
                                  String input = _emailOrPhoneController.text;
                                  bool isEmail = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(input);
                                  
                                  context.read<AuthCubit>().login(
                                        phone: isEmail ? null : input,
                                        email: isEmail ? input : null,
                                        password: _passwordController.text,
                                      );
                                }
                              },
                              isLoading: state.isLoading,
                              type: ButtonType.primary,
                              size: ButtonSize.large,
                            );
                          },
                        ),

                        const SizedBox(height: 24),

                        // خط فاصل مع "أو"
                        Row(
                          children: [
                            Expanded(
                              child: Divider(
                                color: AppTheme.textLight,
                                thickness: 1,
                              ),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: Text(
                                'أو',
                                style: TextStyle(
                                  color: AppTheme.textMedium,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Divider(
                                color: AppTheme.textLight,
                                thickness: 1,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // زر Google OAuth
                        BlocBuilder<AuthCubit, AuthState>(
                          builder: (context, state) {
                            return UnifiedButton(
                              text: 'تسجيل الدخول بـ Google',
                              onPressed: () {
                                context.read<AuthCubit>().loginWithGoogle();
                              },
                              isLoading: state.isLoading,
                              type: ButtonType.secondary,
                              size: ButtonSize.large,
                              icon: Icons.g_translate,
                            );
                          },
                        ),

                        const SizedBox(height: 32),

                        // ليس لديك حساب؟
                        Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'ليس لديك حساب؟',
                                style: TextStyle(
                                  color: AppTheme.textDark,
                                ),
                              ),
                              UnifiedButton(
                                text: 'إنشاء حساب',
                                onPressed: () {
                                  Navigator.pushNamed(context, '/register');
                                },
                                type: ButtonType.text,
                                size: ButtonSize.small,
                                fullWidth: false,
                              ),
                            ],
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
      ),
    );
  }
}
