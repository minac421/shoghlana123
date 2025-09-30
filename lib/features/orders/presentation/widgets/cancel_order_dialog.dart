import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../cubit/order_cubit.dart';
import '../../domain/models/order_model.dart';

class CancelOrderDialog extends StatefulWidget {
  final OrderModel order;

  const CancelOrderDialog({
    Key? key,
    required this.order,
  }) : super(key: key);

  @override
  State<CancelOrderDialog> createState() => _CancelOrderDialogState();
}

class _CancelOrderDialogState extends State<CancelOrderDialog> {
  final _reasonController = TextEditingController();
  bool _isSubmitting = false;
  String? _selectedReason;

  // قائمة بأسباب الإلغاء الشائعة
  final List<String> _commonReasons = [
    'لم أعد بحاجة للخدمة',
    'وجدت خدمة أفضل',
    'تكلفة الخدمة عالية',
    'أريد تغيير موعد الخدمة',
    'أخرى...',
  ];

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: Colors.red, size: 24),
                const SizedBox(width: 8),
                const Text(
                  'تأكيد إلغاء الطلب',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'هل أنت متأكد من رغبتك في إلغاء طلب "${widget.order.serviceName}"؟',
              style: TextStyle(
                fontSize: 16,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'يرجى اختيار سبب الإلغاء:',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            _buildReasonSelection(),
            const SizedBox(height: 16),
            if (_selectedReason == 'أخرى...' || _selectedReason == null) ...[
              TextField(
                controller: _reasonController,
                decoration: InputDecoration(
                  labelText: 'سبب الإلغاء',
                  hintText: 'اكتب سبب الإلغاء هنا...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.all(12),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
            ],
            const Text(
              'ملاحظة: قد يؤثر إلغاء الطلبات بشكل متكرر على سمعة حسابك.',
              style: TextStyle(
                fontSize: 12,
                color: Colors.red,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 16),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildReasonSelection() {
    return Column(
      children: _commonReasons.map((reason) {
        return RadioListTile<String>(
          title: Text(reason),
          value: reason,
          groupValue: _selectedReason,
          onChanged: (value) {
            setState(() {
              _selectedReason = value;
              if (value != 'أخرى...') {
                _reasonController.text = value ?? '';
              } else {
                _reasonController.clear();
              }
            });
          },
          activeColor: AppTheme.primaryColor,
          contentPadding: EdgeInsets.zero,
          dense: true,
        );
      }).toList(),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: TextButton(
            onPressed: _isSubmitting ? null : () => Navigator.pop(context),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            child: const Text('عودة'),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ElevatedButton(
            onPressed: _isSubmitting ? null : _cancelOrder,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            child: _isSubmitting
                ? SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Text('تأكيد الإلغاء'),
          ),
        ),
      ],
    );
  }

  void _cancelOrder() async {
    // التحقق من توفر سبب للإلغاء
    final reason = _reasonController.text.trim().isNotEmpty
        ? _reasonController.text.trim()
        : _selectedReason;
        
    if (reason == null || reason.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الرجاء تحديد سبب الإلغاء'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      // استدعاء Cubit لإلغاء الطلب
      await context.read<OrderCubit>().cancelOrder(widget.order.id, reason);
      
      if (mounted) {
        Navigator.pop(context, true); // إرجاع نجاح الإلغاء
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('حدث خطأ: $e'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }
} 