import 'package:equatable/equatable.dart';
import '../../domain/models/order_model.dart';

enum OrderStateStatus {
  initial,
  loading,
  loaded,
  error,
  // حالات إنشاء الطلب
  creating,
  created,
  // حالات تحديث الطلب
  updating,
  updated,
  // حالات اخرى
  accepting,
  accepted,
  completing,
  completed,
  deleting,
  deleted,
  cancelling,
  cancelled,
  rejecting,
  rejected,
  rating,
  rated,
  // حالات التفاوض
  negotiating,
  negotiated,
  priceAccepted,
  priceRejected,
  // حالة تحميل الصور
  uploading,
}

class OrderState extends Equatable {
  final OrderStateStatus status;
  final List<OrderModel> orders;
  final OrderModel? selectedOrder;
  final String? errorMessage;
  final double? uploadProgress;

  const OrderState({
    this.status = OrderStateStatus.initial,
    this.orders = const [],
    this.selectedOrder,
    this.errorMessage,
    this.uploadProgress,
  });

  OrderState copyWith({
    OrderStateStatus? status,
    List<OrderModel>? orders,
    OrderModel? selectedOrder,
    String? errorMessage,
    double? uploadProgress,
  }) {
    return OrderState(
      status: status ?? this.status,
      orders: orders ?? this.orders,
      selectedOrder: selectedOrder ?? this.selectedOrder,
      errorMessage: errorMessage,
      uploadProgress: uploadProgress ?? this.uploadProgress,
    );
  }

  @override
  List<Object?> get props => [
        status,
        orders,
        selectedOrder,
        errorMessage,
        uploadProgress,
      ];
}
