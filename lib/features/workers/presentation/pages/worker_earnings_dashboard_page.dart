import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/text_styles.dart';
import '../../../../core/widgets/optimized_widgets.dart';
import '../cubit/worker_cubit.dart';
import '../cubit/worker_state.dart';
import '../../domain/models/worker_status_model.dart';

/// صفحة لوحة تحكم الأرباح المفصلة للصنايعية
/// محسنة للهواتف الضعيفة مع واجهة مبسطة
class WorkerEarningsDashboardPage extends StatefulWidget {
  final String workerId;

  const WorkerEarningsDashboardPage({
    Key? key,
    required this.workerId,
  }) : super(key: key);

  @override
  State<WorkerEarningsDashboardPage> createState() => _WorkerEarningsDashboardPageState();
}

class _WorkerEarningsDashboardPageState extends State<WorkerEarningsDashboardPage> {
  String _selectedPeriod = 'today'; // today, week, month, year

  @override
  void initState() {
    super.initState();
    // تحديث بيانات الصنايعي عند فتح الصفحة
    context.read<WorkerCubit>().getWorkerStatus(widget.workerId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('لوحة الأرباح'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<WorkerCubit>().getWorkerStatus(widget.workerId);
            },
          ),
        ],
      ),
      body: BlocBuilder<WorkerCubit, WorkerState>(
        builder: (context, state) {
          if (state.status == WorkerStateStatus.loading) {
            return const Center(
              child: OptimizedProgressIndicator(),
            );
          }

          if (state.status == WorkerStateStatus.error) {
            return _buildErrorView(state.errorMessage);
          }

          final workerStatus = state.workerStatus;
          if (workerStatus == null) {
            return _buildNoDataView();
          }

          return RefreshIndicator(
            onRefresh: () async {
              context.read<WorkerCubit>().getWorkerStatus(widget.workerId);
            },
                         child: ListView(
               padding: const EdgeInsets.all(16),
              children: [
                // بطاقة الأرباح الرئيسية
                _buildMainEarningsCard(workerStatus),
                const SizedBox(height: 16),
                
                // مفاتيح الفترة الزمنية
                _buildPeriodSelector(),
                const SizedBox(height: 16),
                
                // إحصائيات تفصيلية
                _buildDetailedStats(workerStatus),
                const SizedBox(height: 16),
                
                // رسم بياني مبسط
                _buildSimpleChart(workerStatus),
                const SizedBox(height: 16),
                
                // نصائح لزيادة الأرباح
                _buildEarningsTips(),
                const SizedBox(height: 16),
                
                // أهداف الأرباح
                _buildEarningsGoals(workerStatus),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildErrorView(String? errorMessage) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: AppTheme.errorColor,
          ),
          const SizedBox(height: 16),
          Text(
            'حدث خطأ في تحميل البيانات',
            style: AppTextStyles.heading3,
          ),
          const SizedBox(height: 8),
          Text(
            errorMessage ?? 'خطأ غير معروف',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppTheme.textMedium,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              context.read<WorkerCubit>().getWorkerStatus(widget.workerId);
            },
            child: const Text('إعادة المحاولة'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: AppTheme.cardColor,
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoDataView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.account_balance_wallet_outlined,
            size: 64,
            color: AppTheme.textMedium,
          ),
          const SizedBox(height: 16),
          Text(
            'لا توجد بيانات أرباح بعد',
            style: AppTextStyles.heading3,
          ),
          const SizedBox(height: 8),
          Text(
            'ابدأ في قبول الطلبات لترى أرباحك هنا',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppTheme.textMedium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainEarningsCard(WorkerStatusModel status) {
    final earnings = _getEarningsForPeriod(status);
    final earningsText = _getPeriodText();
    
    return OptimizedContainer(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.successColor, AppTheme.successColor.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.successColor.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'أرباحك $earningsText',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppTheme.cardColor.withOpacity(0.9),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${earnings.toStringAsFixed(0)} ج.م',
                    style: AppTextStyles.heading1.copyWith(
                      color: AppTheme.cardColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              OptimizedContainer(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.cardColor.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.account_balance_wallet,
                  color: AppTheme.cardColor,
                  size: 32,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildQuickStat(
                'المهام المكتملة',
                '${status.completedOrdersCount}',
                Icons.task_alt,
              ),
              const SizedBox(width: 16),
              _buildQuickStat(
                'متوسط الكسب',
                '${_getAverageEarning(status).toStringAsFixed(0)} ج.م',
                Icons.trending_up,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStat(String label, String value, IconData icon) {
    return Expanded(
      child: OptimizedContainer(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.cardColor.withOpacity(0.15),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.cardColor, size: 16),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppTheme.cardColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    label,
                    style: AppTextStyles.caption.copyWith(
                      color: AppTheme.textMedium,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return OptimizedContainer(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppTheme.dividerColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _buildPeriodButton('اليوم', 'today'),
          _buildPeriodButton('الأسبوع', 'week'),
          _buildPeriodButton('الشهر', 'month'),
          _buildPeriodButton('السنة', 'year'),
        ],
      ),
    );
  }

  Widget _buildPeriodButton(String title, String period) {
    final isSelected = _selectedPeriod == period;
    
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedPeriod = period;
          });
        },
        child: OptimizedContainer(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primaryColor : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium.copyWith(
              color: isSelected ? AppTheme.cardColor : AppTheme.textMedium,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailedStats(WorkerStatusModel status) {
    return OptimizedContainer(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'إحصائيات تفصيلية',
            style: AppTextStyles.heading3,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildStatItem(
                'التقييم',
                '${status.rating.toStringAsFixed(1)}',
                Icons.star,
                Colors.amber,
              ),
              _buildStatItem(
                'الطلبات النشطة',
                '${status.activeOrdersCount}',
                Icons.pending,
                AppTheme.warningColor,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildStatItem(
                'أرباح الشهر',
                '${status.totalEarningsMonth.toStringAsFixed(0)} ج.م',
                Icons.calendar_month,
                AppTheme.primaryColor,
              ),
              _buildStatItem(
                'معدل يومي',
                '${_getDailyAverage(status).toStringAsFixed(0)} ج.م',
                Icons.timeline,
                AppTheme.successColor,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: OptimizedContainer(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(
              value,
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.bold,
                color: AppTheme.cardColor,
              ),
            ),
            Text(
              label,
              style: AppTextStyles.caption.copyWith(
                color: AppTheme.textMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSimpleChart(WorkerStatusModel status) {
    return OptimizedContainer(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'مقارنة الأرباح',
            style: AppTextStyles.heading3,
          ),
          const SizedBox(height: 16),
          // رسم بياني مبسط باستخدام الأشرطة
          _buildSimpleBarChart(status),
        ],
      ),
    );
  }

  Widget _buildSimpleBarChart(WorkerStatusModel status) {
    final todayEarnings = status.totalEarningsToday;
    final monthEarnings = status.totalEarningsMonth;
    final maxEarnings = monthEarnings > 0 ? monthEarnings : 100;
    
    return Column(
      children: [
                 _buildBarChartItem(
           'اليوم',
           todayEarnings.toDouble(),
           maxEarnings.toDouble(),
           AppTheme.successColor,
         ),
         const SizedBox(height: 12),
         _buildBarChartItem(
           'الشهر',
           monthEarnings.toDouble(),
           maxEarnings.toDouble(),
           AppTheme.primaryColor,
         ),
         const SizedBox(height: 12),
         _buildBarChartItem(
           'الهدف',
           2000.0, // هدف افتراضي
           maxEarnings > 2000 ? maxEarnings.toDouble() : 2000.0,
           AppTheme.warningColor,
         ),
      ],
    );
  }

  Widget _buildBarChartItem(String label, double value, double maxValue, Color color) {
    final percentage = maxValue > 0 ? (value / maxValue).clamp(0.0, 1.0) : 0.0;
    
    return Row(
      children: [
        SizedBox(
          width: 60,
          child: Text(
            label,
            style: AppTextStyles.bodySmall,
          ),
        ),
        Expanded(
          child: OptimizedContainer(
            height: 20,
            decoration: BoxDecoration(
              color: AppTheme.dividerColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: percentage,
              child: OptimizedContainer(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 60,
          child: Text(
            '${value.toStringAsFixed(0)} ج.م',
            style: AppTextStyles.bodySmall.copyWith(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }

  Widget _buildEarningsTips() {
    return OptimizedContainer(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primaryColor.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb, color: AppTheme.primaryColor),
              const SizedBox(width: 8),
              Text(
                'نصائح لزيادة أرباحك',
                style: AppTextStyles.heading3.copyWith(
                  color: AppTheme.primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildTipItem('اقبل المزيد من الطلبات في الأوقات المزدحمة'),
          _buildTipItem('حافظ على تقييم عالي لجذب المزيد من العملاء'),
          _buildTipItem('اعمل في المناطق ذات الطلب العالي'),
          _buildTipItem('قدم خدمة ممتازة للحصول على عملاء دائمين'),
        ],
      ),
    );
  }

  Widget _buildTipItem(String tip) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.check_circle,
            size: 16,
            color: AppTheme.successColor,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              tip,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppTheme.primaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEarningsGoals(WorkerStatusModel status) {
    final monthlyGoal = 2000.0; // هدف افتراضي
    final currentEarnings = status.totalEarningsMonth;
    final progress = currentEarnings / monthlyGoal;
    final remaining = monthlyGoal - currentEarnings;
    
    return OptimizedContainer(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'هدف الشهر',
                style: AppTextStyles.heading3,
              ),
              Text(
                '${(progress * 100).toStringAsFixed(0)}%',
                style: AppTextStyles.heading3.copyWith(
                  color: AppTheme.successColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            backgroundColor: AppTheme.dividerColor,
            valueColor: AlwaysStoppedAnimation<Color>(AppTheme.successColor),
            minHeight: 8,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'تحقق: ${currentEarnings.toStringAsFixed(0)} ج.م',
                style: AppTextStyles.bodyMedium,
              ),
              Text(
                'الهدف: ${monthlyGoal.toStringAsFixed(0)} ج.م',
                style: AppTextStyles.bodyMedium,
              ),
            ],
          ),
          if (remaining > 0) ...[
            const SizedBox(height: 8),
            Text(
              'متبقي: ${remaining.toStringAsFixed(0)} ج.م لتحقيق هدفك',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppTheme.textMedium,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // دوال مساعدة
  double _getEarningsForPeriod(WorkerStatusModel status) {
    switch (_selectedPeriod) {
      case 'today':
        return status.totalEarningsToday;
      case 'week':
        return status.totalEarningsToday * 7; // تقدير
      case 'month':
        return status.totalEarningsMonth;
      case 'year':
        return status.totalEarningsMonth * 12; // تقدير
      default:
        return status.totalEarningsToday;
    }
  }

  String _getPeriodText() {
    switch (_selectedPeriod) {
      case 'today':
        return 'اليوم';
      case 'week':
        return 'هذا الأسبوع';
      case 'month':
        return 'هذا الشهر';
      case 'year':
        return 'هذا العام';
      default:
        return 'اليوم';
    }
  }

  double _getAverageEarning(WorkerStatusModel status) {
    if (status.completedOrdersCount == 0) return 0;
    return status.totalEarningsMonth / status.completedOrdersCount;
  }

  double _getDailyAverage(WorkerStatusModel status) {
    final daysInMonth = DateTime.now().day;
    if (daysInMonth == 0) return 0;
    return status.totalEarningsMonth / daysInMonth;
  }
}