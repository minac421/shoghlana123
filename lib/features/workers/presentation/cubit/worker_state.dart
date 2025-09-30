import 'package:equatable/equatable.dart';
import '../../domain/models/worker_status_model.dart';
import '../../domain/models/worker_request_model.dart';
import '../../domain/models/worker_active_order_model.dart';
import '../../domain/models/worker_time_tracking_model.dart';
import '../../domain/models/worker_location_model.dart';

enum WorkerStateStatus {
  initial,
  loading,
  loaded,
  error,
  requestLoading,
  requestSuccess,
  requestError,
  orderLoading,
  orderSuccess,
  orderError,
  timeTrackingLoading,
  timeTrackingSuccess,
  timeTrackingError,
  locationLoading,
  locationSuccess,
  locationError,
}

class WorkerState extends Equatable {
  final WorkerStateStatus status;
  final WorkerStatusModel? workerStatus;
  final List<WorkerRequestModel> nearbyRequests;
  final WorkerRequestModel? selectedRequest;
  final List<WorkerActiveOrderModel> activeOrders;
  final WorkerActiveOrderModel? selectedOrder;
  final bool loadingRequests;
  final bool loadingOrders;
  final String? errorMessage;
  
  // متغيرات تتبع الوقت
  final WorkerTimeTrackingModel? activeTimeTracking;
  final WorkerTimeTrackingModel? completedTimeTracking;
  final List<WorkerTimeTrackingModel> orderTimeTrackings;
  final List<WorkerTimeTrackingModel> workerTimeTrackings;
  
  // متغيرات تتبع الموقع
  final WorkerLocationModel? currentLocation;
  final bool isTrackingLocation;

  const WorkerState({
    required this.status,
    this.workerStatus,
    this.nearbyRequests = const [],
    this.selectedRequest,
    this.activeOrders = const [],
    this.selectedOrder,
    this.loadingRequests = false,
    this.loadingOrders = false,
    this.errorMessage,
    this.activeTimeTracking,
    this.completedTimeTracking,
    this.orderTimeTrackings = const [],
    this.workerTimeTrackings = const [],
    this.currentLocation,
    this.isTrackingLocation = false,
  });

  // حالة أولية
  factory WorkerState.initial() => const WorkerState(
        status: WorkerStateStatus.initial,
      );

  // نسخة معدلة
  WorkerState copyWith({
    WorkerStateStatus? status,
    WorkerStatusModel? workerStatus,
    List<WorkerRequestModel>? nearbyRequests,
    WorkerRequestModel? selectedRequest,
    List<WorkerActiveOrderModel>? activeOrders,
    WorkerActiveOrderModel? selectedOrder,
    bool? loadingRequests,
    bool? loadingOrders,
    String? errorMessage,
    WorkerTimeTrackingModel? activeTimeTracking,
    WorkerTimeTrackingModel? completedTimeTracking,
    List<WorkerTimeTrackingModel>? orderTimeTrackings,
    List<WorkerTimeTrackingModel>? workerTimeTrackings,
    WorkerLocationModel? currentLocation,
    bool? isTrackingLocation,
  }) {
    return WorkerState(
      status: status ?? this.status,
      workerStatus: workerStatus ?? this.workerStatus,
      nearbyRequests: nearbyRequests ?? this.nearbyRequests,
      selectedRequest: selectedRequest ?? this.selectedRequest,
      activeOrders: activeOrders ?? this.activeOrders,
      selectedOrder: selectedOrder ?? this.selectedOrder,
      loadingRequests: loadingRequests ?? this.loadingRequests,
      loadingOrders: loadingOrders ?? this.loadingOrders,
      errorMessage: errorMessage,
      activeTimeTracking: activeTimeTracking ?? this.activeTimeTracking,
      completedTimeTracking: completedTimeTracking ?? this.completedTimeTracking,
      orderTimeTrackings: orderTimeTrackings ?? this.orderTimeTrackings,
      workerTimeTrackings: workerTimeTrackings ?? this.workerTimeTrackings,
      currentLocation: currentLocation ?? this.currentLocation,
      isTrackingLocation: isTrackingLocation ?? this.isTrackingLocation,
    );
  }

  @override
  List<Object?> get props => [
        status,
        workerStatus,
        nearbyRequests,
        selectedRequest,
        activeOrders,
        selectedOrder,
        loadingRequests,
        loadingOrders,
        errorMessage,
        activeTimeTracking,
        completedTimeTracking,
        orderTimeTrackings,
        workerTimeTrackings,
        currentLocation,
        isTrackingLocation,
      ];
} 