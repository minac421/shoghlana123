import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
// import '../../../../core/constants/colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/animations/fade_slide_animation.dart';
import '../../domain/models/order_model.dart';
import 'order_status_badge.dart';

class OrderListItem extends StatefulWidget {
  final OrderModel order;
  final VoidCallback onTap;
  final bool isWorker; // إذا كان المستخدم صنايعي أو عميل
  final int index;

  const OrderListItem({
    Key? key,
    required this.order,
    required this.onTap,
    this.isWorker = false,
    required this.index,
  }) : super(key: key);

  @override
  State<OrderListItem> createState() => _OrderListItemState();
}

class _OrderListItemState extends State<OrderListItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.98).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeSlideAnimation(
      index: widget.index,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => _onHoverChanged(true),
        onExit: (_) => _onHoverChanged(false),
        child: GestureDetector(
          onTapDown: (_) => _onTapDown(),
          onTapUp: (_) => _onTapUp(),
          onTapCancel: () => _onTapCancel(),
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Transform.scale(
                scale: _scaleAnimation.value,
                child: Container(
                  margin:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: _isPressed
                            ? AppTheme.primaryColor.withOpacity(0.1)
                            : Colors.black.withOpacity(0.05),
                        blurRadius: _isPressed ? 5 : 10,
                        offset: _isPressed
                            ? const Offset(0, 2)
                            : const Offset(0, 4),
                        spreadRadius: _isPressed ? 0 : 1,
                      ),
                    ],
                    border: _isPressed
                        ? Border.all(
                            color: AppTheme.primaryColor.withOpacity(0.2),
                            width: 1.5)
                        : null,
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: widget.onTap,
                      borderRadius: BorderRadius.circular(16),
                      splashColor: AppTheme.primaryColor.withOpacity(0.1),
                      highlightColor: AppTheme.primaryColor.withOpacity(0.05),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      _buildServiceIcon(
                                          widget.order.serviceName),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              widget.order.serviceName,
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 4),
                                            Row(
                                              children: [
                                                Icon(
                                                  Icons.calendar_today_outlined,
                                                  size: 12,
                                                  color: AppTheme.textLight,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  DateFormat(
                                                          'yyyy/MM/dd - HH:mm')
                                                      .format(
                                                          widget.order.date),
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: AppTheme.textLight,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                OrderStatusBadge(status: widget.order.status),
                              ],
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Divider(height: 1),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.location_on,
                                        size: 16,
                                        color: AppTheme.textMedium,
                                      ),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          widget.order.location,
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: AppTheme.textDark,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                _buildPricePill(widget.order),
                              ],
                            ),
                            if (widget.order.description.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.description_outlined,
                                    size: 16,
                                    color: AppTheme.textMedium,
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      widget.order.description,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: AppTheme.textMedium,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildPricePill(OrderModel order) {
    final bool isOngoing = order.isOngoing;
    final int color =
        isOngoing ? order.getStatusColor() : AppTheme.primaryColor.value;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Color(color).withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Color(color).withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.attach_money,
            size: 16,
            color: Color(color),
          ),
          const SizedBox(width: 4),
          Text(
            order.price.toStringAsFixed(0),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceIcon(String serviceName) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryColor,
            AppTheme.deepBlue,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Icon(
        _getServiceIcon(serviceName),
        color: Colors.white,
        size: 24,
      ),
    );
  }

  IconData _getServiceIcon(String serviceName) {
    switch (serviceName.toLowerCase()) {
      case 'سباكة':
        return Icons.plumbing;
      case 'كهرباء':
        return Icons.electrical_services;
      case 'نجارة':
        return Icons.handyman;
      case 'دهانات':
        return Icons.format_paint;
      case 'تنظيف':
        return Icons.cleaning_services;
      default:
        return Icons.home_repair_service;
    }
  }

  void _onHoverChanged(bool isHovered) {
    if (isHovered && !_isPressed) {
      _controller.forward();
    } else if (!_isPressed) {
      _controller.reverse();
    }
  }

  void _onTapDown() {
    setState(() {
      _isPressed = true;
    });
    _controller.forward();
  }

  void _onTapUp() {
    setState(() {
      _isPressed = false;
    });
    _controller.reverse();
  }

  void _onTapCancel() {
    setState(() {
      _isPressed = false;
    });
    _controller.reverse();
  }
}
