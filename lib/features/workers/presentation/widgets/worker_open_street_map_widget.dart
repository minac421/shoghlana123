import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/widgets/open_street_map_widget.dart';
import '../../../../core/utils/latlng_helper.dart';
import '../cubit/worker_cubit.dart';
import '../cubit/worker_state.dart';
import '../../domain/models/worker_location_model.dart';
import '../../../../core/theme/app_theme.dart';

/// مكون خريطة OpenStreetMap لعرض موقع الصنايعي
class WorkerOpenStreetMapWidget extends StatefulWidget {
  final String workerId;
  final double height;
  final bool showControls;
  
  const WorkerOpenStreetMapWidget({
    Key? key,
    required this.workerId,
    this.height = 250,
    this.showControls = true,
  }) : super(key: key);

  @override
  State<WorkerOpenStreetMapWidget> createState() => _WorkerOpenStreetMapWidgetState();
}

class _WorkerOpenStreetMapWidgetState extends State<WorkerOpenStreetMapWidget> {
  late MapController _mapController;
  final List<Marker> _markers = [];
  
  @override
  void initState() {
    super.initState();
    _mapController = MapController();
  }
  
  void _updateMarker(WorkerLocationModel location) {
    setState(() {
      _markers.clear();
      _markers.add(
        createOsmMarker(
          id: 'workerLocation',
          position: LatLng(location.latitude, location.longitude),
          title: 'موقعي الحالي',
          onTap: () {
            // يمكن إضافة إجراء عند النقر على العلامة
          },
        ),
      );
    });
  }
  
  void _centerMap(LatLng position) {
    _mapController.move(position, 15);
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
          _centerMap(LatLng(location.latitude, location.longitude));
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
                    ? OpenStreetMapWidget(
                        center: LatLng(
                          state.currentLocation!.latitude,
                          state.currentLocation!.longitude,
                        ),
                        markers: _markers,
                        height: widget.height,
                        zoom: 15,
                        enableZoomControls: true,
                        enableGestures: true,
                        onMapCreated: (controller) {
                          _mapController = controller;
                          _updateMarker(state.currentLocation!);
                        },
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
                          backgroundColor: Colors.white,
                          child: const Icon(
                            Icons.refresh,
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(height: 8),
                        // زر التمركز
                        FloatingActionButton(
                          heroTag: 'centerMap',
                          mini: true,
                          onPressed: state.currentLocation != null
                              ? () {
                                  _centerMap(LatLng(
                                    state.currentLocation!.latitude,
                                    state.currentLocation!.longitude,
                                  ));
                                }
                              : null,
                          backgroundColor: Colors.white,
                          child: const Icon(
                            Icons.my_location,
                            color: Colors.blue,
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