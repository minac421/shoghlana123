import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/worker_cubit.dart';
import '../cubit/worker_state.dart';
import '../../../../injection_container.dart' as di;
import 'worker_home_page.dart';
import 'worker_orders_page.dart';
import 'worker_messages_page.dart';
import 'worker_profile_page.dart';
import 'worker_settings_page.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/unified_button.dart';
import '../../../../core/constants/strings.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../../auth/domain/entities/auth_user.dart';
import '../../../auth/domain/models/user_model.dart';

class WorkerLayout extends StatefulWidget {
  const WorkerLayout({Key? key}) : super(key: key);

  @override
  State<WorkerLayout> createState() => _WorkerLayoutState();
}

class _WorkerLayoutState extends State<WorkerLayout> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const WorkerHomePage(),
    const WorkerOrdersPage(),
    const WorkerMessagesPage(),
    const WorkerProfilePage(),
    const WorkerSettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    // التأكد من وجود مستخدم مصادق
    final authState = context.watch<AuthCubit>().state;

    // إضافة رسائل تشخيصية
    print('🔍 WorkerLayout Debug - Auth State:');
    print('  - Status: ${authState.status}');
    print('  - User: ${authState.user != null ? "Found" : "Null"}');
    if (authState.user != null) {
      print('  - User ID: ${authState.user!.id}');
      print('  - User Name: ${authState.user!.name}');
      print('  - User Type: ${authState.user!.type}');
    }
    print('  - Error: ${authState.errorMessage}');

    // تحديث منطق التحقق: إذا كان المستخدم موجود، فلا نعرض شاشة تسجيل الدخول حتى لو كانت الحالة error
    if (authState.user == null) {
      print('🔍 WorkerLayout Debug - Showing login prompt because:');
      print('  - Status: ${authState.status}');
      print('  - User is null: ${authState.user == null}');

      return Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.person_off,
                  size: 80,
                  color: AppTheme.primaryColor,
                ),
                const SizedBox(height: 24),
                Text(
                  'يجب تسجيل الدخول للوصول إلى هذه الصفحة',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                UnifiedButton(
                  text: 'تسجيل الدخول',
                  onPressed: () {
                    Navigator.pushReplacementNamed(context, '/login');
                  },
                  type: ButtonType.primary,
                  size: ButtonSize.medium,
                  fullWidth: false,
                ),
                const SizedBox(height: 16),
                UnifiedButton(
                  text: 'إعادة التحقق',
                  onPressed: () {
                    print('🔍 WorkerLayout Debug - Re-checking auth status');
                    context.read<AuthCubit>().checkAuthStatus();
                  },
                  type: ButtonType.secondary,
                  size: ButtonSize.medium,
                  fullWidth: false,
                ),
              ],
            ),
          ),
        ),
      );
    }

    // تحويل AuthUser إلى UserModel
    final user = _convertAuthUserToUserModel(authState.user!);

    return BlocProvider(
      create: (context) => di.sl<WorkerCubit>()..getWorkerStatus(user.id),
      child: BlocConsumer<WorkerCubit, WorkerState>(
        listener: (context, state) {
          // هنا يمكن معالجة التغييرات في الحالة
        },
        builder: (context, state) {
          return Scaffold(
            backgroundColor: AppTheme.backgroundColor,
            body: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _pages[_selectedIndex],
            ),
            bottomNavigationBar: BottomNavigationBar(
              currentIndex: _selectedIndex,
              selectedItemColor: AppTheme.primaryColor,
              unselectedItemColor: AppTheme.textLight,
              backgroundColor: AppTheme.cardColor,
              type: BottomNavigationBarType.fixed,
              elevation: 8,
              selectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: 12,
              ),
              onTap: (index) {
                setState(() {
                  _selectedIndex = index;
                });
              },
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home_rounded),
                  label: 'الرئيسية',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.assignment_outlined),
                  label: 'طلباتي',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.message_outlined),
                  label: 'الرسائل',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person_outline),
                  label: 'الملف الشخصي',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.settings_outlined),
                  label: 'الإعدادات',
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  UserModel _convertAuthUserToUserModel(AuthUser authUser) {
    UserType userType = UserType.worker;
    if (authUser.isClient) {
      userType = UserType.client;
    } else if (authUser.isSuperAdmin) {
      userType = UserType.admin;
    }

    return UserModel(
      id: authUser.id,
      name: authUser.name,
      email: authUser.email,
      phone: authUser.phone,
      type: userType,
      imageUrl: authUser.profileImage,
    );
  }
}
