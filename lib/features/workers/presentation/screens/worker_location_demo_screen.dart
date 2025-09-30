import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/worker_cubit.dart';
import '../cubit/worker_state.dart';
import '../widgets/worker_location_status_widget.dart';
import '../widgets/worker_open_street_map_widget.dart';
import '../../domain/models/worker_location_model.dart';

class WorkerLocationDemoScreen extends StatefulWidget {
  const WorkerLocationDemoScreen({Key? key}) : super(key: key);

  @override
  State<WorkerLocationDemoScreen> createState() => _WorkerLocationDemoScreenState();
}

class _WorkerLocationDemoScreenState extends State<WorkerLocationDemoScreen> {
  // معرف وهمي للصنايعي
  final String _mockWorkerId = 'worker-123';
  
  @override
  void initState() {
    super.initState();
    // تحديث الموقع عند بدء الشاشة
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WorkerCubit>().getWorkerLocation(_mockWorkerId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('شاشة عرض الموقع'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // حالة تتبع الموقع
              WorkerLocationStatusWidget(workerId: _mockWorkerId),
              
              const SizedBox(height: 20),
              
              // خريطة OpenStreetMap
              const Text(
                'خريطة الموقع (OpenStreetMap):',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              WorkerOpenStreetMapWidget(
                workerId: _mockWorkerId,
                height: 250,
                showControls: true,
              ),
              
              const SizedBox(height: 20),
              
              // أزرار المحاكاة
              const Text(
                'أدوات المحاكاة:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              _buildSimulationTools(),
            ],
          ),
        ),
      ),
    );
  }
  
  // أدوات للمحاكاة
  Widget _buildSimulationTools() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            // نقل الموقع إلى موقع آخر في القاهرة
            ElevatedButton.icon(
              onPressed: () {
                _simulateLocationChange(30.0444, 31.2357, 'وسط القاهرة');
              },
              icon: const Icon(Icons.location_city),
              label: const Text('محاكاة الموقع في وسط القاهرة'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 45),
              ),
            ),
            const SizedBox(height: 8),
            
            // نقل الموقع إلى الإسكندرية
            ElevatedButton.icon(
              onPressed: () {
                _simulateLocationChange(31.2001, 29.9187, 'الإسكندرية');
              },
              icon: const Icon(Icons.beach_access),
              label: const Text('محاكاة الموقع في الإسكندرية'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 45),
              ),
            ),
            const SizedBox(height: 8),
            
            // محاكاة الحركة
            ElevatedButton.icon(
              onPressed: () {
                _simulateMovement();
              },
              icon: const Icon(Icons.directions_car),
              label: const Text('محاكاة الحركة'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 45),
                backgroundColor: Colors.amber,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  // محاكاة تغيير الموقع
  void _simulateLocationChange(double lat, double lng, String address) {
    // تحديث الموقع في الخادم
    context.read<WorkerCubit>().updateWorkerLocation(_mockWorkerId);
    
    // عرض رسالة
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم تغيير الموقع إلى $address'),
        duration: const Duration(seconds: 2),
      ),
    );
  }
  
  // محاكاة الحركة (وهمي)
  void _simulateMovement() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('بدأت محاكاة الحركة - سيتم تحديث الموقع كل 5 ثوان'),
        duration: Duration(seconds: 2),
      ),
    );
    
    // في التطبيق الحقيقي يمكن إضافة منطق أكثر تعقيدًا لمحاكاة الحركة
    context.read<WorkerCubit>().startLocationTracking(_mockWorkerId);
  }
} 