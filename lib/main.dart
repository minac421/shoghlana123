import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/constants/strings.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/auth/presentation/pages/welcome_page.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/auth/presentation/pages/register_page.dart';
import 'features/auth/presentation/pages/craftsman_register_page.dart';
import 'features/auth/presentation/pages/client_register_page.dart';
import 'features/auth/presentation/pages/user_type_selection_page.dart';
import 'features/auth/presentation/pages/unified_register_page.dart';
import 'features/home/presentation/pages/main_layout.dart';
import 'features/home/presentation/pages/all_services_page.dart';
import 'features/orders/presentation/pages/orders_page.dart';
import 'features/orders/presentation/pages/order_details_page.dart';
import 'features/orders/presentation/cubit/order_cubit.dart';
import 'features/auth/presentation/pages/auth_checker.dart';
import 'features/workers/presentation/pages/worker_layout.dart';
import 'features/profile/presentation/pages/profile_page.dart';
import 'features/notifications/presentation/cubit/notification_cubit.dart';
import 'features/notifications/data/repositories/notification_repository.dart';
import 'features/notifications/presentation/pages/notifications_page.dart';
/* removed: unused import notification_service */
import 'package:http/http.dart' as http;

// إضافة مسارات المشرف الرئيسي
import 'features/admin/presentation/pages/admin_login_page.dart';
import 'features/admin/presentation/pages/admin_dashboard_page.dart';

// إضافة ميزة المحادثات
import 'features/chat/presentation/pages/chats_page.dart';
import 'features/chat/presentation/cubit/chat_cubit.dart';
import 'injection_container.dart' as di;

// إضافة شاشة عرض وتتبع الموقع
import 'features/workers/presentation/screens/worker_location_demo_screen.dart';

