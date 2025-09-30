import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// AppBar موحد لكل صفحات التطبيق
class UnifiedAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final Widget? leading;
  final bool centerTitle;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double elevation;
  final PreferredSizeWidget? bottom;
  final bool implyLeading;

  const UnifiedAppBar({
    Key? key,
    required this.title,
    this.actions,
    this.leading,
    this.centerTitle = true,
    this.backgroundColor,
    this.foregroundColor,
    this.elevation = 0,
    this.bottom,
    this.implyLeading = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(
        title,
        style: TextStyle(
          color: foregroundColor ?? Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      centerTitle: centerTitle,
      backgroundColor: backgroundColor ?? AppTheme.primaryColor,
      foregroundColor: foregroundColor ?? Colors.white,
      elevation: elevation,
      actions: actions,
      leading: leading,
      bottom: bottom,
      automaticallyImplyLeading: implyLeading,
      iconTheme: IconThemeData(
        color: foregroundColor ?? Colors.white,
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(
        kToolbarHeight + (bottom?.preferredSize.height ?? 0),
      );
}

/// AppBar شفاف للصفحات الخاصة
class TransparentAppBar extends UnifiedAppBar {
  const TransparentAppBar({
    Key? key,
    required String title,
    List<Widget>? actions,
    Widget? leading,
    bool centerTitle = true,
    bool implyLeading = true,
  }) : super(
          key: key,
          title: title,
          actions: actions,
          leading: leading,
          centerTitle: centerTitle,
          backgroundColor: Colors.transparent,
          foregroundColor: AppTheme.textDark,
          elevation: 0,
          implyLeading: implyLeading,
        );
}

/// AppBar مع خلفية بيضاء
class WhiteAppBar extends UnifiedAppBar {
  const WhiteAppBar({
    Key? key,
    required String title,
    List<Widget>? actions,
    Widget? leading,
    bool centerTitle = true,
    PreferredSizeWidget? bottom,
    bool implyLeading = true,
  }) : super(
          key: key,
          title: title,
          actions: actions,
          leading: leading,
          centerTitle: centerTitle,
          backgroundColor: Colors.white,
          foregroundColor: AppTheme.textDark,
          elevation: 0.5,
          bottom: bottom,
          implyLeading: implyLeading,
        );
} 