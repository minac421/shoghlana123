import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_map/flutter_map.dart';
import '../../../core/widgets/open_street_map_widget.dart';
import '../../../core/widgets/osm_address_search_widget.dart';
import '../../../core/services/osm_search_service.dart';
import '../../../core/theme/app_theme.dart';

class OpenStreetMapDemoPage extends StatefulWidget {
  const OpenStreetMapDemoPage({Key? key}) : super(key: key);

  @override
  State<OpenStreetMapDemoPage> createState() => _OpenStreetMapDemoPageState();
}

class _OpenStreetMapDemoPageState extends State<OpenStreetMapDemoPage> {
  final LatLng _initialPosition = const LatLng(30.0444, 31.2357); // القاهرة
  final List<Marker> _markers = [];
  MapController? _mapController;
  bool _isSearchVisible = false;
  
  @override
  void initState() {
    super.initState();
    // إضافة علامة على الموقع الافتراضي
    _markers.add(
      createOsmMarker(
        id: 'defaultMarker',
        position: _initialPosition,
        title: 'موقع افتراضي',
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تم النقر على العلامة')),
          );
        },
      ),
    );
  }
  
  void _addMarkerAtPosition(LatLng position) {
    setState(() {
      _markers.add(
        createOsmMarker(
          id: 'marker_${_markers.length}',
          position: position,
          title: 'علامة جديدة',
          icon: Icon(
            Icons.place,
            color: AppTheme.errorColor,
            size: 30,
          ),
        ),
      );
    });
  }
  
  void _handleSearchResultSelected(LocationSearchResult result) {
    final position = result.toLatLng();
    
    setState(() {
      _markers.add(
        createOsmMarker(
          id: 'search_${_markers.length}',
          position: position,
          title: result.displayName.split(',').first, // استخدام الجزء الأول من العنوان كعنوان للعلامة
          snippet: result.displayName,
          icon: Icon(
            Icons.search,
            color: AppTheme.primaryColor,
            size: 30,
          ),
        ),
      );
      
      // إغلاق البحث
      _isSearchVisible = false;
    });
    
    // انتقال الخريطة للموقع المحدد
    _mapController?.move(position, 15);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تجربة خريطة OpenStreetMap'),
        centerTitle: true,
        actions: [
          // زر تبديل البحث
          IconButton(
            icon: Icon(
              _isSearchVisible ? Icons.close : Icons.search,
              color: Colors.black87,
            ),
            onPressed: () {
              setState(() {
                _isSearchVisible = !_isSearchVisible;
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // شريط البحث
          if (_isSearchVisible)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: OsmAddressSearchWidget(
                onLocationSelected: _handleSearchResultSelected,
                useMockService: true, // استخدام بيانات تجريبية
              ),
            ),
          
          // الخريطة
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: OpenStreetMapWidget(
                center: _initialPosition,
                markers: _markers,
                zoom: 12,
                onTap: _addMarkerAtPosition,
                onMapCreated: (controller) {
                  _mapController = controller;
                },
              ),
            ),
          ),
          
          // أدوات التحكم
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Text(
                  'انقر على الخريطة لإضافة علامة',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          _markers.clear();
                          _markers.add(
                            createOsmMarker(
                              id: 'defaultMarker',
                              position: _initialPosition,
                              title: 'موقع افتراضي',
                            ),
                          );
                        });
                        _mapController?.move(_initialPosition, 12);
                      },
                      icon: const Icon(Icons.delete),
                      label: const Text('مسح العلامات'),
                    ),
                    ElevatedButton.icon(
                      onPressed: () {
                        if (_markers.isNotEmpty) {
                          _mapController?.move(_markers.last.point, 15);
                        }
                      },
                      icon: const Icon(Icons.navigation),
                      label: const Text('الانتقال للعلامة الأخيرة'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      _isSearchVisible = !_isSearchVisible;
                    });
                  },
                  icon: Icon(_isSearchVisible ? Icons.close : Icons.search),
                  label: Text(_isSearchVisible ? 'إغلاق البحث' : 'بحث عن عنوان'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
} 