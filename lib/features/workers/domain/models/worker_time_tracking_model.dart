import 'package:equatable/equatable.dart';

class WorkerTimeTrackingModel extends Equatable {
  final String id;
  final String orderId;
  final String workerId;
  final DateTime startTime;
  final DateTime? endTime;
  final Duration? pausedDuration;
  final List<TimeBreak> breaks;
  final String? notes;
  final bool isActive;

  const WorkerTimeTrackingModel({
    required this.id,
    required this.orderId,
    required this.workerId,
    required this.startTime,
    this.endTime,
    this.pausedDuration,
    this.breaks = const [],
    this.notes,
    this.isActive = false,
  });

  factory WorkerTimeTrackingModel.fromJson(Map<String, dynamic> json) {
    return WorkerTimeTrackingModel(
      id: json['id'],
      orderId: json['order_id'],
      workerId: json['worker_id'],
      startTime: DateTime.parse(json['start_time']),
      endTime:
          json['end_time'] != null ? DateTime.parse(json['end_time']) : null,
      pausedDuration: json['paused_duration_seconds'] != null
          ? Duration(seconds: json['paused_duration_seconds'])
          : null,
      breaks: json['breaks'] != null
          ? List<TimeBreak>.from(
              json['breaks'].map((x) => TimeBreak.fromJson(x)))
          : [],
      notes: json['notes'],
      isActive: json['is_active'] ?? false,
    );
  }

  // Factory method for Supabase data
  factory WorkerTimeTrackingModel.fromSupabase(Map<String, dynamic> data) {
    return WorkerTimeTrackingModel(
      id: data['id'],
      orderId: data['order_id'],
      workerId: data['worker_id'],
      startTime: DateTime.parse(data['start_time']),
      endTime:
          data['end_time'] != null ? DateTime.parse(data['end_time']) : null,
      pausedDuration: data['paused_duration_seconds'] != null
          ? Duration(seconds: data['paused_duration_seconds'])
          : null,
      breaks: const [], // سيتم جلبها من جدول منفصل
      notes: data['notes'],
      isActive: data['is_active'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_id': orderId,
      'worker_id': workerId,
      'start_time': startTime.toIso8601String(),
      'end_time': endTime?.toIso8601String(),
      'paused_duration_seconds': pausedDuration?.inSeconds,
      'breaks': breaks.map((x) => x.toJson()).toList(),
      'notes': notes,
      'is_active': isActive,
    };
  }

  // نسخة محدثة من النموذج
  WorkerTimeTrackingModel copyWith({
    String? id,
    String? orderId,
    String? workerId,
    DateTime? startTime,
    DateTime? endTime,
    Duration? pausedDuration,
    List<TimeBreak>? breaks,
    String? notes,
    bool? isActive,
  }) {
    return WorkerTimeTrackingModel(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      workerId: workerId ?? this.workerId,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      pausedDuration: pausedDuration ?? this.pausedDuration,
      breaks: breaks ?? this.breaks,
      notes: notes ?? this.notes,
      isActive: isActive ?? this.isActive,
    );
  }

  // إجمالي وقت العمل
  Duration get totalWorkTime {
    if (!isActive && endTime == null) {
      return Duration.zero;
    }

    final end = endTime ?? DateTime.now();
    final totalDuration = end.difference(startTime);

    final breaksDuration = breaks.fold<Duration>(
      Duration.zero,
      (prev, brk) =>
          prev +
          (brk.endTime != null
              ? brk.endTime!.difference(brk.startTime)
              : Duration.zero),
    );

    final actualWorkTime =
        totalDuration - (pausedDuration ?? Duration.zero) - breaksDuration;
    return actualWorkTime.isNegative ? Duration.zero : actualWorkTime;
  }

  // هل المؤقت نشط حالياً؟
  bool get isTimerRunning => isActive && !isOnBreak;

  // هل الصنايعي في استراحة؟
  bool get isOnBreak => breaks.any((brk) => brk.endTime == null);

  // وقت العمل بصيغة سهلة القراءة
  String get formattedTotalTime {
    final Duration duration = totalWorkTime;
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);

    if (hours == 0) {
      return '$minutes دقيقة';
    } else if (hours == 1) {
      return 'ساعة ${minutes > 0 ? 'و $minutes دقيقة' : ''}';
    } else if (hours == 2) {
      return 'ساعتان ${minutes > 0 ? 'و $minutes دقيقة' : ''}';
    } else if (hours >= 3 && hours <= 10) {
      return '$hours ساعات ${minutes > 0 ? 'و $minutes دقيقة' : ''}';
    } else {
      return '$hours ساعة ${minutes > 0 ? 'و $minutes دقيقة' : ''}';
    }
  }

  @override
  List<Object?> get props => [
        id,
        orderId,
        workerId,
        startTime,
        endTime,
        pausedDuration,
        breaks,
        notes,
        isActive,
      ];
}

// فترات الاستراحة
class TimeBreak extends Equatable {
  final DateTime startTime;
  final DateTime? endTime;
  final String? reason;

  const TimeBreak({
    required this.startTime,
    this.endTime,
    this.reason,
  });

  factory TimeBreak.fromJson(Map<String, dynamic> json) {
    return TimeBreak(
      startTime: DateTime.parse(json['start_time']),
      endTime:
          json['end_time'] != null ? DateTime.parse(json['end_time']) : null,
      reason: json['reason'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'start_time': startTime.toIso8601String(),
      'end_time': endTime?.toIso8601String(),
      'reason': reason,
    };
  }

  TimeBreak copyWith({
    DateTime? startTime,
    DateTime? endTime,
    String? reason,
  }) {
    return TimeBreak(
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      reason: reason ?? this.reason,
    );
  }

  @override
  List<Object?> get props => [startTime, endTime, reason];
}
