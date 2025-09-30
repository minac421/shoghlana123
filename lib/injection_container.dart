import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'core/api/api_client.dart';
import 'core/mock/mock_api_adapter.dart';
import 'features/auth/data/datasources/auth_local_datasource.dart';
import 'features/auth/data/datasources/auth_remote_datasource.dart';
import 'features/auth/data/repositories/user_repository.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/chat/data/datasources/chat_local_datasource.dart';
import 'features/chat/data/datasources/chat_remote_data_source.dart';
import 'features/chat/data/repositories/chat_repository_impl.dart';
import 'features/chat/data/repositories/chat_repository_supabase.dart';
import 'features/chat/domain/repositories/chat_repository.dart';
import 'features/chat/domain/usecases/get_chats_usecase.dart';
import 'features/chat/domain/usecases/get_chat_messages_usecase.dart';
import 'features/chat/domain/usecases/send_text_message_usecase.dart';
import 'features/chat/domain/usecases/send_image_message_usecase.dart';
import 'features/chat/domain/usecases/send_location_message_usecase.dart';
import 'features/chat/presentation/cubit/chat_cubit.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/data/repositories/auth_repository_supabase.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/workers/data/repositories/worker_repository.dart';
import 'features/workers/data/repositories/worker_repository_supabase.dart';
import 'features/workers/presentation/cubit/worker_cubit.dart';
import 'features/reviews/data/repositories/review_repository.dart';
import 'features/reviews/data/repositories/review_repository_supabase.dart';
import 'features/reviews/presentation/cubit/review_cubit.dart';
import 'features/auth/data/repositories/document_repository.dart';
import 'features/auth/presentation/cubit/document_cubit.dart';
import 'features/orders/data/repositories/order_repository.dart';
import 'features/orders/data/repositories/order_repository_supabase.dart';
import 'features/orders/presentation/cubit/order_cubit.dart';
import 'core/services/notification_service.dart';
import 'core/services/notification_service_supabase.dart';
import 'core/services/osm_search_service.dart';
import 'core/mock/mock_osm_search_service.dart' as mock;
import 'core/config/api_config.dart'; // استيراد ملف الإعدادات

final sl = GetIt.instance;

// تغيير هذا المتغير للتبديل بين استخدام API وهمي أو حقيقي
const bool useMockApi = false;

Future<void> init() async {
  // تهيئة الخدمات المشتركة
  await _initExternalDependencies();

  // تهيئة ميزة المصادقة
  await _initAuthFeature();

  // تهيئة ميزة المحادثات
  await _initChatFeature();

  // تهيئة ميزة الصنايعي
  await _initWorkerFeature();

  // تهيئة ميزة التقييمات
  await _initReviewsFeature();

  await _initDocumentFeature();

  // تهيئة ميزة الطلبات
  await _initOrdersFeature();

  // خدمات OpenStreetMap
  if (kDebugMode) {
    sl.registerLazySingleton<OsmSearchService>(
        () => mock.MockOsmSearchService());
  } else {
    sl.registerLazySingleton<OsmSearchService>(
        () => OsmSearchService(client: sl()));
  }
}

Future<void> _initExternalDependencies() async {
  // تهيئة SharedPreferences
  if (!sl.isRegistered<SharedPreferences>()) {
    final sharedPreferences = await SharedPreferences.getInstance();
    sl.registerLazySingleton(() => sharedPreferences);
  }

  // تهيئة HTTP Client
  if (!sl.isRegistered<http.Client>()) {
    sl.registerLazySingleton(() => http.Client());
  }

  // تسجيل ApiClient أو MockApiAdapter حسب useMockApi
  if (!sl.isRegistered<ApiClient>()) {
    if (useMockApi) {
      // استخدام API وهمي
      sl.registerLazySingleton<ApiClient>(() => MockApiAdapter(
            sharedPreferences: sl(),
          ));
    } else {
      // استخدام API حقيقي
      sl.registerLazySingleton(() => ApiClient(
            client: sl(),
            sharedPreferences: sl(),
          ));
    }
  }

  // تسجيل Supabase Client
  if (!sl.isRegistered<SupabaseClient>()) {
    sl.registerLazySingleton<SupabaseClient>(() => Supabase.instance.client);
  }

  // تسجيل Google Sign In
  if (!sl.isRegistered<GoogleSignIn>()) {
    sl.registerLazySingleton<GoogleSignIn>(
        () => GoogleSignIn(serverClientId: GoogleConfig.webClientId));
  }

  // تسجيل خدمة الإشعارات - استخدام Supabase بدلاً من Mock
  if (!sl.isRegistered<NotificationService>()) {
    sl.registerLazySingleton<NotificationService>(
      () => NotificationServiceSupabase(supabaseClient: sl()),
    );
  }
}

