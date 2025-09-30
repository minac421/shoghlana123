import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/models/order_model.dart';
import '../cubit/order_cubit.dart';
import '../cubit/order_state.dart';
import '../widgets/order_status_badge.dart';
import '../widgets/section_title.dart';
import '../../../reviews/presentation/pages/add_review_page.dart';
import '../../../reviews/presentation/cubit/review_cubit.dart';
import '../../../../injection_container.dart' as di;
import '../widgets/order_map_widget.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../widgets/order_timeline.dart';

class OrderDetailsPage extends StatefulWidget {
  final String orderId;

  const OrderDetailsPage({
    Key? key,
    required this.orderId,
  }) : super(key: key);

  @override
  State<OrderDetailsPage> createState() => _OrderDetailsPageState();
}

class _OrderDetailsPageState extends State<OrderDetailsPage> {
  final _reasonController = TextEditingController();
  final _ratingController = TextEditingController();
  final _commentController = TextEditingController();
  // double _rating = 0; // unused

  @override
  void initState() {
    super.initState();
    _loadOrderDetails();
  }



  @override
  void dispose() {
    _reasonController.dispose();
    _ratingController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  void _loadOrderDetails() {
    context.read<OrderCubit>().getOrderById(widget.orderId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          "تفاصيل الطلب",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppTheme.textDark,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppTheme.textMedium),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      backgroundColor: AppTheme.backgroundColor,
      body: BlocBuilder<OrderCubit, OrderState>(
        buildWhen: (previous, current) =>
            previous.status != current.status ||
            previous.selectedOrder != current.selectedOrder,
        builder: (context, state) {
          if (state.status == OrderStateStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == OrderStateStatus.error) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 60,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    state.errorMessage ?? 'حدث خطأ أثناء تحميل الطلب',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _loadOrderDetails,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                    child: const Text('إعادة المحاولة'),
                  ),
                ],
              ),
            );
          }

          if (state.selectedOrder == null) {
            return const Center(
              child: Text('لم يتم العثور على الطلب'),
            );
          }

          final order = state.selectedOrder!;
          return _buildOrderDetails(context, order);
        },
      ),
    );
  }

  Widget _buildOrderDetails(BuildContext context, OrderModel order) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // بطاقة معلومات الطلب الرئيسية
          _buildMainInfoCard(order),
          const SizedBox(height: 16),

          // مخطط التايملاين لرحلة الطلب
          SectionTitle(title: 'خط الزمن للطلب'),
          OrderTimeline(order: order),
          const SizedBox(height: 16),

          // تفاصيل الخدمة
          SectionTitle(title: 'تفاصيل الخدمة'),
          _buildServiceDetailsCard(order),
          const SizedBox(height: 16),

          // معلومات العميل أو مقدم الخدمة (حسب نوع المستخدم)
          if (order.clientName != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionTitle(title: 'معلومات العميل'),
                _buildClientInfoCard(order),
                const SizedBox(height: 16),
              ],
            ),

          if (order.workerName != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionTitle(title: 'معلومات مقدم الخدمة'),
                _buildWorkerInfoCard(order),
                const SizedBox(height: 16),
              ],
            ),

          // معلومات الموقع
          SectionTitle(title: 'الموقع'),
          _buildLocationCard(order),
          const SizedBox(height: 16),

          // الصور المرفقة
          if (order.images != null && order.images!.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionTitle(title: 'الصور المرفقة'),
                _buildImagesGallery(order),
                const SizedBox(height: 16),
              ],
            ),

          // التقييم (إذا كان الطلب مكتملاً)
          if (order.isCompleted)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionTitle(title: 'التقييم'),
                _buildRatingCard(order),
                const SizedBox(height: 16),
              ],
            ),

          // أزرار الإجراءات
          _buildActionButtons(order),
        ],
      ),
    );
  }

  Widget _buildMainInfoCard(OrderModel order) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppTheme.dividerColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  order.serviceName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                OrderStatusBadge(status: order.status),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  'تاريخ الطلب: ${DateFormat('yyyy/MM/dd - HH:mm').format(order.date)}',
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.attach_money, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  'السعر: ${order.price.toStringAsFixed(2)} ريال',
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
            if (order.estimatedDuration != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.timer, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    'المدة المقدرة: ${order.estimatedDuration} دقيقة',
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ],
            if (order.completionDate != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.check_circle, size: 16, color: Colors.green),
                  const SizedBox(width: 4),
                  Text(
                    'تاريخ الإكمال: ${DateFormat('yyyy/MM/dd - HH:mm').format(order.completionDate!)}',
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ],
            if (order.rejectionReason != null) ...[
              const SizedBox(height: 12),
              const Text(
                'سبب الرفض:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                order.rejectionReason!,
                style: const TextStyle(color: Colors.red),
              ),
            ],
            if (order.cancellationReason != null) ...[
              const SizedBox(height: 12),
              const Text(
                'سبب الإلغاء:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.orange,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                order.cancellationReason!,
                style: const TextStyle(color: Colors.orange),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildServiceDetailsCard(OrderModel order) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppTheme.dividerColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'وصف الخدمة:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              order.description,
              style: const TextStyle(fontSize: 14),
            ),
            if (order.itemsCount > 0) ...[
              const SizedBox(height: 12),
              Text(
                'عدد العناصر: ${order.itemsCount}',
                style: const TextStyle(fontSize: 14),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildClientInfoCard(OrderModel order) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppTheme.dividerColor),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
          child: const Icon(Icons.person, color: AppTheme.primaryColor),
        ),
        title: Text(
          order.clientName ?? 'غير معروف',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Text('معرف العميل: ${order.clientId}'),
        trailing: IconButton(
          icon: const Icon(Icons.phone, color: AppTheme.primaryColor),
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('ميزة الاتصال بالعميل غير متاحة حالياً'),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildWorkerInfoCard(OrderModel order) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppTheme.dividerColor),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
          child: const Icon(Icons.engineering, color: AppTheme.primaryColor),
        ),
        title: Text(
          order.workerName ?? 'غير معروف',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Text('معرف العامل: ${order.workerId}'),
        trailing: IconButton(
          icon: const Icon(Icons.phone, color: AppTheme.primaryColor),
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('ميزة الاتصال بالصنايعي غير متاحة حالياً'),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLocationCard(OrderModel order) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppTheme.dividerColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.location_on, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    order.location,
                    style: const TextStyle(
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
            // إضافة خريطة OpenStreetMap لعرض الموقع
            if (order.latitude != null && order.longitude != null) ...[
              const SizedBox(height: 16),
              OrderMapWidget(
                order: order,
                height: 150,
                enableNavigation: true,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildImagesGallery(OrderModel order) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppTheme.dividerColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: order.images!.length,
            itemBuilder: (context, index) {
              return Container(
                width: 120,
                margin: const EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  image: DecorationImage(
                    image: NetworkImage(order.images![index]),
                    fit: BoxFit.cover,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildRatingCard(OrderModel order) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppTheme.dividerColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (order.rating != null) ...[
              Row(
                children: [
                  const Text(
                    'التقييم:',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ...List.generate(
                    5,
                    (index) => Icon(
                      index < order.rating!.floor()
                          ? Icons.star
                          : index < order.rating!
                              ? Icons.star_half
                              : Icons.star_border,
                      color: Colors.amber,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '(${order.rating!.toStringAsFixed(1)})',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ] else ...[
              const Text(
                'لم يتم التقييم بعد',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.normal,
                  color: Colors.grey,
                ),
              ),
            ],
            if (order.comment != null && order.comment!.isNotEmpty) ...[
              const SizedBox(height: 8),
              const Text(
                'التعليق:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                order.comment!,
                style: const TextStyle(fontSize: 14),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(OrderModel order) {
    // الحصول على حالة المصادقة ونوع المستخدم
    final authState = context.read<AuthCubit>().state;

    if (!authState.isAuthenticated || authState.user == null) {
      return const SizedBox.shrink();
    }

    final currentUser = authState.user!;
    final bool isWorker = currentUser.type == 'worker';
    final bool isClient = currentUser.type == 'client';
    final bool isCurrentUserOrder = order.clientId == currentUser.id;
    final bool isAssignedWorker = order.workerId == currentUser.id;

    return Column(
      children: [
        // أزرار للعامل
        if (isWorker) ...[
          // العامل يمكنه قبول/رفض/تفاوض على الطلبات المعلقة التي لم يتم تخصيصها بعد
          if (order.isPending && order.workerId == null) ...[
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _showAcceptOrderDialog(order),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.successColor,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('قبول الطلب'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _showNegotiateDialog(order),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('تفاوض'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _showRejectOrderDialog(order),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.errorColor,
                      side: const BorderSide(color: AppTheme.errorColor),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('رفض'),
                  ),
                ),
              ],
            ),
          ],
          // العامل المخصص يمكنه بدء العمل عند الاتفاق على السعر
          if (order.isPriceAgreed && isAssignedWorker) ...[
            ElevatedButton(
              onPressed: () => _showStartWorkDialog(order),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.successColor,
                padding: const EdgeInsets.symmetric(vertical: 12),
                minimumSize: const Size(double.infinity, 0),
              ),
              child: const Text('بدء العمل'),
            ),
          ],
          // العامل المخصص يمكنه إكمال الطلب عندما يكون نشطاً
          if (order.isActive && isAssignedWorker) ...[
            ElevatedButton(
              onPressed: () => _showCompleteOrderDialog(order),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.successColor,
                padding: const EdgeInsets.symmetric(vertical: 12),
                minimumSize: const Size(double.infinity, 0),
              ),
              child: const Text('إكمال الطلب'),
            ),
          ],
        ],

        // أزرار للعميل (صاحب الطلب فقط)
        if (isClient && isCurrentUserOrder) ...[
          // العميل يمكنه قبول أو رفض السعر المفاوض عليه
          if (order.isNegotiating) ...[
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _showAcceptNegotiatedPriceDialog(order),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.successColor,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('قبول السعر'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _showRejectNegotiatedPriceDialog(order),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.errorColor,
                      side: const BorderSide(color: AppTheme.errorColor),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('رفض السعر'),
                  ),
                ),
              ],
            ),
          ],
          // العميل يمكنه إلغاء طلبه إذا كان معلقاً أو نشطاً
          if (order.isPending || order.isActive) ...[
            ElevatedButton(
              onPressed: () => _showCancelOrderDialog(order),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.errorColor,
                padding: const EdgeInsets.symmetric(vertical: 12),
                minimumSize: const Size(double.infinity, 0),
              ),
              child: const Text('إلغاء الطلب'),
            ),
          ],
          // العميل يمكنه تقييم الخدمة بعد اكتمال الطلب
          if (order.isCompleted && (order.rating == null)) ...[
            ElevatedButton(
              onPressed: () => _showRateOrderDialog(order),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                padding: const EdgeInsets.symmetric(vertical: 12),
                minimumSize: const Size(double.infinity, 0),
              ),
              child: const Text('تقييم الخدمة'),
            ),
          ],
        ],
      ],
    );
  }

  // حوارات التفاعل مع الطلب

  void _showAcceptOrderDialog(OrderModel order) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد قبول الطلب'),
        content: const Text('هل أنت متأكد من رغبتك في قبول هذا الطلب؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              final authState = context.read<AuthCubit>().state;
              if (authState.isAuthenticated && authState.user != null) {
                context.read<OrderCubit>().acceptOrder(
                      order.id,
                      authState.user!.id,
                      authState.user!.name,
                    );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('يجب تسجيل الدخول أولاً')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.successColor,
            ),
            child: const Text('قبول'),
          ),
        ],
      ),
    );
  }

  void _showRejectOrderDialog(OrderModel order) {
    _reasonController.clear();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('رفض الطلب'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('يرجى ذكر سبب رفض الطلب:'),
            const SizedBox(height: 16),
            TextField(
              controller: _reasonController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'اكتب السبب هنا...',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              if (_reasonController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('يرجى ذكر سبب الرفض')),
                );
                return;
              }
              Navigator.pop(context);
              context
                  .read<OrderCubit>()
                  .rejectOrder(order.id, _reasonController.text.trim());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
            child: const Text('رفض'),
          ),
        ],
      ),
    );
  }

  void _showCancelOrderDialog(OrderModel order) {
    _reasonController.clear();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إلغاء الطلب'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('يرجى ذكر سبب إلغاء الطلب:'),
            const SizedBox(height: 16),
            TextField(
              controller: _reasonController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'اكتب السبب هنا...',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('عودة'),
          ),
          ElevatedButton(
            onPressed: () {
              if (_reasonController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('يرجى ذكر سبب الإلغاء')),
                );
                return;
              }
              Navigator.pop(context);
              context
                  .read<OrderCubit>()
                  .cancelOrder(order.id, _reasonController.text.trim());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
            child: const Text('إلغاء الطلب'),
          ),
        ],
      ),
    );
  }

  void _showCompleteOrderDialog(OrderModel order) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد إكمال الطلب'),
        content: const Text('هل أنت متأكد من اكتمال الخدمة؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('عودة'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<OrderCubit>().completeOrder(order.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.successColor,
            ),
            child: const Text('تأكيد الإكمال'),
          ),
        ],
      ),
    );
  }

  void _showRateOrderDialog(OrderModel order) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BlocProvider.value(
          value: context.read<OrderCubit>(),
          child: BlocProvider.value(
            value: di.sl<ReviewCubit>(),
            child: AddReviewPage(
              orderId: order.id,
              workerId: order.workerId ?? '',
              workerName: order.workerName ?? 'الصنايعي',
              serviceType: order.serviceName,
            ),
          ),
        ),
      ),
    ).then((success) {
      if (success == true) {
        // إعادة تحميل الطلب بعد إضافة التقييم
        context.read<OrderCubit>().getOrderById(order.id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم إرسال التقييم بنجاح')),
        );
      }
    });
  }

  void _showNegotiateDialog(OrderModel order) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تفاوض على السعر'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('السعر المطلوب: ${order.price.toStringAsFixed(2)} ريال'),
            const SizedBox(height: 16),
            TextField(
              controller: _ratingController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'السعر المقترح',
                hintText: 'أدخل السعر المقترح',
                border: OutlineInputBorder(),
                suffixText: 'ريال',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _commentController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'ملاحظات (اختياري)',
                hintText: 'أضف أي ملاحظات حول العرض',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              if (_ratingController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('يرجى إدخال السعر المقترح')),
                );
                return;
              }
              Navigator.pop(context);
              final proposedPrice =
                  double.tryParse(_ratingController.text.trim());
              if (proposedPrice != null) {
                context.read<OrderCubit>().startNegotiation(
                      order.id,
                      proposedPrice,
                      _commentController.text.trim(),
                    );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
            ),
            child: const Text('إرسال العرض'),
          ),
        ],
      ),
    );
  }

  void _showStartWorkDialog(OrderModel order) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('بدء العمل'),
        content:
            const Text('هل أنت متأكد من رغبتك في بدء العمل على هذا الطلب؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              final authState = context.read<AuthCubit>().state;
              if (authState.isAuthenticated && authState.user != null) {
                context.read<OrderCubit>().startWork(
                      order.id,
                      authState.user!.id,
                      authState.user!.name,
                    );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.successColor,
            ),
            child: const Text('بدء العمل'),
          ),
        ],
      ),
    );
  }

  void _showAcceptNegotiatedPriceDialog(OrderModel order) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('قبول السعر'),
        content: Text('هل تريد قبول السعر المقترح ${order.price} جنيه؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<OrderCubit>().acceptNegotiatedPrice(order.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.successColor,
            ),
            child: const Text('قبول'),
          ),
        ],
      ),
    );
  }

  void _showRejectNegotiatedPriceDialog(OrderModel order) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('رفض السعر'),
        content: const Text('هل أنت متأكد من رفض السعر المقترح؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<OrderCubit>().rejectNegotiatedPrice(order.id, null);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
            child: const Text('رفض'),
          ),
        ],
      ),
    );
  }

  }
