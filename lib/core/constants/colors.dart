import 'package:flutter/material.dart';

/// ⚠️ تحذير: هذا الملف قديم - يُرجى استخدام AppTheme بدلاً منه
/// 
/// 🚨 DEPRECATED - استخدم: lib/core/theme/app_theme.dart
/// 
/// مثال:
/// ❌ قديم: AppColors.blue600
/// ✅ جديد: AppTheme.primaryColor
/// 
/// ❌ قديم: AppColors.textSecondary
/// ✅ جديد: AppTheme.textMedium
/// 
/// هذا الملف موجود مؤقتاً لضمان عدم كسر الكود الحالي
/// سيتم حذفه بعد تحديث كل الصفحات
@Deprecated('استخدم AppTheme بدلاً من AppColors - سيتم حذف هذا الملف قريباً')
class AppColors {
  // الألوان الرئيسية
  static const Color primary = Color(0xFF5567E5); // اللون الأزرق الرئيسي (شعار وأزرار)
  static const Color secondary = Color(0xFF4CAF50);
  static const Color accent = Color(0xFFFFC107); // أصفر
  static const Color cardGreen = Color(0xFF4CAF50); // اللون الأخضر للبطاقات
  
  // درجات اللون الأزرق
  static const Color blue50 = Color(0xFFEFF6FF);
  static const Color blue100 = Color(0xFFBBDEFB);
  static const Color blue200 = Color(0xFF90CAF9);
  static const Color blue300 = Color(0xFF64B5F6);
  static const Color blue400 = Color(0xFF42A5F5);
  static const Color blue500 = Color(0xFF3B82F6);
  static const Color blue600 = Color(0xFF5567E5); // اللون الأزرق للشعار والأزرار
  static const Color blue700 = Color(0xFF1976D2);
  static const Color blue800 = Color(0xFF1565C0);
  static const Color blue900 = Color(0xFF0D47A1);
  
  // درجات اللون الرمادي
  static const Color gray50 = Color(0xFFFAFAFA);
  static const Color gray100 = Color(0xFFF5F5F5);
  static const Color gray200 = Color(0xFFEEEEEE);
  static const Color gray300 = Color(0xFFE0E0E0);
  static const Color gray400 = Color(0xFFBDBDBD);
  static const Color gray500 = Color(0xFF9E9E9E);
  static const Color gray600 = Color(0xFF757575);
  static const Color gray700 = Color(0xFF616161);
  static const Color gray800 = Color(0xFF424242);
  static const Color gray900 = Color(0xFF212121);
  
  // ألوان النصوص
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textTertiary = Color(0xFF9E9E9E);
  static const Color textLight = Colors.white;
  static const Color textDark = Color(0xFF212121);
  
  // ألوان الخلفية
  static const Color background = Color(0xFFF9F9F9);
  static const Color backgroundGray = Color(0xFFF5F5F5);
  static const Color backgroundDark = Color(0xFF212121);
  
  // ألوان الحالة
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFE53935);
  static const Color warning = Color(0xFFFFC107);
  static const Color info = Color(0xFF2196F3);
  
  // ألوان الحدود
  static const Color borderLight = Color(0xFFE0E0E0);
  static const Color borderDark = Color(0xFFBDBDBD);
  
  // ألوان الظلال
  static const Color shadowColor = Color(0xFF000000);
  
  // ألوان مخصصة
  static const Color primaryLight = Color(0xFFBBDEFB);
  static const Color primaryDark = Color(0xFF1976D2);
} 