Future<void> _initAuthFeature() async {
  // Cubit
  sl.registerFactory(() => AuthCubit(
        userRepository: sl(),
        authRepository: sl(),
      ));

  // Repository
  sl.registerLazySingleton<UserRepository>(() => UserRepository(
        remoteDataSource: sl(),
        localDataSource: sl(),
      ));
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositorySupabase(
        supabaseClient: sl(),
        sharedPreferences: sl(),
        googleSignIn: sl(),
      ));

  // Data sources
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(apiClient: sl()),
  );

  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(sharedPreferences: sl()),
  );
}

Future<void> _initChatFeature() async {
  // Cubit
  sl.registerFactory(() => ChatCubit(
        getChatsUseCase: sl(),
        getChatMessagesUseCase: sl(),
        sendTextMessageUseCase: sl(),
        sendImageMessageUseCase: sl(),
        sendLocationMessageUseCase: sl(),
      ));

  // Use cases
  sl.registerLazySingleton(() => GetChatsUseCase(sl()));
  sl.registerLazySingleton(() => GetChatMessagesUseCase(sl()));
  sl.registerLazySingleton(() => SendTextMessageUseCase(sl()));
  sl.registerLazySingleton(() => SendImageMessageUseCase(sl()));
  sl.registerLazySingleton(() => SendLocationMessageUseCase(sl()));

  // Repository
  sl.registerLazySingleton<ChatRepository>(() => ChatRepositorySupabase(
        supabaseClient: sl(),
      ));

  // Data sources
  sl.registerLazySingleton<ChatLocalDataSource>(() => ChatLocalDataSourceImpl(
        sharedPreferences: sl(),
      ));

  sl.registerLazySingleton<ChatRemoteDataSource>(
    () => ChatRemoteDataSourceImpl(
      client: sl(),
      baseUrl: 'https://api.shoglana.com/v1',
    ),
  );
}

Future<void> _initWorkerFeature() async {
  // تسجيل WorkerRepository - استخدام Supabase بدلاً من REST API + Mock fallback
  sl.registerLazySingleton<WorkerRepository>(() => WorkerRepositorySupabase(
        supabaseClient: sl(),
      ));

  // تسجيل WorkerCubit
  sl.registerFactory(() => WorkerCubit(
        workerRepository: sl(),
      ));
}

Future<void> _initReviewsFeature() async {
  // تسجيل ReviewRepository - استخدام Supabase بدلاً من REST API + Mock fallback
  sl.registerLazySingleton<ReviewRepository>(() => ReviewRepositorySupabase(
        supabaseClient: sl(),
      ));

  // تسجيل ReviewCubit
  sl.registerFactory(() => ReviewCubit(
        reviewRepository: sl(),
      ));
}

Future<void> _initDocumentFeature() async {
  // تسجيل DocumentRepository
  sl.registerLazySingleton<DocumentRepository>(
    () => DocumentRepositoryImpl(),
  );

  // تسجيل DocumentCubit
  sl.registerFactory(
    () => DocumentCubit(documentRepository: sl()),
  );
}

Future<void> _initOrdersFeature() async {
  // تسجيل OrderRepository - استخدام Supabase بدلاً من Mock
  sl.registerLazySingleton<OrderRepository>(() => OrderRepositorySupabase(
        supabaseClient: sl(),
      ));

  // تسجيل OrderCubit
  sl.registerFactory(() => OrderCubit(
        orderRepository: sl(),
        notificationService: sl(),
      ));
}
