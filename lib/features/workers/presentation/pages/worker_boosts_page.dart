import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/models/worker_boost_model.dart';
import '../../../../core/services/worker_boost_service.dart';
import '../../../../core/widgets/worker_boost_card.dart';

/// صفحة تعزيزات الصنايعي
class WorkerBoostsPage extends StatefulWidget {
  final String workerId;

  const WorkerBoostsPage({
    Key? key,
    required this.workerId,
  }) : super(key: key);

  @override
  State<WorkerBoostsPage> createState() => _WorkerBoostsPageState();
}

class _WorkerBoostsPageState extends State<WorkerBoostsPage>
    with TickerProviderStateMixin {
  late TabController _tabController;
  
  List<WorkerBoostModel> _availableBoosts = [];
  List<WorkerBoostModel> _activeBoosts = [];
  List<WorkerBoostModel> _completedBoosts = [];
  
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadBoosts();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadBoosts() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // الحصول على التعزيزات المتاحة
      final availableTemplates = WorkerBoostService.instance.getAvailableBoosts();
      _availableBoosts = availableTemplates.map((template) {
        return WorkerBoostModel(
          id: 'template_${template['type'].toString()}',
          workerId: widget.workerId,
          type: template['type'],
          level: template['level'],
          title: template['title'],
          description: template['description'],
          benefits: template['benefits'],
          requiredAds: template['required_ads'],
          duration: Duration(hours: template['duration_hours']),
        );
      }).toList();

      // الحصول على التعزيزات النشطة
      _activeBoosts = await WorkerBoostService.instance.getActiveBoosts(widget.workerId);
      
      // الحصول على التعزيزات المكتملة
      final allBoosts = await WorkerBoostService.instance.getWorkerBoosts(widget.workerId);
      _completedBoosts = allBoosts.where((boost) => !boost.isActive).toList();
      
      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطأ في تحميل البيانات: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('تعزيزات الحساب'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: AppTheme.cardColor,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.cardColor,
          labelColor: AppTheme.cardColor,
          unselectedLabelColor: AppTheme.cardColor.withOpacity(0.7),
          tabs: const [
            Tab(
              icon: Icon(Icons.rocket_launch),
              text: 'متاحة',
            ),
            Tab(
              icon: Icon(Icons.flash_on),
              text: 'نشطة',
            ),
            Tab(
              icon: Icon(Icons.history),
              text: 'السجل',
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // إحصائيات سريعة
                _buildQuickStats(),
                
                // محتوى التبويبات
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildAvailableBoostsTab(),
                      _buildActiveBoostsTab(),
                      _buildCompletedBoostsTab(),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  /// إحصائيات سريعة
  Widget _buildQuickStats() {
    return Container(
      margin: const EdgeInsets.all(16),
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
      child: Row(
        children: [
          _buildStatItem(
            icon: Icons.flash_on,
            title: 'نشط',
            value: '${_activeBoosts.length}',
            color: Colors.green,
          ),
          _buildStatItem(
            icon: Icons.history,
            title: 'مكتمل',
            value: '${_completedBoosts.length}',
            color: Colors.blue,
          ),
          _buildStatItem(
            icon: Icons.trending_up,
            title: 'متاح',
            value: '${_availableBoosts.length}',
            color: Colors.orange,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.textMedium,
            ),
          ),
        ],
      ),
    );
  }

  /// تبويب التعزيزات المتاحة
  Widget _buildAvailableBoostsTab() {
    if (_availableBoosts.isEmpty) {
      return _buildEmptyState(
        icon: Icons.rocket_launch,
        title: 'لا توجد تعزيزات متاحة',
        description: 'تحقق لاحقاً للحصول على تعزيزات جديدة',
      );
    }

    return RefreshIndicator(
      onRefresh: _loadBoosts,
      child: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: _availableBoosts.length,
        itemBuilder: (context, index) {
          final boost = _availableBoosts[index];
          return WorkerBoostCard(
            boost: boost,
            workerId: widget.workerId,
            onBoostActivated: _loadBoosts,
          );
        },
      ),
    );
  }

  /// تبويب التعزيزات النشطة
  Widget _buildActiveBoostsTab() {
    if (_activeBoosts.isEmpty) {
      return _buildEmptyState(
        icon: Icons.flash_off,
        title: 'لا توجد تعزيزات نشطة',
        description: 'اشاهد إعلانات لتفعيل التعزيزات',
        actionText: 'استكشف التعزيزات',
        onAction: () => _tabController.animateTo(0),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadBoosts,
      child: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: _activeBoosts.length,
        itemBuilder: (context, index) {
          final boost = _activeBoosts[index];
          return WorkerBoostCard(
            boost: boost,
            workerId: widget.workerId,
            onBoostActivated: _loadBoosts,
          );
        },
      ),
    );
  }

  /// تبويب التعزيزات المكتملة
  Widget _buildCompletedBoostsTab() {
    if (_completedBoosts.isEmpty) {
      return _buildEmptyState(
        icon: Icons.history,
        title: 'لا يوجد سجل',
        description: 'ستظهر هنا التعزيزات التي استخدمتها',
      );
    }

    return RefreshIndicator(
      onRefresh: _loadBoosts,
      child: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: _completedBoosts.length,
        itemBuilder: (context, index) {
          final boost = _completedBoosts[index];
          return WorkerBoostCard(
            boost: boost,
            workerId: widget.workerId,
            isCompact: true,
          );
        },
      ),
    );
  }

  /// حالة فارغة
  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String description,
    String? actionText,
    VoidCallback? onAction,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.backgroundColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 64,
                color: AppTheme.textLight,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.textMedium,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: TextStyle(
                fontSize: 16,
                color: AppTheme.textMedium,
              ),
              textAlign: TextAlign.center,
            ),
            if (actionText != null && onAction != null) ...[
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: onAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  actionText,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
