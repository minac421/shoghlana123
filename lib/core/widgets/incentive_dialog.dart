import 'package:flutter/material.dart';
import '../services/smart_ad_service.dart';

/// حوار عرض الحوافز قبل مشاهدة الإعلان
class IncentiveDialog extends StatelessWidget {
  final AdIncentive incentive;
  final VoidCallback onWatchAd;
  final VoidCallback onSkip;

  const IncentiveDialog({
    Key? key,
    required this.incentive,
    required this.onWatchAd,
    required this.onSkip,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              incentive.color.withOpacity(0.1),
              Colors.white,
            ],
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // أيقونة الحافز
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: incentive.color.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                incentive.icon,
                size: 48,
                color: incentive.color,
              ),
            ),
            
            const SizedBox(height: 16),
            
            // عنوان الحافز
            Text(
              incentive.title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 8),
            
            // وصف الحافز
            Text(
              incentive.description,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 20),
            
            // أزرار العمل
            Row(
              children: [
                // زر التخطي
                Expanded(
                  child: TextButton(
                    onPressed: onSkip,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: Colors.grey.shade300),
                      ),
                    ),
                    child: Text(
                      'تخطي',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(width: 12),
                
                // زر مشاهدة الإعلان
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: onWatchAd,
                    icon: Icon(
                      Icons.play_arrow,
                      color: Colors.white,
                      size: 20,
                    ),
                    label: const Text(
                      'شاهد الإعلان',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: incentive.color,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// عرض الحوار
  static Future<bool?> show(
    BuildContext context, {
    required AdIncentive incentive,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false, // منع الإغلاق بالنقر خارج الحوار
      builder: (context) => IncentiveDialog(
        incentive: incentive,
        onWatchAd: () => Navigator.of(context).pop(true),
        onSkip: () => Navigator.of(context).pop(false),
      ),
    );
  }
}
