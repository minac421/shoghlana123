import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/unified_app_bar.dart';
import '../../../../core/widgets/unified_button.dart';
import '../../../../core/widgets/unified_card.dart';
import '../../../../core/animations/fade_slide_animation.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';

class UserTypeSelectionPage extends StatefulWidget {
  const UserTypeSelectionPage({super.key});

  @override
  State<UserTypeSelectionPage> createState() => _UserTypeSelectionPageState();
}

class _UserTypeSelectionPageState extends State<UserTypeSelectionPage> {
  String? _selectedUserType;
  bool _isLoading = false;

  void _selectUserType(String userType) {
    setState(() {
      _selectedUserType = userType;
    });
  }

  void _confirmSelection() async {
    if (_selectedUserType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى اختيار نوع الحساب'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // تحديث نوع المستخدم في AuthCubit
    final authCubit = context.read<AuthCubit>();
    await authCubit.updateUserType(_selectedUserType!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('اختيار نوع الحساب'),
        backgroundColor: AppTheme.backgroundColor,
        elevation: 0,
        automaticallyImplyLeading: false,
        centerTitle: true,
      ),
      body: BlocListener<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state.status == AuthStatus.authenticated && state.user != null) {
            // توجيه المستخدم حسب نوع الحساب المحدث
            if (state.user!.type == 'worker') {
              Navigator.pushReplacementNamed(context, '/worker');
            } else {
              Navigator.pushReplacementNamed(context, '/home');
            }
          } else if (state.status == AuthStatus.error) {
            setState(() {
              _isLoading = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage ?? 'حدث خطأ'),
                backgroundColor: AppTheme.errorColor,
              ),
            );
          }
        },
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // عنوان الصفحة
                FadeSlideAnimation(
                  child: Column(
                    children: [
                      Icon(
                        Icons.person_pin,
                        size: 80,
                        color: AppTheme.primaryColor,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'اختر نوع حسابك',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textDark,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'لتخصيص تجربتك في التطبيق',
                        style: TextStyle(
                          fontSize: 16,
                          color: AppTheme.textMedium,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                  index: 0,
                ),

                const SizedBox(height: 48),

                // خيارات نوع المستخدم
                Expanded(
                  child: Column(
                    children: [
                      // خيار العميل
                      FadeSlideAnimation(
                        child: GestureDetector(
                          onTap: () => _selectUserType('client'),
                          child: Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: _selectedUserType == 'client'
                                  ? AppTheme.primaryColor.withOpacity(0.1)
                                  : AppTheme.cardColor,
                              border: Border.all(
                                color: _selectedUserType == 'client'
                                    ? AppTheme.primaryColor
                                    : Colors.transparent,
                                width: 2,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.person,
                                  size: 48,
                                  color: _selectedUserType == 'client'
                                      ? AppTheme.primaryColor
                                      : AppTheme.textMedium,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'عميل',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: _selectedUserType == 'client'
                                        ? AppTheme.primaryColor
                                        : AppTheme.textDark,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'أحتاج خدمات الصنايعية والحرفيين',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: AppTheme.textMedium,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                if (_selectedUserType == 'client')
                                  Container(
                                    margin: const EdgeInsets.only(top: 12),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: AppTheme.primaryColor,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: const Text(
                                      'محدد',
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
                        index: 1,
                      ),

                      const SizedBox(height: 20),

                      // خيار الصنايعي
                      FadeSlideAnimation(
                        child: GestureDetector(
                          onTap: () => _selectUserType('worker'),
                          child: Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: _selectedUserType == 'worker'
                                  ? AppTheme.primaryColor.withOpacity(0.1)
                                  : AppTheme.cardColor,
                              border: Border.all(
                                color: _selectedUserType == 'worker'
                                    ? AppTheme.primaryColor
                                    : Colors.transparent,
                                width: 2,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.engineering,
                                  size: 48,
                                  color: _selectedUserType == 'worker'
                                      ? AppTheme.primaryColor
                                      : AppTheme.textMedium,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'صنايعي',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: _selectedUserType == 'worker'
                                        ? AppTheme.primaryColor
                                        : AppTheme.textDark,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'أقدم خدمات مهنية وحرفية للعملاء',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: AppTheme.textMedium,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                if (_selectedUserType == 'worker')
                                  Container(
                                    margin: const EdgeInsets.only(top: 12),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: AppTheme.primaryColor,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: const Text(
                                      'محدد',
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
                        index: 2,
                      ),
                    ],
                  ),
                ),

                // زر التأكيد
                FadeSlideAnimation(
                  child: UnifiedButton(
                    text: 'تأكيد الاختيار',
                    onPressed: _confirmSelection,
                    isLoading: _isLoading,
                    type: ButtonType.primary,
                    size: ButtonSize.large,
                    icon: Icons.check,
                  ),
                  index: 3,
                ),

                const SizedBox(height: 16),

                // رابط تسجيل الخروج
                FadeSlideAnimation(
                  child: UnifiedButton(
                    text: 'تسجيل الخروج',
                    onPressed: () {
                      context.read<AuthCubit>().logout();
                    },
                    type: ButtonType.text,
                    size: ButtonSize.medium,
                    fullWidth: false,
                  ),
                  index: 4,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
