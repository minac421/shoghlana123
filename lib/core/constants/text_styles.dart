import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AppTextStyles {
  // العناوين
  static const TextStyle heading1 = TextStyle(
    fontSize: 32.0,
    fontWeight: FontWeight.bold,
    color: AppTheme.textDark,
  );
  
  static const TextStyle heading2 = TextStyle(
    fontSize: 24.0,
    fontWeight: FontWeight.bold,
    color: AppTheme.textDark,
  );
  
  static const TextStyle heading3 = TextStyle(
    fontSize: 20.0,
    fontWeight: FontWeight.bold,
    color: AppTheme.textDark,
  );
  
  // النصوص العادية
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 18.0,
    fontWeight: FontWeight.normal,
    color: AppTheme.textDark,
  );
  
  static const TextStyle bodyMedium = TextStyle(
    fontSize: 16.0,
    fontWeight: FontWeight.normal,
    color: AppTheme.textDark,
  );
  
  static const TextStyle bodySmall = TextStyle(
    fontSize: 14.0,
    fontWeight: FontWeight.normal,
    color: AppTheme.textDark,
  );
  
  // النصوص الثانوية
  static const TextStyle caption = TextStyle(
    fontSize: 12.0,
    fontWeight: FontWeight.normal,
    color: AppTheme.textMedium,
  );
  
  // الأزرار
  static const TextStyle button = TextStyle(
    fontSize: 16.0,
    fontWeight: FontWeight.bold,
    color: Colors.white,
  );
  
  // الروابط
  static const TextStyle link = TextStyle(
    fontSize: 16.0,
    fontWeight: FontWeight.normal,
    color: AppTheme.primaryColor,
    decoration: TextDecoration.underline,
  );
} 