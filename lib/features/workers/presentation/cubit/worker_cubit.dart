import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:async';
import '../../data/repositories/worker_repository.dart';
import '../../domain/models/worker_active_order_model.dart';
import '../../domain/models/worker_time_tracking_model.dart';
import '../../domain/models/worker_location_model.dart';
import 'worker_state.dart';

class WorkerCubit extends Cubit<WorkerState> {
  final WorkerRepository _workerRepository;

  // متتبع الموقع
  Timer? _locationUpdateTimer;
  StreamSubscription<Position>? _positionStream;
  RealtimeChannel? _ordersChannel;
  String? _currentWorkerUserId;

  WorkerCubit({required WorkerRepository workerRepository})
      : _workerRepository = workerRepository,
        super(WorkerState.initial());

  /// جلب حالة الصنايعي الحالية
  Future<void> getWorkerStatus(String workerId) async {
    emit(state.copyWith(status: WorkerStateStatus.loading));

    try {
      final workerStatus = await _workerRepository.getWorkerStatus(workerId);

      emit(state.copyWith(
        status: WorkerStateStatus.loaded,
        workerStatus: workerStatus,
        errorMessage: null,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: WorkerStateStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  /// تحديث حالة توفر الصنايعي
  Future<void> updateAvailabilityStatus(
      String workerId, bool isAvailable) async {
    // نحفظ الحالة السابقة
    final previousState = state;
    final previousWorkerStatus = state.workerStatus;

    if (previousWorkerStatus == null) {
      await getWorkerStatus(workerId);
      return updateAvailabilityStatus(workerId, isAvailable);
    }

    // تحديث الحالة محلياً أولاً (optimistic update)
    final updatedStatus = previousWorkerStatus.copyWith(
      isAvailable: isAvailable,
      lastStatusUpdate: DateTime.now(),
    );

    emit(state.copyWith(
      status: WorkerStateStatus.loading,
      workerStatus: updatedStatus,
    ));

    try {
      // إرسال الطلب إلى الخادم
      final success = await _workerRepository.updateAvailabilityStatus(
          workerId, isAvailable);

      if (success) {
        emit(state.copyWith(
          status: WorkerStateStatus.loaded,
          errorMessage: null,
        ));

        // بعد التحديث، نجلب الحالة الجديدة من الخادم لضمان المزامنة
        await Future.delayed(const Duration(milliseconds: 300));
        await getWorkerStatus(workerId);
      } else {
        // إذا فشل التحديث، نرجع إلى الحالة السابقة
        emit(previousState.copyWith(
          status: WorkerStateStatus.error,
          errorMessage: 'فشل تحديث حالة التواجد',
        ));
      }
    } catch (e) {
      // في حالة حدوث خطأ، نرجع إلى الحالة السابقة
      emit(previousState.copyWith(
        status: WorkerStateStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  /// جلب الطلبات القريبة المتاحة
  Future<void> getNearbyRequests(String workerId) async {
    print('🚀 [WorkerCubit] بدء جلب الطلبات القريبة للعامل: $workerId');
    emit(state.copyWith(
      loadingRequests: true,
      errorMessage: null, // مسح أي خطأ سابق
    ));

    try {
      final requests = await _workerRepository.getNearbyRequests(workerId);
      print('✅ [WorkerCubit] تم جلب ${requests.length} طلبات بنجاح.');

      if (requests.isEmpty) {
        print('ℹ️ [WorkerCubit] لا توجد طلبات متاحة حالياً.');
      }

      emit(state.copyWith(
        nearbyRequests: requests,
        loadingRequests: false,
      ));
    } catch (e) {
      print('❌ [WorkerCubit] خطأ فادح أثناء جلب الطلبات: ${e.toString()}');
      emit(state.copyWith(
        loadingRequests: false,
        errorMessage: 'فشل في جلب الطلبات القريبة: ${e.toString()}',
      ));
    }
  }

  /// جلب تفاصيل طلب معين
  Future<void> getRequestDetails(String requestId) async {
    print('🔄 [WorkerCubit] بدء جلب تفاصيل الطلب: $requestId');

    emit(state.copyWith(
      status: WorkerStateStatus.requestLoading,
    ));

    try {
      print('📞 [WorkerCubit] استدعاء repository لجلب تفاصيل الطلب');
      final request = await _workerRepository.getRequestDetails(requestId);

      print('✅ [WorkerCubit] تم جلب تفاصيل الطلب بنجاح: ${request.clientName}');

      emit(state.copyWith(
        status: WorkerStateStatus.requestSuccess,
        selectedRequest: request,
        errorMessage: null,
      ));
    } catch (e) {
      print('❌ [WorkerCubit] خطأ في جلب تفاصيل الطلب: ${e.toString()}');

      emit(state.copyWith(
        status: WorkerStateStatus.requestError,
        errorMessage: 'فشل في جلب تفاصيل الطلب: ${e.toString()}',
      ));
    }
  }

  /// قبول طلب
  Future<void> acceptRequest(String workerId, String requestId) async {
    emit(state.copyWith(
      status: WorkerStateStatus.requestLoading,
    ));

    try {
      final success =
          await _workerRepository.acceptRequest(workerId, requestId);

      if (success) {
        // تحديث قائمة الطلبات بعد القبول
        final updatedRequests = state.nearbyRequests
            .where((request) => request.id != requestId)
            .toList();

        emit(state.copyWith(
          status: WorkerStateStatus.requestSuccess,
          nearbyRequests: updatedRequests,
          errorMessage: null,
        ));

        // إعادة تحميل الطلبات النشطة لإظهار الطلب المقبول
        await getActiveOrders(workerId);
      } else {
        emit(state.copyWith(
          status: WorkerStateStatus.requestError,
          errorMessage: 'فشل في قبول الطلب',
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        status: WorkerStateStatus.requestError,
        errorMessage: 'فشل في قبول الطلب: ${e.toString()}',
      ));
    }
  }

  /// رفض طلب
  Future<void> rejectRequest(String workerId, String requestId) async {
    emit(state.copyWith(
      status: WorkerStateStatus.requestLoading,
    ));

    try {
      final success =
          await _workerRepository.rejectRequest(workerId, requestId);

      if (success) {
        // تحديث قائمة الطلبات بعد الرفض
        final updatedRequests = state.nearbyRequests
            .where((request) => request.id != requestId)
            .toList();

        emit(state.copyWith(
          status: WorkerStateStatus.requestSuccess,
          nearbyRequests: updatedRequests,
          errorMessage: null,
        ));
      } else {
        emit(state.copyWith(
          status: WorkerStateStatus.requestError,
          errorMessage: 'فشل في رفض الطلب',
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        status: WorkerStateStatus.requestError,
        errorMessage: 'فشل في رفض الطلب: ${e.toString()}',
      ));
    }
  }

  /// جلب الطلبات النشطة للصنايعي
  Future<void> getActiveOrders(String workerId) async {
    emit(state.copyWith(
      loadingOrders: true,
    ));

    try {
      final orders = await _workerRepository.getActiveOrders(workerId);

      emit(state.copyWith(
        activeOrders: orders,
        loadingOrders: false,
        errorMessage: null,
      ));
    } catch (e) {
      emit(state.copyWith(
        loadingOrders: false,
        errorMessage: 'فشل في جلب الطلبات النشطة: ${e.toString()}',
      ));
    }
  }

  /// الاشتراك في Realtime لتغييرات الطلبات الخاصة بالصنايعي
  Future<void> startOrdersRealtimeForWorker(String workerUserId) async {
    if (_currentWorkerUserId == workerUserId && _ordersChannel != null) return;
    _currentWorkerUserId = workerUserId;
    await stopOrdersRealtimeForWorker();

    final client = Supabase.instance.client;
    // جلب workers.id المقابل ل userId للاستخدام في الفلترة
    String? workerRowId;
    try {
      final data = await client
          .from('workers')
          .select('id')
          .eq('user_id', workerUserId)
          .maybeSingle();
      if (data != null) {
        workerRowId = data['id'] as String?;
      }
    } catch (_) {}

    if (workerRowId == null) return;

    _ordersChannel = client.channel('orders_changes_worker_$workerUserId');
    _ordersChannel!.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'orders',
      filter: PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'worker_id',
        value: workerRowId,
      ),
      callback: (payload) async {
        try {
          await getActiveOrders(workerUserId);
        } catch (_) {}
      },
    );
    await _ordersChannel!.subscribe();
  }

  Future<void> stopOrdersRealtimeForWorker() async {
    if (_ordersChannel != null) {
      try {
        await _ordersChannel!.unsubscribe();
      } catch (_) {}
      _ordersChannel = null;
    }
  }

  /// تحديث حالة طلب
  Future<void> updateOrderStatus(String orderId, String status,
      {String? note}) async {
    emit(state.copyWith(
      status: WorkerStateStatus.orderLoading,
    ));

    try {
      final success = await _workerRepository.updateOrderStatus(orderId, status,
          note: note);

      if (success) {
        // تحديث الطلب في القائمة
        final updatedOrders = state.activeOrders.map((order) {
          if (order.id == orderId) {
            // إضافة الملاحظة في حالة وجودها
            List<String> updatedNotes = List.from(order.notes);
            if (note != null && note.isNotEmpty) {
              updatedNotes.add(note);
            }

            return order.copyWith(
              status: status,
              notes: updatedNotes,
            );
          }
          return order;
        }).toList();

        emit(state.copyWith(
          status: WorkerStateStatus.orderSuccess,
          activeOrders: updatedOrders,
          errorMessage: null,
        ));
      } else {
        emit(state.copyWith(
          status: WorkerStateStatus.orderError,
          errorMessage: 'فشل في تحديث حالة الطلب',
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        status: WorkerStateStatus.orderError,
        errorMessage: 'فشل في تحديث حالة الطلب: ${e.toString()}',
      ));
    }
  }

  /// إضافة ملاحظة للطلب
  Future<void> addOrderNote(String orderId, String note) async {
    if (note.isEmpty) {
      return;
    }

    emit(state.copyWith(
      status: WorkerStateStatus.orderLoading,
    ));

    try {
      final success = await _workerRepository.addOrderNote(orderId, note);

      if (success) {
        // تحديث الطلب في القائمة
        final updatedOrders = state.activeOrders.map((order) {
          if (order.id == orderId) {
            List<String> updatedNotes = List.from(order.notes);
            updatedNotes.add(note);

            return order.copyWith(
              notes: updatedNotes,
            );
          }
          return order;
        }).toList();

        emit(state.copyWith(
          status: WorkerStateStatus.orderSuccess,
          activeOrders: updatedOrders,
          errorMessage: null,
        ));
      } else {
        emit(state.copyWith(
          status: WorkerStateStatus.orderError,
          errorMessage: 'فشل في إضافة الملاحظة',
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        status: WorkerStateStatus.orderError,
        errorMessage: 'فشل في إضافة الملاحظة: ${e.toString()}',
      ));
    }
  }

  /// تحميل صورة للطلب
  Future<void> uploadOrderImage(String orderId, String imagePath) async {
    emit(state.copyWith(
      status: WorkerStateStatus.orderLoading,
    ));

    try {
      final success =
          await _workerRepository.uploadOrderImage(orderId, imagePath);

      if (success) {
        // تحديث الطلب في القائمة - في الحالة الحقيقية سيعود مسار الصورة من الخادم
        final updatedOrders = state.activeOrders.map((order) {
          if (order.id == orderId) {
            List<String> updatedImages = List.from(order.images);
            updatedImages.add(imagePath);

            return order.copyWith(
              images: updatedImages,
            );
          }
          return order;
        }).toList();

        emit(state.copyWith(
          status: WorkerStateStatus.orderSuccess,
          activeOrders: updatedOrders,
          errorMessage: null,
        ));
      } else {
        emit(state.copyWith(
          status: WorkerStateStatus.orderError,
          errorMessage: 'فشل في تحميل الصورة',
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        status: WorkerStateStatus.orderError,
        errorMessage: 'فشل في تحميل الصورة: ${e.toString()}',
      ));
    }
  }

  /// إكمال الطلب وإنهاؤه
  Future<void> completeOrder(String orderId,
      {required double finalPrice, String? note}) async {
    emit(state.copyWith(
      status: WorkerStateStatus.orderLoading,
    ));

    try {
      final success = await _workerRepository.completeOrder(
        orderId,
        finalPrice: finalPrice,
        note: note,
      );

      if (success) {
        // إزالة الطلب من قائمة الطلبات النشطة
        final updatedOrders =
            state.activeOrders.where((order) => order.id != orderId).toList();

        emit(state.copyWith(
          status: WorkerStateStatus.orderSuccess,
          activeOrders: updatedOrders,
          errorMessage: null,
        ));
      } else {
        emit(state.copyWith(
          status: WorkerStateStatus.orderError,
          errorMessage: 'فشل في إكمال الطلب',
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        status: WorkerStateStatus.orderError,
        errorMessage: 'فشل في إكمال الطلب: ${e.toString()}',
      ));
    }
  }

  /// تعيين طلب كطلب مختار للعرض
  Future<void> setSelectedOrder(String orderId) async {
    WorkerActiveOrderModel? selectedOrder;

    // البحث محليًا أولاً
    try {
      selectedOrder = state.activeOrders.firstWhere((o) => o.id == orderId);
    } catch (_) {
      // ignore
    }

    if (selectedOrder == null) {
      try {
        final nearbyRequest = state.nearbyRequests.firstWhere(
          (request) => request.id == orderId,
        );
        selectedOrder = WorkerActiveOrderModel(
          id: nearbyRequest.id,
          clientId: nearbyRequest.clientId,
          clientName: nearbyRequest.clientName,
          service: nearbyRequest.service,
          address: nearbyRequest.address,
          startedAt: nearbyRequest.createdAt,
          status: 'accepted',
          description: nearbyRequest.description,
          price: nearbyRequest.price,
          clientPhone: nearbyRequest.clientPhone,
          totalTime: const Duration(seconds: 0),
        );
      } catch (_) {
        // محاولة fetch من الخادم كحل أخير
        try {
          final req = await _workerRepository.getRequestDetails(orderId);
          selectedOrder = WorkerActiveOrderModel(
            id: req.id,
            clientId: req.clientId,
            clientName: req.clientName,
            service: req.service,
            address: req.address,
            startedAt: req.createdAt,
            status: req.status,
            description: req.description,
            price: req.price,
            clientPhone: req.clientPhone,
            totalTime: const Duration(seconds: 0),
          );
        } catch (_) {
          // لا نرمي استثناء حتى لا نكسر الواجهة
        }
      }
    }

    emit(state.copyWith(selectedOrder: selectedOrder));
  }

  /// متغيرات تتبع الوقت
  WorkerTimeTrackingModel? _activeTimeTracking;

  /// بدء تسجيل الوقت للطلب
  Future<void> startTimeTracking(String orderId, String workerId) async {
    emit(state.copyWith(
      status: WorkerStateStatus.timeTrackingLoading,
    ));

    try {
      final timeTracking =
          await _workerRepository.startTimeTracking(orderId, workerId);
      _activeTimeTracking = timeTracking;

      emit(state.copyWith(
        status: WorkerStateStatus.timeTrackingSuccess,
        activeTimeTracking: timeTracking,
        errorMessage: null,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: WorkerStateStatus.timeTrackingError,
        errorMessage: 'فشل في بدء تسجيل الوقت: ${e.toString()}',
      ));
    }
  }

  /// إيقاف تسجيل الوقت للطلب
  Future<void> stopTimeTracking({String? note}) async {
    if (_activeTimeTracking == null) {
      emit(state.copyWith(
        status: WorkerStateStatus.timeTrackingError,
        errorMessage: 'لا يوجد تسجيل وقت نشط',
      ));
      return;
    }

    emit(state.copyWith(
      status: WorkerStateStatus.timeTrackingLoading,
    ));

    try {
      final timeTracking = await _workerRepository.stopTimeTracking(
        _activeTimeTracking!.id,
        note: note,
      );

      _activeTimeTracking = null;

      emit(state.copyWith(
        status: WorkerStateStatus.timeTrackingSuccess,
        activeTimeTracking: null,
        completedTimeTracking: timeTracking,
        errorMessage: null,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: WorkerStateStatus.timeTrackingError,
        errorMessage: 'فشل في إيقاف تسجيل الوقت: ${e.toString()}',
      ));
    }
  }

  /// إضافة استراحة
  Future<void> pauseTimeTracking({String? reason}) async {
    if (_activeTimeTracking == null) {
      emit(state.copyWith(
        status: WorkerStateStatus.timeTrackingError,
        errorMessage: 'لا يوجد تسجيل وقت نشط',
      ));
      return;
    }

    emit(state.copyWith(
      status: WorkerStateStatus.timeTrackingLoading,
    ));

    try {
      final timeTracking = await _workerRepository.pauseTimeTracking(
        _activeTimeTracking!.id,
        reason: reason,
      );

      _activeTimeTracking = timeTracking;

      emit(state.copyWith(
        status: WorkerStateStatus.timeTrackingSuccess,
        activeTimeTracking: timeTracking,
        errorMessage: null,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: WorkerStateStatus.timeTrackingError,
        errorMessage: 'فشل في إضافة استراحة: ${e.toString()}',
      ));
    }
  }

  /// استئناف العمل بعد الاستراحة
  Future<void> resumeTimeTracking() async {
    if (_activeTimeTracking == null) {
      emit(state.copyWith(
        status: WorkerStateStatus.timeTrackingError,
        errorMessage: 'لا يوجد تسجيل وقت نشط',
      ));
      return;
    }

    if (!_activeTimeTracking!.isOnBreak) {
      emit(state.copyWith(
        status: WorkerStateStatus.timeTrackingError,
        errorMessage: 'العامل ليس في استراحة حالياً',
      ));
      return;
    }

    emit(state.copyWith(
      status: WorkerStateStatus.timeTrackingLoading,
    ));

    try {
      final timeTracking = await _workerRepository.resumeTimeTracking(
        _activeTimeTracking!.id,
      );

      _activeTimeTracking = timeTracking;

      emit(state.copyWith(
        status: WorkerStateStatus.timeTrackingSuccess,
        activeTimeTracking: timeTracking,
        errorMessage: null,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: WorkerStateStatus.timeTrackingError,
        errorMessage: 'فشل في استئناف العمل: ${e.toString()}',
      ));
    }
  }

  /// جلب سجلات تسجيل الوقت للطلب
  Future<void> getOrderTimeTrackings(String orderId) async {
    emit(state.copyWith(
      status: WorkerStateStatus.timeTrackingLoading,
    ));

    try {
      final timeTrackings =
          await _workerRepository.getOrderTimeTrackings(orderId);

      emit(state.copyWith(
        status: WorkerStateStatus.timeTrackingSuccess,
        orderTimeTrackings: timeTrackings,
        errorMessage: null,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: WorkerStateStatus.timeTrackingError,
        errorMessage: 'فشل في جلب سجلات الوقت للطلب: ${e.toString()}',
      ));
    }
  }

  /// جلب كل سجلات تسجيل الوقت للصنايعي
  Future<void> getWorkerTimeTrackings(String workerId) async {
    emit(state.copyWith(
      status: WorkerStateStatus.timeTrackingLoading,
    ));

    try {
      final timeTrackings =
          await _workerRepository.getWorkerTimeTrackings(workerId);

      emit(state.copyWith(
        status: WorkerStateStatus.timeTrackingSuccess,
        workerTimeTrackings: timeTrackings,
        errorMessage: null,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: WorkerStateStatus.timeTrackingError,
        errorMessage: 'فشل في جلب سجلات الوقت للصنايعي: ${e.toString()}',
      ));
    }
  }

  /// جلب الموقع الحالي للصنايعي
  Future<void> getWorkerLocation(String workerId) async {
    emit(state.copyWith(
      status: WorkerStateStatus.locationLoading,
    ));

    try {
      final location = await _workerRepository.getWorkerLocation(workerId);

      emit(state.copyWith(
        status: WorkerStateStatus.locationSuccess,
        currentLocation: location,
        errorMessage: null,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: WorkerStateStatus.locationError,
        errorMessage: 'فشل في جلب موقع الصنايعي: ${e.toString()}',
      ));
    }
  }

  /// تحديث موقع الصنايعي
  Future<void> updateWorkerLocation(String workerId) async {
    try {
      // التحقق من إذن الوصول للموقع
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        emit(state.copyWith(
          status: WorkerStateStatus.locationError,
          errorMessage: 'تم رفض الوصول للموقع بشكل دائم',
        ));
        return;
      }

      emit(state.copyWith(
        status: WorkerStateStatus.locationLoading,
      ));

      // الحصول على الموقع الحالي
      final position = await Geolocator.getCurrentPosition();

      // إنشاء نموذج الموقع
      final location = WorkerLocationModel(
        latitude: position.latitude,
        longitude: position.longitude,
        timestamp: DateTime.now(),
        accuracy: position.accuracy,
        heading: position.heading,
        speed: position.speed,
      );

      // تحديث الموقع في الخادم
      final updatedLocation =
          await _workerRepository.updateWorkerLocation(workerId, location);

      emit(state.copyWith(
        status: WorkerStateStatus.locationSuccess,
        currentLocation: updatedLocation,
        errorMessage: null,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: WorkerStateStatus.locationError,
        errorMessage: 'فشل في تحديث الموقع: ${e.toString()}',
      ));
    }
  }

  /// بدء تتبع الموقع المستمر
  Future<void> startLocationTracking(String workerId) async {
    // إيقاف أي تتبع سابق
    await stopLocationTracking();

    try {
      // التحقق من إذن الوصول للموقع
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        emit(state.copyWith(
          status: WorkerStateStatus.locationError,
          errorMessage: 'تم رفض الوصول للموقع بشكل دائم',
        ));
        return;
      }

      // الإعلام بالسيرفر عن بدء التتبع
      final success = await _workerRepository.startLocationTracking(workerId);

      if (success) {
        // تحديث الحالة
        emit(state.copyWith(
          isTrackingLocation: true,
        ));

        // تحديث الموقع فوراً
        await updateWorkerLocation(workerId);

        // جدولة تحديثات دورية للموقع
        _locationUpdateTimer = Timer.periodic(
          const Duration(minutes: 2), // تحديث كل دقيقتين
          (_) => updateWorkerLocation(workerId),
        );

        // متابعة تغييرات الموقع بشكل مستمر (اختياري)
        _positionStream = Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 50, // تحديث عند تحرك 50 متر على الأقل
          ),
        ).listen((position) async {
          // إنشاء نموذج الموقع من الموقع الجديد
          final location = WorkerLocationModel(
            latitude: position.latitude,
            longitude: position.longitude,
            timestamp: DateTime.now(),
            accuracy: position.accuracy,
            heading: position.heading,
            speed: position.speed,
          );

          // تحديث الموقع في الخادم
          final updatedLocation =
              await _workerRepository.updateWorkerLocation(workerId, location);

          // تحديث الحالة فقط إذا كانت حالة التتبع لا تزال نشطة
          if (state.isTrackingLocation) {
            emit(state.copyWith(
              currentLocation: updatedLocation,
            ));
          }
        });
      } else {
        emit(state.copyWith(
          status: WorkerStateStatus.locationError,
          errorMessage: 'فشل في بدء تتبع الموقع',
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        status: WorkerStateStatus.locationError,
        errorMessage: 'فشل في بدء تتبع الموقع: ${e.toString()}',
      ));
    }
  }

  /// إيقاف تتبع الموقع
  Future<void> stopLocationTracking() async {
    // إلغاء المؤقت والاشتراك في تدفق الموقع إذا كانا موجودين
    _locationUpdateTimer?.cancel();
    _locationUpdateTimer = null;

    await _positionStream?.cancel();
    _positionStream = null;

    try {
      // إذا كنا بالفعل نتتبع الموقع، نخبر الخادم بالإيقاف
      if (state.isTrackingLocation) {
        // افتراض أن معرف الصنايعي متاح من حالة أخرى في التطبيق
        // نحتاج لاستخراجه من مكان آخر في الحالة الحقيقية
        final String workerId = await _getCurrentWorkerId();
        await _workerRepository.stopLocationTracking(workerId);
      }

      // تحديث الحالة
      emit(state.copyWith(
        isTrackingLocation: false,
      ));
    } catch (e) {
      // حتى في حالة الخطأ، نتوقف عن التتبع محلياً
      emit(state.copyWith(
        isTrackingLocation: false,
        status: WorkerStateStatus.locationError,
        errorMessage: 'حدث خطأ أثناء إيقاف تتبع الموقع: ${e.toString()}',
      ));
    }
  }

  // استخراج معرف الصنايعي الحالي (يمكن تعديله حسب هيكل تطبيقك)
  Future<String> _getCurrentWorkerId() async {
    // في تطبيق حقيقي، هذه القيمة يجب أن تأتي من حالة المستخدم
    // أو من مخزن محلي مثل SharedPreferences
    return 'current-worker-id';
  }

  @override
  Future<void> close() async {
    // التأكد من إيقاف جميع الموارد عند إغلاق الكيوبت
    await stopLocationTracking();
    await stopOrdersRealtimeForWorker();
    return super.close();
  }
}
