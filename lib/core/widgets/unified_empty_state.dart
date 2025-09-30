import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'unified_button.dart';

/// Empty state widget موحد
class UnifiedEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? buttonText;
  final VoidCallback? onButtonPressed;
  final Color? iconColor;
  final double iconSize;

  const UnifiedEmptyState({
    Key? key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.buttonText,
    this.onButtonPressed,
    this.iconColor,
    this.iconSize = 80,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: (iconColor ?? AppTheme.primaryColor).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: iconSize,
                color: iconColor ?? AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.textDark,
              ),
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 12),
              Text(
                subtitle!,
                style: TextStyle(
                  fontSize: 16,
                  color: AppTheme.textMedium,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (buttonText != null && onButtonPressed != null) ...[
              const SizedBox(height: 32),
              UnifiedButton(
                text: buttonText!,
                onPressed: onButtonPressed,
                type: ButtonType.primary,
                size: ButtonSize.medium,
                fullWidth: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Empty state للطلبات
class EmptyOrdersState extends StatelessWidget {
  final bool isWorker;
  final VoidCallback? onRefresh;

  const EmptyOrdersState({
    Key? key,
    this.isWorker = false,
    this.onRefresh,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return UnifiedEmptyState(
      icon: Icons.assignment_outlined,
      title: isWorker ? 'لا توجد طلبات جديدة' : 'لا توجد طلبات حالياً',
      subtitle: isWorker
          ? 'ستظهر هنا الطلبات الجديدة في منطقتك'
          : 'اطلب خدمة لتظهر هنا',
      buttonText: onRefresh != null ? 'تحديث' : null,
      onButtonPressed: onRefresh,
    );
  }
}

/// Empty state للمحادثات
class EmptyChatsState extends StatelessWidget {
  const EmptyChatsState({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const UnifiedEmptyState(
      icon: Icons.chat_bubble_outline,
      title: 'لا توجد محادثات',
      subtitle: 'ستظهر محادثاتك مع الصنايعية هنا',
    );
  }
}

/// Empty state للإشعارات
class EmptyNotificationsState extends StatelessWidget {
  const EmptyNotificationsState({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const UnifiedEmptyState(
      icon: Icons.notifications_none,
      title: 'لا توجد إشعارات',
      subtitle: 'ستظهر الإشعارات الجديدة هنا',
    );
  }
}

/// Empty state للبحث
class EmptySearchState extends StatelessWidget {
  final String searchQuery;

  const EmptySearchState({
    Key? key,
    required this.searchQuery,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return UnifiedEmptyState(
      icon: Icons.search_off,
      title: 'لا توجد نتائج',
      subtitle: 'لم نجد نتائج للبحث عن "$searchQuery"',
    );
  }
} 