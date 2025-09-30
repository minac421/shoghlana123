import 'package:equatable/equatable.dart';

enum OrderStatus {
  pending, // قيد الانتظار
  negotiating, // قيد التفاوض
  priceAgreed, // تم الاتفاق على السعر
  active, // جاري
  completed, // مكتمل
  paid, // تم الدفع
  cancelled, // ملغي
  rejected, // مرفوض
}

class OrderModel extends Equatable {
  final String id;
  final String serviceName;
  final String description;
  final String location;
  final double price;
  final DateTime date;
  final OrderStatus status;
  final String? workerId;
  final String? clientId;
  final String? workerName;
  final String? clientName;
  final int itemsCount;
  final List<String>? images;
  final int? estimatedDuration; // المدة المقدرة بالدقائق
  final double? rating; // تقييم الخدمة بعد الإكمال
  final String? comment; // تعليق العميل على الخدمة
  final DateTime? completionDate; // تاريخ اكتمال الطلب
  final String? rejectionReason; // سبب الرفض إذا تم رفض الطلب
  final String? cancellationReason; // سبب الإلغاء إذا تم إلغاء الطلب
  final double? latitude; // إحداثي خط العرض للموقع
  final double? longitude; // إحداثي خط الطول للموقع
  final DateTime? acceptedDate; // تاريخ قبول الطلب
  final DateTime? startedDate; // تاريخ بدء العمل
  final DateTime? paymentDate; // تاريخ الدفع
  final String? paymentMethod; // طريقة الدفع
  final double? finalPrice; // السعر النهائي بعد الإكمال
  final bool isUrgent; // إذا كان الطلب عاجلاً

