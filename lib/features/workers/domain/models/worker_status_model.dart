import 'package:equatable/equatable.dart';

class WorkerStatusModel extends Equatable {
  final bool isAvailable;
  final DateTime lastStatusUpdate;
  final int activeOrdersCount;
  final int completedOrdersCount;
  final double totalEarningsToday;
  final double totalEarningsMonth;
  final double rating;

  const WorkerStatusModel({
    required this.isAvailable,
    required this.lastStatusUpdate,
    this.activeOrdersCount = 0,
    this.completedOrdersCount = 0,
    this.totalEarningsToday = 0.0,
    this.totalEarningsMonth = 0.0,
    this.rating = 0.0,
  });

  // Método para crear una copia del modelo con ciertos cambios
  WorkerStatusModel copyWith({
    bool? isAvailable,
    DateTime? lastStatusUpdate,
    int? activeOrdersCount,
    int? completedOrdersCount,
    double? totalEarningsToday,
    double? totalEarningsMonth,
    double? rating,
  }) {
    return WorkerStatusModel(
      isAvailable: isAvailable ?? this.isAvailable,
      lastStatusUpdate: lastStatusUpdate ?? this.lastStatusUpdate,
      activeOrdersCount: activeOrdersCount ?? this.activeOrdersCount,
      completedOrdersCount: completedOrdersCount ?? this.completedOrdersCount,
      totalEarningsToday: totalEarningsToday ?? this.totalEarningsToday,
      totalEarningsMonth: totalEarningsMonth ?? this.totalEarningsMonth,
      rating: rating ?? this.rating,
    );
  }

  // Implementación para equatable
  @override
  List<Object?> get props => [
        isAvailable,
        lastStatusUpdate,
        activeOrdersCount,
        completedOrdersCount,
        totalEarningsToday,
        totalEarningsMonth,
        rating,
      ];
} 