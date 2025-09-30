import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/unified_app_bar.dart';
import '../../../../core/widgets/unified_button.dart';
import '../../../../core/widgets/unified_card.dart';
import '../../../../core/constants/strings.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';

class WorkerSettingsPage extends StatefulWidget {
  const WorkerSettingsPage({super.key});

  @override
  State<WorkerSettingsPage> createState() => _WorkerSettingsPageState();
}

class _WorkerSettingsPageState extends State<WorkerSettingsPage> {
  // حالة الإعدادات
  bool _enableNotifications = true;
  bool _enableLocationServices = true;
  bool _enableSound = true;
  bool _darkMode = false;
  String _language = 'العربية';
  double _maxDistance = 10.0; // المسافة القصوى بالكيلومتر
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: const UnifiedAppBar(
        title: 'الإعدادات',
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('إعدادات الحساب'),
            _buildAccountSettings(),
            
            _buildSectionHeader('إعدادات التطبيق'),
            _buildAppSettings(),
            
            _buildSectionHeader('إعدادات الإشعارات'),
            _buildNotificationSettings(),
            
            _buildSectionHeader('إعدادات الخصوصية'),
            _buildPrivacySettings(),
            
            _buildSectionHeader('معلومات التطبيق'),
            _buildAppInfoSettings(),
            
            const SizedBox(height: 24),
            _buildLogoutButton(),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
  
  // عنوان القسم
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: AppTheme.primaryColor,
        ),
      ),
    );
  }
  
  // إعدادات الحساب
  Widget _buildAccountSettings() {
    return UnifiedCard(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          _buildSettingItem(
            'تعديل الملف الشخصي',
            Icons.person,
            onTap: () {
              // الانتقال إلى صفحة تعديل الملف الشخصي
            },
          ),
          _buildDivider(),
          _buildSettingItem(
            'تغيير كلمة المرور',
            Icons.lock,
            onTap: () {
              // الانتقال إلى صفحة تغيير كلمة المرور
            },
          ),
          _buildDivider(),
          _buildSettingItem(
            'إعدادات الدفع',
            Icons.payment,
            onTap: () {
              // الانتقال إلى صفحة إعدادات الدفع
            },
          ),
        ],
      ),
    );
  }
  
  // إعدادات التطبيق
  Widget _buildAppSettings() {
    return UnifiedCard(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          _buildSwitchItem(
            'الوضع الداكن',
            Icons.dark_mode,
            _darkMode,
            onChanged: (value) {
              setState(() {
                _darkMode = value;
              });
            },
          ),
          _buildDivider(),
          _buildSettingItem(
            'اللغة',
            Icons.language,
            subtitle: _language,
            onTap: () {
              _showLanguageDialog();
            },
          ),
          _buildDivider(),
          _buildSliderItem(
            'نطاق البحث عن الطلبات',
            Icons.place,
            _maxDistance,
            min: 1.0,
            max: 50.0,
            divisions: 49,
            label: '${_maxDistance.round()} كم',
            onChanged: (value) {
              setState(() {
                _maxDistance = value;
              });
            },
          ),
        ],
      ),
    );
  }
  
  // إعدادات الإشعارات
  Widget _buildNotificationSettings() {
    return UnifiedCard(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          _buildSwitchItem(
            'الإشعارات',
            Icons.notifications,
            _enableNotifications,
            onChanged: (value) {
              setState(() {
                _enableNotifications = value;
              });
            },
          ),
          _buildDivider(),
          _buildSwitchItem(
            'صوت الإشعارات',
            Icons.volume_up,
            _enableSound,
            onChanged: (value) {
              setState(() {
                _enableSound = value;
              });
            },
          ),
        ],
      ),
    );
  }
  
  // إعدادات الخصوصية
  Widget _buildPrivacySettings() {
    return UnifiedCard(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          _buildSwitchItem(
            'خدمات الموقع',
            Icons.location_on,
            _enableLocationServices,
            onChanged: (value) {
              setState(() {
                _enableLocationServices = value;
              });
            },
          ),
          _buildDivider(),
          _buildSettingItem(
            'سياسة الخصوصية',
            Icons.privacy_tip,
            onTap: () {
              // عرض سياسة الخصوصية
            },
          ),
          _buildDivider(),
          _buildSettingItem(
            'شروط الاستخدام',
            Icons.description,
            onTap: () {
              // عرض شروط الاستخدام
            },
          ),
        ],
      ),
    );
  }
  
  // معلومات التطبيق
  Widget _buildAppInfoSettings() {
    return UnifiedCard(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          _buildSettingItem(
            'عن التطبيق',
            Icons.info,
            onTap: () {
              // عرض معلومات التطبيق
            },
          ),
          _buildDivider(),
          _buildSettingItem(
            'تقييم التطبيق',
            Icons.star,
            onTap: () {
              // الانتقال إلى صفحة تقييم التطبيق
            },
          ),
          _buildDivider(),
          _buildSettingItem(
            'الإصدار',
            Icons.new_releases,
            subtitle: '1.0.0',
            enabled: false,
          ),
        ],
      ),
    );
  }
  
  // زر تسجيل الخروج
  Widget _buildLogoutButton() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      width: double.infinity,
      child: UnifiedButton(
        text: 'تسجيل الخروج',
        icon: Icons.logout,
        onPressed: () {
          _showLogoutDialog();
        },
        type: ButtonType.danger,
        size: ButtonSize.medium,
      ),
    );
  }
  
  // عنصر إعداد مع مفتاح تبديل
  Widget _buildSwitchItem(String title, IconData icon, bool value, {required ValueChanged<bool> onChanged}) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.primaryColor),
      title: Text(
        title,
        style: TextStyle(color: AppTheme.textDark),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: AppTheme.primaryColor,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }
  
  // عنصر إعداد عادي
  Widget _buildSettingItem(String title, IconData icon, {String? subtitle, VoidCallback? onTap, bool enabled = true}) {
    return ListTile(
      leading: Icon(icon, color: enabled ? AppTheme.primaryColor : AppTheme.textMedium),
      title: Text(
        title,
        style: TextStyle(color: enabled ? AppTheme.textDark : AppTheme.textMedium),
      ),
      subtitle: subtitle != null ? Text(
        subtitle,
        style: TextStyle(color: AppTheme.textMedium),
      ) : null,
      trailing: onTap != null && enabled
          ? Icon(Icons.chevron_right, color: AppTheme.textMedium)
          : null,
      onTap: enabled ? onTap : null,
      enabled: enabled,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }
  
  // عنصر إعداد مع شريط التمرير
  Widget _buildSliderItem(
    String title, 
    IconData icon, 
    double value, 
    {required double min, 
     required double max, 
     int? divisions, 
     String? label, 
     required ValueChanged<double> onChanged
    }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          leading: Icon(icon, color: AppTheme.primaryColor),
          title: Text(
            title,
            style: TextStyle(color: AppTheme.textDark),
          ),
          subtitle: Text(
            label ?? value.toString(),
            style: TextStyle(color: AppTheme.textMedium),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            label: label,
            onChanged: onChanged,
            activeColor: AppTheme.primaryColor,
          ),
        ),
      ],
    );
  }
  
  // خط فاصل
  Widget _buildDivider() {
    return Divider(
      height: 1,
      indent: 16,
      endIndent: 16,
      color: AppTheme.dividerColor,
    );
  }
  
  // حوار تغيير اللغة
  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: Text(
            'اختر اللغة',
            style: TextStyle(color: AppTheme.textDark),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(
                  'العربية',
                  style: TextStyle(color: AppTheme.textDark),
                ),
                leading: Radio<String>(
                  value: 'العربية',
                  groupValue: _language,
                  activeColor: AppTheme.primaryColor,
                  onChanged: (value) {
                    setState(() {
                      _language = value!;
                      Navigator.pop(context);
                    });
                  },
                ),
              ),
              ListTile(
                title: Text(
                  'English',
                  style: TextStyle(color: AppTheme.textDark),
                ),
                leading: Radio<String>(
                  value: 'English',
                  groupValue: _language,
                  activeColor: AppTheme.primaryColor,
                  onChanged: (value) {
                    setState(() {
                      _language = value!;
                      Navigator.pop(context);
                    });
                  },
                ),
              ),
            ],
          ),
          actions: [
            UnifiedButton(
              text: 'إلغاء',
              onPressed: () {
                Navigator.pop(context);
              },
              type: ButtonType.text,
              size: ButtonSize.small,
              fullWidth: false,
            ),
          ],
        );
      },
    );
  }
  
  // حوار تسجيل الخروج
  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: Text(
            'تسجيل الخروج',
            style: TextStyle(color: AppTheme.textDark),
          ),
          content: Text(
            'هل أنت متأكد من رغبتك في تسجيل الخروج؟',
            style: TextStyle(color: AppTheme.textMedium),
          ),
          actions: [
            UnifiedButton(
              text: 'إلغاء',
              onPressed: () {
                Navigator.pop(context);
              },
              type: ButtonType.text,
              size: ButtonSize.small,
              fullWidth: false,
            ),
            UnifiedButton(
              text: 'تسجيل الخروج',
              onPressed: () {
                Navigator.pop(context);
                context.read<AuthCubit>().logout();
              },
              type: ButtonType.danger,
              size: ButtonSize.small,
              fullWidth: false,
            ),
          ],
        );
      },
    );
  }
} 