  const OrderModel({
    required this.id,
    required this.serviceName,
    required this.description,
    required this.location,
    required this.price,
    required this.date,
    required this.status,
    this.workerId,
    this.clientId,
    this.workerName,
    this.clientName,
    this.itemsCount = 0,
    this.images,
    this.estimatedDuration,
    this.rating,
    this.comment,
    this.completionDate,
    this.rejectionReason,
    this.cancellationReason,
    this.latitude,
    this.longitude,
    this.acceptedDate,
    this.startedDate,
    this.paymentDate,
    this.paymentMethod,
    this.finalPrice,
    this.isUrgent = false,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] as String,
      serviceName: json['serviceName'] as String,
      description: json['description'] as String,
      location: json['location'] as String,
      price: (json['price'] as num).toDouble(),
      date: DateTime.parse(json['date'] as String),
      status: OrderStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
        orElse: () => OrderStatus.pending,
      ),
      workerId: json['workerId'] as String?,
      clientId: json['clientId'] as String?,
      workerName: json['workerName'] as String?,
      clientName: json['clientName'] as String?,
      itemsCount: json['itemsCount'] as int? ?? 0,
      images:
          (json['images'] as List<dynamic>?)?.map((e) => e as String).toList(),
      estimatedDuration: json['estimatedDuration'] as int?,
      rating:
          json['rating'] != null ? (json['rating'] as num).toDouble() : null,
      comment: json['comment'] as String?,
      completionDate: json['completionDate'] != null
          ? DateTime.parse(json['completionDate'] as String)
          : null,
      rejectionReason: json['rejectionReason'] as String?,
      cancellationReason: json['cancellationReason'] as String?,
      latitude: json['latitude'] != null
          ? (json['latitude'] as num).toDouble()
          : null,
      longitude: json['longitude'] != null
          ? (json['longitude'] as num).toDouble()
          : null,
      acceptedDate: json['acceptedDate'] != null
          ? DateTime.parse(json['acceptedDate'] as String)
          : null,
      startedDate: json['startedDate'] != null
          ? DateTime.parse(json['startedDate'] as String)
          : null,
      paymentDate: json['paymentDate'] != null
          ? DateTime.parse(json['paymentDate'] as String)
          : null,
      paymentMethod: json['paymentMethod'] as String?,
      finalPrice: json['finalPrice'] != null
          ? (json['finalPrice'] as num).toDouble()
          : null,
      isUrgent: json['isUrgent'] as bool? ?? false,
    );
  }

  // Factory method for Supabase data (snake_case fields)
  factory OrderModel.fromSupabase(Map<String, dynamic> data) {
    final String rawStatus = (data['status'] as String?) ?? 'pending';
    // مواءمة قيم الحالة بين DB و enum داخل التطبيق
    final OrderStatus mappedStatus;
    switch (rawStatus) {
      case 'accepted':
        mappedStatus = OrderStatus.priceAgreed; // تم الاتفاق على السعر
        break;
      case 'in_progress':
        mappedStatus = OrderStatus.active; // جاري التنفيذ
        break;
      case 'completed':
        mappedStatus = OrderStatus.completed;
        break;
      case 'cancelled':
        mappedStatus = OrderStatus.cancelled;
        break;
      default:
        // حالات أخرى مثل 'pending' أو أي قيمة غير معروفة
        mappedStatus = OrderStatus.pending;
        break;
    }
    return OrderModel(
      id: data['id'] as String,
      serviceName: data['service_name'] ?? data['title'] ?? '',
      description: data['description'] as String? ?? '',
      location: data['location'] ?? data['location_address'] ?? '',
      price: data['price'] != null ? (data['price'] as num).toDouble() : 0.0,
      date: DateTime.parse(data['created_at'] as String),
      status: mappedStatus,
      workerId: data['worker_id'] as String?,
      clientId: data['client_id'] as String?,
      workerName: data['worker_name'] as String?,
      clientName: data['client_name'] as String?,
      itemsCount: data['items_count'] as int? ?? 0,
      images:
          (data['images'] as List<dynamic>?)?.map((e) => e as String).toList(),
      estimatedDuration: data['estimated_duration'] as int?,
      rating:
          data['rating'] != null ? (data['rating'] as num).toDouble() : null,
      comment: data['comment'] as String?,
      completionDate: data['completed_at'] != null
          ? DateTime.parse(data['completed_at'] as String)
          : null,
      rejectionReason: data['rejection_reason'] as String?,
      cancellationReason: data['cancellation_reason'] as String?,
      latitude: data['location_lat'] != null
          ? (data['location_lat'] as num).toDouble()
          : null,
      longitude: data['location_lng'] != null
          ? (data['location_lng'] as num).toDouble()
          : null,
      acceptedDate: data['accepted_date'] != null
          ? DateTime.parse(data['accepted_date'] as String)
          : (data['started_at'] != null
              ? DateTime.parse(data['started_at'] as String)
              : null),
      startedDate: data['started_at'] != null
          ? DateTime.parse(data['started_at'] as String)
          : null,
      paymentDate: data['payment_date'] != null
          ? DateTime.parse(data['payment_date'] as String)
          : null,
      paymentMethod: data['payment_method'] as String?,
      finalPrice: data['final_price'] != null
          ? (data['final_price'] as num).toDouble()
          : null,
      isUrgent: data['is_urgent'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'serviceName': serviceName,
      'description': description,
      'location': location,
      'price': price,
      'date': date.toIso8601String(),
      'status': status.toString().split('.').last,
      'workerId': workerId,
      'clientId': clientId,
      'workerName': workerName,
      'clientName': clientName,
      'itemsCount': itemsCount,
      'images': images,
      'estimatedDuration': estimatedDuration,
      'rating': rating,
      'comment': comment,
      'completionDate': completionDate?.toIso8601String(),
      'rejectionReason': rejectionReason,
      'cancellationReason': cancellationReason,
      'latitude': latitude,
      'longitude': longitude,
      'acceptedDate': acceptedDate?.toIso8601String(),
      'startedDate': startedDate?.toIso8601String(),
      'paymentDate': paymentDate?.toIso8601String(),
      'paymentMethod': paymentMethod,
      'finalPrice': finalPrice,
      'isUrgent': isUrgent,
    };
  }

  OrderModel copyWith({
    String? id,
    String? serviceName,
    String? description,
    String? location,
    double? price,
    DateTime? date,
    OrderStatus? status,
    String? workerId,
    String? clientId,
    String? workerName,
    String? clientName,
    int? itemsCount,
    List<String>? images,
    int? estimatedDuration,
    double? rating,
    String? comment,
    DateTime? completionDate,
    String? rejectionReason,
    String? cancellationReason,
    double? latitude,
    double? longitude,
    DateTime? acceptedDate,
    DateTime? startedDate,
    DateTime? paymentDate,
    String? paymentMethod,
    double? finalPrice,
    bool? isUrgent,
  }) {
    return OrderModel(
      id: id ?? this.id,
      serviceName: serviceName ?? this.serviceName,
      description: description ?? this.description,
      location: location ?? this.location,
      price: price ?? this.price,
      date: date ?? this.date,
      status: status ?? this.status,
      workerId: workerId ?? this.workerId,
      clientId: clientId ?? this.clientId,
      workerName: workerName ?? this.workerName,
      clientName: clientName ?? this.clientName,
      itemsCount: itemsCount ?? this.itemsCount,
      images: images ?? this.images,
      estimatedDuration: estimatedDuration ?? this.estimatedDuration,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      completionDate: completionDate ?? this.completionDate,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      acceptedDate: acceptedDate ?? this.acceptedDate,
      startedDate: startedDate ?? this.startedDate,
      paymentDate: paymentDate ?? this.paymentDate,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      finalPrice: finalPrice ?? this.finalPrice,
      isUrgent: isUrgent ?? this.isUrgent,
    );
  }

  @override
  List<Object?> get props => [
        id,
        serviceName,
        description,
        location,
        price,
        date,
        status,
        workerId,
        clientId,
        workerName,
        clientName,
        itemsCount,
        images,
        estimatedDuration,
        rating,
        comment,
        completionDate,
        rejectionReason,
        cancellationReason,
        latitude,
        longitude,
        acceptedDate,
        startedDate,
        paymentDate,
        paymentMethod,
        finalPrice,
        isUrgent,
      ];

  // إضافة بعض الدوال المساعدة

  bool get isPending => status == OrderStatus.pending;
  bool get isNegotiating => status == OrderStatus.negotiating;
  bool get isPriceAgreed => status == OrderStatus.priceAgreed;
  bool get isActive => status == OrderStatus.active;
  bool get isCompleted => status == OrderStatus.completed;
  bool get isPaid => status == OrderStatus.paid;
  bool get isCancelled => status == OrderStatus.cancelled;
  bool get isRejected => status == OrderStatus.rejected;

  // حالات تجميعية
  bool get isOngoing =>
      isActive || isNegotiating || isPriceAgreed; // في طور التنفيذ
  bool get isFinished => isCompleted || isPaid; // مكتمل (بدفع أو بدون)
  bool get isClosed =>
      isFinished || isCancelled || isRejected; // مغلق (مكتمل أو ملغي أو مرفوض)

  // حساب المدة المتبقية للطلب (إذا كان جاري)
  Duration? getRemainingTime() {
    if (!isActive || estimatedDuration == null) return null;

    // حساب الوقت المنقضي منذ بدء العمل أو منذ قبول الطلب إذا لم يكن قد بدأ العمل بعد
    final DateTime startPoint = startedDate ?? acceptedDate ?? date;
    final elapsedMinutes = DateTime.now().difference(startPoint).inMinutes;
    final remainingMinutes = estimatedDuration! - elapsedMinutes;

    return remainingMinutes > 0
        ? Duration(minutes: remainingMinutes)
        : Duration.zero;
  }

  // حساب المدة المستغرقة في العمل
  Duration getWorkDuration() {
    // إذا تم الإكمال، نحسب المدة بين البدء والإكمال
    if (isFinished && startedDate != null && completionDate != null) {
      return completionDate!.difference(startedDate!);
    }

    // إذا تم البدء ولم يتم الإكمال بعد
    if (isActive && startedDate != null) {
      return DateTime.now().difference(startedDate!);
    }

    // إذا لم يبدأ العمل بعد
    return Duration.zero;
  }

  // حساب الدخل للصنايعي من هذا الطلب
  double getIncome() {
    // إذا كان هناك سعر نهائي محدد (بعد الإكمال)
    if (finalPrice != null) {
      return finalPrice!;
    }

    // استخدام السعر الأصلي
    return price;
  }

  // الحصول على نص حالة الطلب بالعربية
  String getStatusText() {
    switch (status) {
      case OrderStatus.pending:
        return 'قيد الانتظار';
      case OrderStatus.negotiating:
        return 'قيد التفاوض';
      case OrderStatus.priceAgreed:
        return 'تم الاتفاق على السعر';
      case OrderStatus.active:
        return 'جاري التنفيذ';
      case OrderStatus.completed:
        return 'مكتمل';
      case OrderStatus.paid:
        return 'تم الدفع';
      case OrderStatus.cancelled:
        return 'ملغي';
      case OrderStatus.rejected:
        return 'مرفوض';
    }
  }

  // الحصول على لون مناسب للحالة
  int getStatusColor() {
    switch (status) {
      case OrderStatus.pending:
        return 0xFFFF9800; // برتقالي
      case OrderStatus.negotiating:
        return 0xFFFF5722; // برتقالي محمر
      case OrderStatus.priceAgreed:
        return 0xFF8BC34A; // أخضر فاتح
      case OrderStatus.active:
        return 0xFF2196F3; // أزرق
      case OrderStatus.completed:
        return 0xFF4CAF50; // أخضر
      case OrderStatus.paid:
        return 0xFF009688; // أخضر فاتح
      case OrderStatus.cancelled:
        return 0xFFF44336; // أحمر
      case OrderStatus.rejected:
        return 0xFF9C27B0; // بنفسجي
    }
  }
}