import 'features/onboarding/presentation/pages/splash_screen.dart';
import 'core/theme/app_theme.dart' as custom_theme;
import 'features/workers/presentation/pages/worker_active_order_details_page.dart';
import 'features/workers/presentation/pages/worker_orders_page.dart';
import 'features/workers/presentation/cubit/worker_cubit.dart';
import 'features/auth/presentation/pages/document_verification_page.dart';
import 'features/auth/presentation/cubit/document_cubit.dart';
import 'features/location/demo/osm_demo_page.dart';
/* removed: unused import ad_service */
import 'core/config/api_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // تهيئة Supabase مع fallback في وضع التطوير إذا لم تُمرر قيم dart-define
  final String effectiveSupabaseUrl = (SupabaseConfig.url.isNotEmpty)
      ? SupabaseConfig.url
      : (kDebugMode ? 'https://fsygfphjofamppztojag.supabase.co' : '');
  final String effectiveSupabaseAnonKey = (SupabaseConfig.anonKey.isNotEmpty)
      ? SupabaseConfig.anonKey
      : (kDebugMode
          ? 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImZzeWdmcGhqb2ZhbXBwenRvamFnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTE4NDQ1MDIsImV4cCI6MjA2NzQyMDUwMn0.LybEkzSzmejSs4T0GDdkmE1l0MqgrLwQyFIcItr6pcI'
          : '');

  if (effectiveSupabaseUrl.isEmpty || effectiveSupabaseAnonKey.isEmpty) {
    // في نسخة الإنتاج لو القيم فاضية، اعرض شاشة بسيطة بدل كراش
    runApp(const _EnvErrorApp());
    return;
  }

  await Supabase.initialize(
    url: effectiveSupabaseUrl,
    anonKey: effectiveSupabaseAnonKey,
  );

  // تهيئة الـ dependency injection
  await di.init();

  // تعطيل تهيئة خدمة الإعلانات مؤقتاً لحل مشكلة crash
  // await AdService.instance.initialize();

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(
          create: (context) => di.sl<AuthCubit>(),
        ),
        BlocProvider<NotificationCubit>(
          create: (context) => NotificationCubit(
            notificationRepository: NotificationRepositoryImpl(
              client: http.Client(),
            ),
          ),
        ),
        BlocProvider<OrderCubit>(
          create: (context) => di.sl<OrderCubit>(),
        ),
        // إضافة WorkerCubit
        BlocProvider<WorkerCubit>(
          create: (context) => di.sl<WorkerCubit>(),
        ),
        // إضافة ChatCubit
        BlocProvider<ChatCubit>(
          create: (context) => di.sl<ChatCubit>(),
        ),
        // إضافة DocumentCubit
        BlocProvider<DocumentCubit>(
          create: (context) => di.sl<DocumentCubit>(),
        ),
      ],
      child: MaterialApp(
        title: 'شغلانة',
        debugShowCheckedModeBanner: false,
        theme: custom_theme.AppTheme.lightTheme,
        locale: const Locale('ar', 'EG'),
        supportedLocales: const [
          Locale('ar', 'EG'),
        ],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const SplashScreen(),
        routes: {
          SplashScreen.routeName: (context) => const SplashScreen(),
          '/auth_checker': (context) => const AuthChecker(),
          '/welcome': (context) => const WelcomePage(),
          '/login': (context) => const LoginPage(),
          '/register': (context) => const RegisterPage(userType: 'client'),
          '/craftsman-register': (context) => const CraftsmanRegisterPage(),
          '/client-register': (context) => const ClientRegisterPage(),
          '/user-type-selection': (context) => const UserTypeSelectionPage(),
          '/unified-register': (context) => const UnifiedRegisterPage(),
          '/home': (context) => const MainLayout(),
          '/worker': (context) => const WorkerLayout(),
          '/orders': (context) => const OrdersPage(),
          '/profile': (context) => const ProfilePage(),
          '/notifications': (context) => const NotificationsPage(),
          '/chats': (context) => const ChatsPage(),
          '/all-services': (context) => const AllServicesPage(),
          '/worker/requests': (context) => const WorkerOrdersPage(),

          // إضافة شاشة تتبع الموقع الوهمية
          '/worker-location-demo': (context) =>
              const WorkerLocationDemoScreen(),

          // إضافة مسارات المشرف الرئيسي
          '/admin/login': (context) => const AdminLoginPage(),
          '/admin/dashboard': (context) => const AdminDashboardPage(),
          '/document-verification': (context) => DocumentVerificationPage(
                userId: (ModalRoute.of(context)?.settings.arguments
                        as Map<String, dynamic>)['userId'] ??
                    '',
                userName: (ModalRoute.of(context)?.settings.arguments
                        as Map<String, dynamic>)['userName'] ??
                    '',
              ),
          '/osm_demo': (context) => const OpenStreetMapDemoPage(),
        },
        // استخدام onGenerateRoute للمسارات التي تحتاج معلومات إضافية مثل معرف الطلب
        onGenerateRoute: (settings) {
          if (settings.name?.startsWith('/order-details/') ?? false) {
            // استخراج معرف الطلب من المسار
            final orderId = settings.name!.split('/').last;
            return MaterialPageRoute(
              builder: (context) => OrderDetailsPage(orderId: orderId),
              settings: settings,
            );
          }

          // مسار تفاصيل الطلب النشط للصنايعي
          if (settings.name?.startsWith('/worker-order-details/') ?? false) {
            // استخراج معرف الطلب من المسار
            final orderId = settings.name!.split('/').last;
            return MaterialPageRoute(
              builder: (context) =>
                  WorkerActiveOrderDetailsPage(orderId: orderId),
              settings: settings,
            );
          }

          return null;
        },
      ),
    );
  }
}

class _EnvErrorApp extends StatelessWidget {
  const _EnvErrorApp();

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Text(
            'بيئة التشغيل غير مُهيأة. شغّل التطبيق بأوامر البناء أو وفّر متغيرات البيئة.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

class EmptyPage extends StatelessWidget {
  final String title;

  const EmptyPage({
    super.key,
    this.title = 'صفحة فارغة',
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Text(title, style: Theme.of(context).textTheme.headlineMedium),
      ),
    );
  }
}

// صفحة اختبار تصميم التطبيق
class ThemeTestPage extends StatelessWidget {
  const ThemeTestPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.appName),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // العناوين
            Text('عنوان كبير', style: theme.textTheme.headlineLarge),
            const SizedBox(height: 8),
            Text('عنوان متوسط', style: theme.textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text('عنوان صغير', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 24),

            // النصوص
            Text('نص كبير للمحتوى', style: theme.textTheme.bodyLarge),
            const SizedBox(height: 8),
            Text('نص متوسط للمحتوى', style: theme.textTheme.bodyMedium),
            const SizedBox(height: 8),
            Text('نص صغير للمحتوى', style: theme.textTheme.bodySmall),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
