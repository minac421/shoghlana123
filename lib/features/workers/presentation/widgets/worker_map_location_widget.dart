import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as osm;
import '../cubit/worker_cubit.dart';
import '../cubit/worker_state.dart';
import '../../domain/models/worker_location_model.dart';
import '../../../../core/theme/app_theme.dart';

class WorkerMapLocationWidget extends StatefulWidget {
  final String workerId;
  final double height;
  final bool showControls;
  
  const WorkerMapLocationWidget({
    Key? key,
    required this.workerId,
    this.height = 250,
    this.showControls = true,
  }) : super(key: key);

  @override
  State<WorkerMapLocationWidget> createState() => _WorkerMapLocationWidgetState();
}

class _WorkerMapLocationWidgetState extends State<WorkerMapLocationWidget> {
  MapController? _mapController;
  List<Marker> _markers = [];
  
  @override
  void initState() {
    super.initState();
    _mapController = MapController();
  }
  
  @override
  void dispose() {
    super.dispose();
  }
  
  void _updateMarker(WorkerLocationModel location) {
    setState(() {
      _markers = [
        Marker(
          point: osm.LatLng(location.latitude, location.longitude),
          child: const Icon(
            Icons.location_on,
            color: Colors.red,
            size: 40,
          ),
        ),
      ];
    });
  }
  
  void _centerMap(osm.LatLng position) {
    _mapController?.move(position, 15.0);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<WorkerCubit, WorkerState>(
      listenWhen: (previous, current) => 
        previous.currentLocation != current.currentLocation,
      listener: (context, state) {
        if (state.currentLocation != null) {
          final location = state.currentLocation!;
          _updateMarker(location);
          _centerMap(osm.LatLng(location.latitude, location.longitude));
        }
      },
      buildWhen: (previous, current) => 
        previous.currentLocation != current.currentLocation || 
        previous.status != current.status &&
        (current.status == WorkerStateStatus.locationLoading ||
         current.status == WorkerStateStatus.locationSuccess ||
         current.status == WorkerStateStatus.locationError),
      builder: (context, state) {
        return Container(
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.dividerColor),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              children: [
                // الخريطة
                state.currentLocation != null
                    ? FlutterMap(
                        mapController: _mapController,
                        options: MapOptions(
                          initialCenter: osm.LatLng(
                            state.currentLocation!.latitude,
                            state.currentLocation!.longitude,
                          ),
                          initialZoom: 15.0,
                          minZoom: 5.0,
                          maxZoom: 18.0,
                        ),
                        children: [
                          TileLayer(
                            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.example.shoglana',
                            maxZoom: 18,
                        ),
                          MarkerLayer(
                        markers: _markers,
                          ),
                        ],
                      )
                    : const Center(
                        child: Text(
                          'لم يتم تحديد الموقع بعد',
                          style: TextStyle(
                            fontStyle: FontStyle.italic,
                            color: AppTheme.textMedium,
                          ),
                        ),
                      ),
                
                // مؤشر التحميل
                if (state.status == WorkerStateStatus.locationLoading)
                  Container(
                    color: Colors.black.withOpacity(0.1),
                    child: const Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
                
                // أزرار التحكم
                if (widget.showControls)
                  Positioned(
                    bottom: 16,
                    right: 16,
                    child: Column(
                      children: [
                        // زر التحديث
                        FloatingActionButton(
                          heroTag: 'updateLocation',
                          mini: true,
                          onPressed: () {
                            context
                                .read<WorkerCubit>()
                                .updateWorkerLocation(widget.workerId);
                          },
                          backgroundColor: AppTheme.cardColor,
                          child: const Icon(
                            Icons.refresh,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        // زر التمركز
                        FloatingActionButton(
                          heroTag: 'centerMap',
                          mini: true,
                          onPressed: state.currentLocation != null
                              ? () {
                                  _centerMap(osm.LatLng(
                                    state.currentLocation!.latitude,
                                    state.currentLocation!.longitude,
                                  ));
                                }
                              : null,
                          backgroundColor: AppTheme.cardColor,
                          child: const Icon(
                            Icons.my_location,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                
                // رسالة الخطأ
                if (state.status == WorkerStateStatus.locationError)
                  Positioned(
                    top: 16,
                    left: 16,
                    right: 16,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.red.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        state.errorMessage ?? 'حدث خطأ في تحديد الموقع',
                        style: TextStyle(
                          color: Colors.red.shade800,
                          fontSize: 12,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
} 