import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class WorkerSelectionWidget extends StatefulWidget {
  final List<Map<String, dynamic>> workers;
  final String? selectedWorkerId;
  final Function(Map<String, dynamic>) onWorkerSelected;
  final bool isLoading;

  const WorkerSelectionWidget({
    Key? key,
    required this.workers,
    this.selectedWorkerId,
    required this.onWorkerSelected,
    this.isLoading = false,
  }) : super(key: key);

  @override
  State<WorkerSelectionWidget> createState() => _WorkerSelectionWidgetState();
}

class _WorkerSelectionWidgetState extends State<WorkerSelectionWidget> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.person_search,
                  color: AppTheme.primaryColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'اختيار الصنايعي',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          if (widget.isLoading)
            const Center(
              child: CircularProgressIndicator(
                color: AppTheme.primaryColor,
              ),
            )
          else if (widget.workers.isEmpty)
            _buildEmptyState()
          else
            _buildWorkersList(),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(
            Icons.search_off,
            size: 48,
            color: AppTheme.textMedium,
          ),
          const SizedBox(height: 12),
          Text(
            'لا توجد صنايعية متاحين',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'جرب توسيع نطاق البحث أو تغيير الموقع',
            style: TextStyle(
              fontSize: 14,
              color: AppTheme.textMedium,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildWorkersList() {
    return Column(
      children: widget.workers.map((worker) => _buildWorkerItem(worker)).toList(),
    );
  }

  Widget _buildWorkerItem(Map<String, dynamic> worker) {
    final bool isSelected = widget.selectedWorkerId == worker['id'];
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isSelected ? AppTheme.primaryColor.withOpacity(0.1) : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? AppTheme.primaryColor : Colors.grey.shade300,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          // صورة الصنايعي
          CircleAvatar(
            radius: 24,
            backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
            backgroundImage: worker['image'] != null ? NetworkImage(worker['image']) : null,
            child: worker['image'] == null
                ? Icon(
                    Icons.person,
                    color: AppTheme.primaryColor,
                    size: 24,
                  )
                : null,
          ),
          
          const SizedBox(width: 16),
          
          // معلومات الصنايعي
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  worker['name'] ?? 'غير محدد',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                
                // التقييم والمسافة
                Row(
                  children: [
                    Icon(
                      Icons.star,
                      size: 16,
                      color: AppTheme.warningColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${worker['rating'] ?? 0.0}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 12),
                    
                    Icon(
                      Icons.location_on,
                      size: 14,
                      color: AppTheme.textMedium,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${worker['distance'] ?? 0.0} كم',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textMedium,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 4),
                
                // السعر
                Row(
                  children: [
                    Icon(
                      Icons.monetization_on,
                      size: 14,
                      color: AppTheme.textMedium,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${worker['price'] ?? 0} ج.م',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textMedium,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // زر الاختيار
          GestureDetector(
            onTap: () => widget.onWorkerSelected(worker),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.primaryColor : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppTheme.primaryColor : AppTheme.textMedium,
                  width: 2,
                ),
              ),
              child: Icon(
                isSelected ? Icons.check : Icons.add,
                color: isSelected ? Colors.white : AppTheme.textMedium,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
} 