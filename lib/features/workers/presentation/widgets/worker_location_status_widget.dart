import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/worker_cubit.dart';
import '../cubit/worker_state.dart';
import '../../domain/models/worker_location_model.dart';
import '../../../../core/theme/app_theme.dart';

class WorkerLocationStatusWidget extends StatelessWidget {
  final String workerId;
  final bool showMap;
  
  const WorkerLocationStatusWidget({
    Key? key,
    required this.workerId,
    this.showMap = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WorkerCubit, WorkerState>(
      buildWhen: (previous, current) => 
        previous.isTrackingLocation != current.isTrackingLocation ||
        previous.currentLocation != current.currentLocation ||
        (previous.status != current.status && 
          (current.status == WorkerStateStatus.locationLoading || 
           current.status == WorkerStateStatus.locationSuccess || 
           current.status == WorkerStateStatus.locationError)),
      builder: (context, state) {
        final isTracking = state.isTrackingLocation;
        
        return Card(
          margin: const EdgeInsets.all(8.0),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: isTracking ? AppTheme.successColor.withOpacity(0.3) : AppTheme.textLight.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          color: isTracking ? AppTheme.successColor : AppTheme.textLight,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'تتبع الموقع',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Switch(
                      value: isTracking,
                      activeColor: AppTheme.successColor,
                      onChanged: (value) {
                        if (value) {
                          context.read<WorkerCubit>().startLocationTracking(workerId);
                        } else {
                          context.read<WorkerCubit>().stopLocationTracking();
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (state.status == WorkerStateStatus.locationLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.0),
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    ),
                  )
                else
                  _buildLocationInfo(context, state),
                if (state.status == WorkerStateStatus.locationError)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      state.errorMessage ?? 'حدث خطأ في تتبع الموقع',
                      style: TextStyle(
                        color: Colors.red.shade700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () {
                    context.read<WorkerCubit>().updateWorkerLocation(workerId);
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('تحديث الموقع'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 40),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
  
  Widget _buildLocationInfo(BuildContext context, WorkerState state) {
    final location = state.currentLocation;
    
    if (location == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8.0),
        child: Text(
          'لم يتم تحديد الموقع بعد',
          style: TextStyle(fontStyle: FontStyle.italic, color: AppTheme.textLight),
        ),
      );
    }
    
    // عرض معلومات الموقع الحالية
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'آخر تحديث: ${_formatDateTime(location.timestamp)}',
          style: const TextStyle(fontSize: 12, color: AppTheme.textLight),
        ),
        const SizedBox(height: 4),
        if (location.address != null) ...[
          Text(
            'العنوان: ${location.address}',
            style: const TextStyle(fontSize: 14, color: AppTheme.textLight),
          ),
          const SizedBox(height: 4),
        ],
        Text(
          'الإحداثيات: ${location.latitude.toStringAsFixed(6)}, ${location.longitude.toStringAsFixed(6)}',
          style: const TextStyle(fontSize: 12, color: AppTheme.textLight),
        ),
        if (location.speed != null && location.speed! > 0) ...[
          const SizedBox(height: 4),
          Text(
            'السرعة: ${(location.speed! * 3.6).toStringAsFixed(1)} كم/س',
            style: const TextStyle(fontSize: 12, color: AppTheme.textLight),
          ),
        ],
      ],
    );
  }
  
  // تنسيق التاريخ والوقت بطريقة سهلة القراءة
  String _formatDateTime(DateTime datetime) {
    final now = DateTime.now();
    final difference = now.difference(datetime);
    
    if (difference.inMinutes < 1) {
      return 'الآن';
    } else if (difference.inMinutes < 60) {
      return 'منذ ${difference.inMinutes} دقيقة';
    } else if (difference.inHours < 24) {
      return 'منذ ${difference.inHours} ساعة';
    } else {
      return '${datetime.day}/${datetime.month}/${datetime.year} ${datetime.hour}:${datetime.minute}';
    }
  }
} 