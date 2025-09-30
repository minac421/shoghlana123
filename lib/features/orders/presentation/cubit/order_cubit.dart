import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/repositories/order_repository.dart';
import '../../domain/models/order_model.dart';
import 'order_state.dart';
import '../../../../core/services/notification_service.dart';

class OrderCubit extends Cubit<OrderState> {
  final OrderRepository _orderRepository;
  final NotificationService? _notificationService;
  RealtimeChannel? _ordersChannel;
  String? _currentClientId;

  OrderCubit({
    required OrderRepository orderRepository,
    NotificationService? notificationService,
  })  : _orderRepository = orderRepository,
        _notificationService = notificationService,
        super(const OrderState());

  // Realtime: subscribe to order changes for a client
  Future<void> startOrdersRealtime(String clientId) async {
    if (_currentClientId == clientId && _ordersChannel != null) return;
    _currentClientId = clientId;
    await stopOrdersRealtime();

    final client = Supabase.instance.client;
    _ordersChannel = client.channel('orders_changes_client_$clientId');
    _ordersChannel!.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'orders',
      filter: PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'client_id',
        value: clientId,
      ),
      callback: (payload) async {
        try {
          await getOrdersByClientId(clientId);
          final selected = state.selectedOrder;
          final changedId =
              (payload.newRecord['id'] ?? payload.oldRecord['id']) as String?;
          if (selected != null && changedId == selected.id) {
            await getOrderById(selected.id);
          }
        } catch (_) {}
      },
    );
    await _ordersChannel!.subscribe();
  }

  Future<void> stopOrdersRealtime() async {
    if (_ordersChannel != null) {
      try {
        await _ordersChannel!.unsubscribe();
      } catch (_) {}
      _ordersChannel = null;
    }
  }

  // الحصول على كل الطلبات مع إمكانية التصفية حسب الحالة
  Future<void> getOrders({String? status}) async {
    emit(state.copyWith(status: OrderStateStatus.loading));
    try {
      final orders = await _orderRepository.getOrders(status: status);
      emit(state.copyWith(
        status: OrderStateStatus.loaded,
        orders: orders,
        errorMessage: null,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: OrderStateStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  // الحصول على طلب محدد عن طريق معرفه
  Future<void> getOrderById(String id) async {
    emit(state.copyWith(status: OrderStateStatus.loading));
    try {
      final order = await _orderRepository.getOrderById(id);
      emit(state.copyWith(
        status: OrderStateStatus.loaded,
        selectedOrder: order,
        errorMessage: null,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: OrderStateStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  // إنشاء طلب جديد
  Future<void> createOrder({
    required String clientId,
    required String clientName,
    required String serviceName,
    required String description,
    required String location,
    required double price,
    String? workerId,
    String? workerName,
    List<String>? images,
    int? estimatedDuration,
    double? latitude,
    double? longitude,
  }) async {
    emit(state.copyWith(status: OrderStateStatus.creating));

    try {
      // إنشاء معرف فريد للطلب
      final orderId = const Uuid().v4();

      // إنشاء كائن الطلب الجديد
      final newOrder = OrderModel(
        id: orderId,
        clientId: clientId,
        clientName: clientName,
        serviceName: serviceName,
        description: description,
        location: location,
        price: price,
        date: DateTime.now(),
        status: OrderStatus.pending,
        workerId: workerId,
        workerName: workerName,
        images: images,
        estimatedDuration: estimatedDuration,
        latitude: latitude,
        longitude: longitude,
      );

      // حفظ الطلب الجديد
      final createdOrder = await _orderRepository.createOrder(newOrder);

      emit(state.copyWith(
        status: OrderStateStatus.created,
        orders: [...state.orders, createdOrder],
        selectedOrder: createdOrder,
        errorMessage: null,
      ));

      // إرسال إشعار إلى الصنايعي (إذا كان محدداً)
      if (_notificationService != null && createdOrder.workerId != null) {
        _notificationService!.sendNotification(
          userId: createdOrder.workerId!,
          title: 'طلب جديد',
          body: 'لديك طلب جديد: ${createdOrder.serviceName}',
          data: {'orderId': createdOrder.id, 'type': 'new_order'},
        );
      }
    } catch (e) {
      emit(state.copyWith(
        status: OrderStateStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  // تحديث طلب موجود
  Future<void> updateOrder(OrderModel order) async {
    emit(state.copyWith(status: OrderStateStatus.updating));
    try {
      final updatedOrder = await _orderRepository.updateOrder(order);
      final updatedOrders = state.orders.map((o) {
        return o.id == updatedOrder.id ? updatedOrder : o;
      }).toList();

      emit(state.copyWith(
        status: OrderStateStatus.updated,
        orders: updatedOrders,
        selectedOrder: updatedOrder,
        errorMessage: null,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: OrderStateStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  // حذف طلب
  Future<void> deleteOrder(String id) async {
    emit(state.copyWith(status: OrderStateStatus.deleting));
    try {
      await _orderRepository.deleteOrder(id);
      final updatedOrders = state.orders.where((o) => o.id != id).toList();

      emit(state.copyWith(
        status: OrderStateStatus.deleted,
        orders: updatedOrders,
        selectedOrder: null,
        errorMessage: null,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: OrderStateStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  // الحصول على طلبات خاصة بصنايعي معين
  Future<void> getOrdersByWorkerId(String workerId, {String? status}) async {
    emit(state.copyWith(status: OrderStateStatus.loading));
    try {
      final orders =
          await _orderRepository.getOrdersByWorkerId(workerId, status: status);
      emit(state.copyWith(
        status: OrderStateStatus.loaded,
        orders: orders,
        errorMessage: null,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: OrderStateStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  // الحصول على طلبات خاصة بعميل معين
  Future<void> getOrdersByClientId(String clientId, {String? status}) async {
    emit(state.copyWith(status: OrderStateStatus.loading));
    try {
      final orders =
          await _orderRepository.getOrdersByClientId(clientId, status: status);
      emit(state.copyWith(
        status: OrderStateStatus.loaded,
        orders: orders,
        errorMessage: null,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: OrderStateStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  // قبول الطلب من قبل الصنايعي
  Future<void> acceptOrder(
      String orderId, String workerId, String workerName) async {
    emit(state.copyWith(status: OrderStateStatus.accepting));

    try {
      // التحقق أولاً من الطلب
      OrderModel order;
      if (state.selectedOrder?.id == orderId) {
        order = state.selectedOrder!;
      } else {
        order = await _orderRepository.getOrderById(orderId);
      }

      // التحقق من أن الطلب في حالة الانتظار
      if (order.status != OrderStatus.pending) {
        throw Exception('لا يمكن قبول هذا الطلب لأنه ليس في حالة الانتظار');
      }

      // تحديث الطلب بمعلومات الصنايعي وتغيير الحالة إلى "تم الاتفاق على السعر"
      // حتى يبدأ العمل لاحقًا عبر startWork → active
      final updatedOrder = order.copyWith(
        status: OrderStatus.priceAgreed,
        workerId: workerId,
        workerName: workerName,
      );

      // حفظ التحديثات
      await _orderRepository.updateOrder(updatedOrder);

      // تحديث قائمة الطلبات في الحالة
      final updatedOrders = state.orders.map((o) {
        return o.id == updatedOrder.id ? updatedOrder : o;
      }).toList();

      emit(state.copyWith(
        status: OrderStateStatus.accepted,
        orders: updatedOrders,
        selectedOrder: updatedOrder,
        errorMessage: null,
      ));

      // إرسال إشعار للعميل
      if (_notificationService != null && updatedOrder.clientId != null) {
        _notificationService!.sendNotification(
          userId: updatedOrder.clientId!,
          title: 'تم قبول طلبك',
          body: 'تم قبول طلبك: ${updatedOrder.serviceName}',
          data: {'orderId': updatedOrder.id, 'type': 'order_accepted'},
        );
      }
    } catch (e) {
      emit(state.copyWith(
        status: OrderStateStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  // رفض الطلب من قبل الصنايعي
  Future<void> rejectOrder(String orderId, String reason) async {
    emit(state.copyWith(status: OrderStateStatus.rejecting));

    try {
      // التحقق أولاً من الطلب
      OrderModel order;
      if (state.selectedOrder?.id == orderId) {
        order = state.selectedOrder!;
      } else {
        order = await _orderRepository.getOrderById(orderId);
      }

      // التأكد من أن الطلب في حالة الانتظار
      if (order.status != OrderStatus.pending) {
        throw Exception('لا يمكن رفض طلب ليس في حالة الانتظار');
      }

      // تحديث حالة الطلب وإضافة سبب الرفض
      final updatedOrder = order.copyWith(
        status: OrderStatus.rejected,
        rejectionReason: reason,
      );

      // حفظ التحديثات
      await _orderRepository.updateOrder(updatedOrder);

      // تحديث القائمة
      final updatedOrders = state.orders.map((o) {
        return o.id == updatedOrder.id ? updatedOrder : o;
      }).toList();

      emit(state.copyWith(
        status: OrderStateStatus.rejected,
        orders: updatedOrders,
        selectedOrder: updatedOrder,
        errorMessage: null,
      ));

      // إرسال إشعار للعميل
      if (_notificationService != null && updatedOrder.clientId != null) {
        _notificationService!.sendNotification(
          userId: updatedOrder.clientId!,
          title: 'تم رفض طلبك',
          body: 'تم رفض طلبك: ${updatedOrder.serviceName}',
          data: {'orderId': updatedOrder.id, 'type': 'order_rejected'},
        );
      }
    } catch (e) {
      emit(state.copyWith(
        status: OrderStateStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  // إلغاء الطلب من قبل العميل
  Future<void> cancelOrder(String orderId, String reason) async {
    emit(state.copyWith(status: OrderStateStatus.cancelling));

    try {
      // التحقق أولاً من الطلب
      OrderModel order;
      if (state.selectedOrder?.id == orderId) {
        order = state.selectedOrder!;
      } else {
        order = await _orderRepository.getOrderById(orderId);
      }

      // التأكد من أن الطلب ليس في حالة مكتملة بالفعل
      if (order.isCompleted) {
        throw Exception('لا يمكن إلغاء طلب مكتمل');
      }

      // تحديث حالة الطلب وإضافة سبب الإلغاء
      final updatedOrder = order.copyWith(
        status: OrderStatus.cancelled,
        cancellationReason: reason,
      );

      // حفظ التحديثات
      await _orderRepository.updateOrder(updatedOrder);

      // تحديث القائمة
      final updatedOrders = state.orders.map((o) {
        return o.id == updatedOrder.id ? updatedOrder : o;
      }).toList();

      emit(state.copyWith(
        status: OrderStateStatus.cancelled,
        orders: updatedOrders,
        selectedOrder: updatedOrder,
        errorMessage: null,
      ));

      // إرسال إشعار للصنايعي إذا كان الطلب محدداً له
      if (_notificationService != null && updatedOrder.workerId != null) {
        _notificationService!.sendNotification(
          userId: updatedOrder.workerId!,
          title: 'تم إلغاء الطلب',
          body: 'تم إلغاء الطلب: ${updatedOrder.serviceName}',
          data: {'orderId': updatedOrder.id, 'type': 'order_cancelled'},
        );
      }
    } catch (e) {
      emit(state.copyWith(
        status: OrderStateStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  // إكمال الطلب من قبل الصنايعي
  Future<void> completeOrder(String orderId) async {
    emit(state.copyWith(status: OrderStateStatus.completing));

    try {
      // التحقق أولاً من الطلب
      OrderModel order;
      if (state.selectedOrder?.id == orderId) {
        order = state.selectedOrder!;
      } else {
        order = await _orderRepository.getOrderById(orderId);
      }

      // التأكد من أن الطلب في حالة نشطة
      if (order.status != OrderStatus.active) {
        throw Exception('لا يمكن إكمال طلب غير نشط');
      }

      // تحديث حالة الطلب وإضافة تاريخ الإكمال
      final updatedOrder = order.copyWith(
        status: OrderStatus.completed,
        completionDate: DateTime.now(),
      );

      // حفظ التحديثات
      await _orderRepository.updateOrder(updatedOrder);

      // تحديث القائمة
      final updatedOrders = state.orders.map((o) {
        return o.id == updatedOrder.id ? updatedOrder : o;
      }).toList();

      emit(state.copyWith(
        status: OrderStateStatus.completed,
        orders: updatedOrders,
        selectedOrder: updatedOrder,
        errorMessage: null,
      ));

      // إرسال إشعار للعميل
      if (_notificationService != null && updatedOrder.clientId != null) {
        _notificationService!.sendNotification(
          userId: updatedOrder.clientId!,
          title: 'تم إكمال طلبك',
          body: 'تم إكمال طلبك: ${updatedOrder.serviceName}',
          data: {'orderId': updatedOrder.id, 'type': 'order_completed'},
        );
      }
    } catch (e) {
      emit(state.copyWith(
        status: OrderStateStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  // تقييم الطلب بعد الإكمال
  Future<void> rateOrder(String orderId, double rating, String? comment) async {
    emit(state.copyWith(status: OrderStateStatus.rating));

    try {
      // التحقق أولاً من الطلب
      OrderModel order;
      if (state.selectedOrder?.id == orderId) {
        order = state.selectedOrder!;
      } else {
        order = await _orderRepository.getOrderById(orderId);
      }

      // التأكد من أن الطلب مكتمل
      if (order.status != OrderStatus.completed) {
        throw Exception('لا يمكن تقييم طلب غير مكتمل');
      }

      // تحديث التقييم والتعليق
      final updatedOrder = order.copyWith(
        rating: rating,
        comment: comment,
      );

      // حفظ التحديثات
      await _orderRepository.updateOrder(updatedOrder);

      // تحديث القائمة
      final updatedOrders = state.orders.map((o) {
        return o.id == updatedOrder.id ? updatedOrder : o;
      }).toList();

      emit(state.copyWith(
        status: OrderStateStatus.rated,
        orders: updatedOrders,
        selectedOrder: updatedOrder,
        errorMessage: null,
      ));

      // إرسال إشعار للصنايعي
      if (_notificationService != null && updatedOrder.workerId != null) {
        _notificationService!.sendNotification(
          userId: updatedOrder.workerId!,
          title: 'تقييم جديد',
          body: 'تم تقييم خدمتك بـ $rating نجوم',
          data: {'orderId': updatedOrder.id, 'type': 'new_rating'},
        );
      }
    } catch (e) {
      emit(state.copyWith(
        status: OrderStateStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  // رفع صور مرتبطة بالطلب
  Future<void> uploadOrderImages(String orderId, List<File> images) async {
    emit(state.copyWith(
        status: OrderStateStatus.uploading, uploadProgress: 0.0));

    try {
      // التحقق أولاً من الطلب
      OrderModel order;
      if (state.selectedOrder?.id == orderId) {
        order = state.selectedOrder!;
      } else {
        order = await _orderRepository.getOrderById(orderId);
      }

      // رفع الصور
      final List<String> imageUrls = [];

      for (int i = 0; i < images.length; i++) {
        final url = await _orderRepository.uploadOrderImage(orderId, images[i]);
        imageUrls.add(url);

        // تحديث نسبة الرفع
        final progress = (i + 1) / images.length;
        emit(state.copyWith(uploadProgress: progress));
      }

      // جمع الصور الجديدة مع القديمة
      final List<String> allImages = [...?order.images, ...imageUrls];

      // تحديث الطلب بالصور الجديدة
      final updatedOrder = order.copyWith(images: allImages);

      // حفظ التحديثات
      await _orderRepository.updateOrder(updatedOrder);

      // تحديث القائمة
      final updatedOrders = state.orders.map((o) {
        return o.id == updatedOrder.id ? updatedOrder : o;
      }).toList();

      emit(state.copyWith(
        status: OrderStateStatus.updated,
        orders: updatedOrders,
        selectedOrder: updatedOrder,
        errorMessage: null,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: OrderStateStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  // بدء التفاوض على السعر من قبل الصنايعي
  Future<void> startNegotiation(
      String orderId, double proposedPrice, String? message) async {
    emit(state.copyWith(status: OrderStateStatus.negotiating));

    try {
      // التحقق أولاً من الطلب
      OrderModel order;
      if (state.selectedOrder?.id == orderId) {
        order = state.selectedOrder!;
      } else {
        order = await _orderRepository.getOrderById(orderId);
      }

      // التحقق من أن الطلب في حالة الانتظار
      if (order.status != OrderStatus.pending) {
        throw Exception('لا يمكن التفاوض على طلب ليس في حالة الانتظار');
      }

      // تحديث الطلب بالسعر المقترح وحالة التفاوض
      final updatedOrder = order.copyWith(
        status: OrderStatus.negotiating,
        finalPrice: proposedPrice,
      );

      // حفظ التحديثات
      await _orderRepository.updateOrder(updatedOrder);

      // تحديث قائمة الطلبات في الحالة
      final updatedOrders = state.orders.map((o) {
        return o.id == updatedOrder.id ? updatedOrder : o;
      }).toList();

      emit(state.copyWith(
        status: OrderStateStatus.negotiated,
        orders: updatedOrders,
        selectedOrder: updatedOrder,
        errorMessage: null,
      ));

      // إرسال إشعار للعميل
      if (_notificationService != null && updatedOrder.clientId != null) {
        _notificationService!.sendNotification(
          userId: updatedOrder.clientId!,
          title: 'عرض سعر جديد',
          body: 'تم اقتراح سعر جديد لطلبك: $proposedPrice جنيه',
          data: {'orderId': updatedOrder.id, 'type': 'price_negotiation'},
        );
      }
    } catch (e) {
      emit(state.copyWith(
        status: OrderStateStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  // قبول السعر المتفاوض عليه من قبل العميل
  Future<void> acceptNegotiatedPrice(String orderId) async {
    emit(state.copyWith(status: OrderStateStatus.accepting));

    try {
      // التحقق أولاً من الطلب
      OrderModel order;
      if (state.selectedOrder?.id == orderId) {
        order = state.selectedOrder!;
      } else {
        order = await _orderRepository.getOrderById(orderId);
      }

      // التحقق من أن الطلب في حالة التفاوض
      if (order.status != OrderStatus.negotiating) {
        throw Exception('لا يمكن قبول سعر لطلب ليس في حالة التفاوض');
      }

      // تحديث الطلب لحالة متفق على السعر
      final updatedOrder = order.copyWith(
        status: OrderStatus.priceAgreed,
      );

      // حفظ التحديثات
      await _orderRepository.updateOrder(updatedOrder);

      // تحديث قائمة الطلبات في الحالة
      final updatedOrders = state.orders.map((o) {
        return o.id == updatedOrder.id ? updatedOrder : o;
      }).toList();

      emit(state.copyWith(
        status: OrderStateStatus.priceAccepted,
        orders: updatedOrders,
        selectedOrder: updatedOrder,
        errorMessage: null,
      ));

      // إرسال إشعار للصنايعي
      if (_notificationService != null && updatedOrder.workerId != null) {
        _notificationService!.sendNotification(
          userId: updatedOrder.workerId!,
          title: 'تم قبول السعر',
          body: 'تم قبول السعر المقترح للطلب: ${updatedOrder.serviceName}',
          data: {'orderId': updatedOrder.id, 'type': 'price_accepted'},
        );
      }
    } catch (e) {
      emit(state.copyWith(
        status: OrderStateStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  // رفض السعر المتفاوض عليه من قبل العميل
  Future<void> rejectNegotiatedPrice(String orderId, String? reason) async {
    emit(state.copyWith(status: OrderStateStatus.rejecting));

    try {
      // التحقق أولاً من الطلب
      OrderModel order;
      if (state.selectedOrder?.id == orderId) {
        order = state.selectedOrder!;
      } else {
        order = await _orderRepository.getOrderById(orderId);
      }

      // التحقق من أن الطلب في حالة التفاوض
      if (order.status != OrderStatus.negotiating) {
        throw Exception('لا يمكن رفض سعر لطلب ليس في حالة التفاوض');
      }

      // إعادة الطلب لحالة الانتظار
      final updatedOrder = order.copyWith(
        status: OrderStatus.pending,
        finalPrice: null,
        rejectionReason: reason,
      );

      // حفظ التحديثات
      await _orderRepository.updateOrder(updatedOrder);

      // تحديث قائمة الطلبات في الحالة
      final updatedOrders = state.orders.map((o) {
        return o.id == updatedOrder.id ? updatedOrder : o;
      }).toList();

      emit(state.copyWith(
        status: OrderStateStatus.priceRejected,
        orders: updatedOrders,
        selectedOrder: updatedOrder,
        errorMessage: null,
      ));

      // إرسال إشعار للصنايعي
      if (_notificationService != null && updatedOrder.workerId != null) {
        _notificationService!.sendNotification(
          userId: updatedOrder.workerId!,
          title: 'تم رفض السعر',
          body: 'تم رفض السعر المقترح للطلب: ${updatedOrder.serviceName}',
          data: {'orderId': updatedOrder.id, 'type': 'price_rejected'},
        );
      }
    } catch (e) {
      emit(state.copyWith(
        status: OrderStateStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  // بدء العمل بعد الاتفاق على السعر
  Future<void> startWork(
      String orderId, String workerId, String workerName) async {
    emit(state.copyWith(status: OrderStateStatus.accepting));

    try {
      // التحقق أولاً من الطلب
      OrderModel order;
      if (state.selectedOrder?.id == orderId) {
        order = state.selectedOrder!;
      } else {
        order = await _orderRepository.getOrderById(orderId);
      }

      // التحقق من أن الطلب في حالة متفق على السعر
      if (order.status != OrderStatus.priceAgreed) {
        throw Exception('لا يمكن بدء العمل قبل الاتفاق على السعر');
      }

      // تحديث الطلب لحالة نشطة
      final updatedOrder = order.copyWith(
        status: OrderStatus.active,
        workerId: workerId,
        workerName: workerName,
        acceptedDate: DateTime.now(),
      );

      // حفظ التحديثات
      await _orderRepository.updateOrder(updatedOrder);

      // تحديث قائمة الطلبات في الحالة
      final updatedOrders = state.orders.map((o) {
        return o.id == updatedOrder.id ? updatedOrder : o;
      }).toList();

      emit(state.copyWith(
        status: OrderStateStatus.accepted,
        orders: updatedOrders,
        selectedOrder: updatedOrder,
        errorMessage: null,
      ));

      // إرسال إشعار للعميل
      if (_notificationService != null && updatedOrder.clientId != null) {
        _notificationService!.sendNotification(
          userId: updatedOrder.clientId!,
          title: 'بدء العمل',
          body: 'بدأ الصنايعي العمل في طلبك: ${updatedOrder.serviceName}',
          data: {'orderId': updatedOrder.id, 'type': 'work_started'},
        );
      }
    } catch (e) {
      emit(state.copyWith(
        status: OrderStateStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  @override
  Future<void> close() async {
    await stopOrdersRealtime();
    return super.close();
  }
}
