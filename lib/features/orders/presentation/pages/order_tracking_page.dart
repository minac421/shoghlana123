import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/models/order_model.dart';
import '../cubit/order_cubit.dart';
import '../cubit/order_state.dart';
import '../widgets/order_map_widget.dart';
import '../widgets/order_timeline.dart';

class OrderTrackingPage extends StatefulWidget {
  final String orderId;

  const OrderTrackingPage({
    Key? key,
    required this.orderId,
  }) : super(key: key);

  @override
  State<OrderTrackingPage> createState() => _OrderTrackingPageState();
}

class _OrderTrackingPageState extends State<OrderTrackingPage> {
  Timer? _refreshTimer;
  bool _isWorker = false; // سيتم تحديدها بناءً على المستخدم الحالي

  @override
  void initState() {
    super.initState();
    _loadOrderDetails();
    // إعداد مؤقت لتحديث حالة الطلب كل 30 ثانية
    _setupRefreshTimer();
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  void _setupRefreshTimer() {
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (mounted) {
        _loadOrderDetails();
      }
    });
  }

  void _loadOrderDetails() {
    context.read<OrderCubit>().getOrderById(widget.orderId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'تتبع الطلب',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: BlocBuilder<OrderCubit, OrderState>(
        buildWhen: (previous, current) =>
            previous.status != current.status ||
            previous.selectedOrder != current.selectedOrder,
        builder: (context, state) {
          if (state.status == OrderStateStatus.loading && state.selectedOrder == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == OrderStateStatus.error) {
            return _buildErrorView(state.errorMessage ?? 'حدث خطأ أثناء تحميل الطلب');
          }

          if (state.selectedOrder == null) {
            return _buildErrorView('لم يتم العثور على الطلب');
          }

          final order = state.selectedOrder!;
          return _buildTrackingView(order);
        },
      ),
    );
  }

  Widget _buildTrackingView(OrderModel order) {
    return RefreshIndicator(
      onRefresh: () async {
        _loadOrderDetails();
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // شريط حالة الطلب
            _buildStatusHeader(order),
            const SizedBox(height: 24),
            
            // الجدول الزمني للطلب
            const Text(
              'مسار الطلب',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            OrderTimeline(order: order),
            const SizedBox(height: 24),
            
            // خريطة الموقع
            if (order.latitude != null && order.longitude != null) ...[
              const Text(
                'موقع الخدمة',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              OrderMapWidget(
                order: order,
                height: 200,
                enableNavigation: true,
              ),
              const SizedBox(height: 24),
            ],
            
            // معلومات الطلب
            const Text(
              'تفاصيل الطلب',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            _buildOrderDetailsCard(order),
            const SizedBox(height: 16),
            
            // معلومات الاتصال
            const Text(
              'معلومات الاتصال',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            _buildContactCard(order),
            const SizedBox(height: 32),
            
            // زر الدعم الفني
            _buildSupportButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusHeader(OrderModel order) {
    // تحديد اللون ونص الحالة والأيقونة
    Color statusColor;
    String statusText;
    IconData statusIcon;

    switch (order.status) {
      case OrderStatus.pending:
        statusColor = const Color(0xFFFF9800);
        statusText = 'قيد الانتظار';
        statusIcon = Icons.hourglass_empty;
        break;
      case OrderStatus.active:
        statusColor = const Color(0xFF2196F3);
        statusText = 'جاري التنفيذ';
        statusIcon = Icons.engineering;
        break;
      case OrderStatus.completed:
        statusColor = const Color(0xFF4CAF50);
        statusText = 'تم الإكمال';
        statusIcon = Icons.check_circle;
        break;
      case OrderStatus.paid:
        statusColor = const Color(0xFF009688);
        statusText = 'تم الدفع';
        statusIcon = Icons.payments;
        break;
      case OrderStatus.cancelled:
        statusColor = const Color(0xFFF44336);
        statusText = 'ملغي';
        statusIcon = Icons.cancel;
        break;
      case OrderStatus.rejected:
        statusColor = const Color(0xFF9C27B0);
        statusText = 'مرفوض';
        statusIcon = Icons.block;
        break;
      default:
        statusColor = Colors.grey;
        statusText = 'غير معروف';
        statusIcon = Icons.help;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [statusColor.withOpacity(0.7), statusColor.withOpacity(0.3)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                statusIcon,
                color: Colors.white,
                size: 32,
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.serviceName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'حالة الطلب: $statusText',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (order.isActive && order.estimatedDuration != null) ...[
            const Divider(
              color: Colors.white54,
              height: 24,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'الوقت المقدر للإكمال',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${order.estimatedDuration} دقيقة',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'المدة المنقضية',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getElapsedTimeText(order),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOrderDetailsCard(OrderModel order) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildDetailRow('الخدمة:', order.serviceName),
            const Divider(height: 16),
            _buildDetailRow('الوصف:', order.description),
            const Divider(height: 16),
            _buildDetailRow('التاريخ:', DateFormat('yyyy/MM/dd - HH:mm').format(order.date)),
            const Divider(height: 16),
            _buildDetailRow('الموقع:', order.location),
            const Divider(height: 16),
            _buildDetailRow('السعر المقدر:', '${order.price.toStringAsFixed(0)} ج.م'),
            if (order.finalPrice != null) ...[
              const Divider(height: 16),
              _buildDetailRow('السعر النهائي:', '${order.finalPrice!.toStringAsFixed(0)} ج.م'),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildContactCard(OrderModel order) {
    // بناء على نوع المستخدم (عميل أو صنايعي) - سنعرض الطرف الآخر
    final String name = _isWorker ? order.clientName ?? 'العميل' : order.workerName ?? 'الصنايعي';
    final IconData icon = _isWorker ? Icons.person : Icons.engineering;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: AppTheme.primaryColor.withOpacity(0.2),
                  child: Icon(icon, color: AppTheme.primaryColor),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'اضغط على الأزرار أدناه للتواصل',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildContactButton(
                  icon: Icons.phone,
                  label: 'اتصال',
                  color: AppTheme.primaryColor,
                  onTap: () {
                    // هنا سيتم تنفيذ وظيفة الاتصال
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('ميزة الاتصال ستكون متاحة قريباً')),
                    );
                  },
                ),
                _buildContactButton(
                  icon: Icons.message,
                  label: 'رسالة',
                  color: AppTheme.primaryColor,
                  onTap: () {
                    // هنا سيتم الانتقال لمحادثة مع الطرف الآخر
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('سيتم الانتقال إلى المحادثة قريباً')),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppTheme.textMedium,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.textDark,
              ),
              textAlign: TextAlign.start,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSupportButton() {
    return Center(
      child: OutlinedButton.icon(
        onPressed: () {
          // هنا سيتم الانتقال إلى صفحة الدعم الفني
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('سيتم الانتقال لصفحة الدعم الفني قريباً')),
          );
        },
        icon: const Icon(Icons.support_agent),
        label: const Text('تواصل مع الدعم الفني'),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildErrorView(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.red,
          ),
          const SizedBox(height: 16),
          Text(
            message,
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

  String _getElapsedTimeText(OrderModel order) {
    final DateTime startPoint = order.startedDate ?? order.acceptedDate ?? order.date;
    final Duration elapsed = DateTime.now().difference(startPoint);
    
    if (elapsed.inHours > 0) {
      return '${elapsed.inHours} ساعة ${elapsed.inMinutes.remainder(60)} دقيقة';
    } else {
      return '${elapsed.inMinutes} دقيقة';
    }
  }
} 