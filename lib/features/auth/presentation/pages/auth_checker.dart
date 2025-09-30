import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../../../home/presentation/pages/main_layout.dart';
import '../../../workers/presentation/pages/worker_layout.dart';
import '../../domain/entities/auth_user.dart';
import 'welcome_page.dart';
import 'user_type_selection_page.dart';
import '../../../onboarding/presentation/pages/splash_screen.dart';

class AuthChecker extends StatelessWidget {
  const AuthChecker({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        // التحقق من حالة المصادقة
        if (state.status == AuthStatus.initial) {
          context.read<AuthCubit>().checkAuthStatus();
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Theme.of(context).primaryColor,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'جاري التحقق من حسابك...',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          );
        } else if (state.status == AuthStatus.loading) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // إذا كان المستخدم مسجل الدخول
        if (state.isAuthenticated && state.user != null) {
          print('🔍 AuthChecker Debug - User authenticated:');
          print('  - ID: ${state.user!.id}');
          print('  - Name: ${state.user!.name}');
          print('  - Email: ${state.user!.email}');
          print('  - Type: ${state.user!.type}');
          print(
              '  - needsUserTypeSelection: ${state.user!.needsUserTypeSelection}');

          // التحقق من حاجة المستخدم لاختيار نوع الحساب
          if (state.user!.needsUserTypeSelection) {
            print('  ➡️ Redirecting to UserTypeSelectionPage');
            // عرض صفحة اختيار نوع المستخدم
            return const UserTypeSelectionPage();
          }

          // التحقق من نوع المستخدم
          if (state.user!.isWorker) {
            print('  ➡️ Redirecting to WorkerLayout');
            // توجيه الصنايعي لواجهته الخاصة
            return const WorkerLayout();
          } else if (state.user!.isClient) {
            print('  ➡️ Redirecting to MainLayout (Client)');
            // توجيه العميل لواجهته الخاصة
            return const MainLayout();
          } else {
            print('  ➡️ Redirecting to MainLayout (Default)');
            // توجيه المستخدمين الآخرين لواجهة العميل (افتراضية)
            return const MainLayout();
          }
        }

        // إذا كان المستخدم غير مسجل دخول
        return const WelcomePage();
      },
    );
  }
}
