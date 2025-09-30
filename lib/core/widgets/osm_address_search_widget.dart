import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../theme/app_theme.dart';
import '../services/osm_search_service.dart';
import 'package:http/http.dart' as http;

/// مكون للبحث عن العناوين في خرائط OpenStreetMap
class OsmAddressSearchWidget extends StatefulWidget {
  /// دالة تُستدعى عند اختيار موقع من نتائج البحث
  final Function(LocationSearchResult) onLocationSelected;
  
  /// نص البحث الافتراضي
  final String? initialQuery;
  
  /// تعطيل البحث
  final bool disabled;
  
  /// استخدام البيانات التجريبية بدلاً من الخدمة الحقيقية
  final bool useMockService;

  const OsmAddressSearchWidget({
    Key? key,
    required this.onLocationSelected,
    this.initialQuery,
    this.disabled = false,
    this.useMockService = false,
  }) : super(key: key);

  @override
  State<OsmAddressSearchWidget> createState() => _OsmAddressSearchWidgetState();
}

class _OsmAddressSearchWidgetState extends State<OsmAddressSearchWidget> {
  final TextEditingController _searchController = TextEditingController();
  late OsmSearchService _searchService;
  List<LocationSearchResult> _searchResults = [];
  bool _isLoading = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    
    // تهيئة خدمة البحث
    _searchService = widget.useMockService
        ? MockOsmSearchService()
        : OsmSearchService(client: http.Client());
    
    // تعيين نص البحث الافتراضي
    if (widget.initialQuery != null && widget.initialQuery!.isNotEmpty) {
      _searchController.text = widget.initialQuery!;
      _performSearch(widget.initialQuery!);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // إجراء البحث وفقًا لنص الاستعلام
  Future<void> _performSearch(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _searchResults = [];
        _errorMessage = '';
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final result = await _searchService.searchLocation(query);
      
      result.fold(
        (failure) {
          setState(() {
            _errorMessage = failure.message;
            _searchResults = [];
            _isLoading = false;
          });
        },
        (locations) {
          setState(() {
            _searchResults = locations;
            _isLoading = false;
          });
        },
      );
    } catch (e) {
      setState(() {
        _errorMessage = 'حدث خطأ أثناء البحث: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // حقل البحث
        TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'ابحث عن موقع أو عنوان...',
            prefixIcon: const Icon(Icons.search),
            suffix: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, size: 16),
                    onPressed: () {
                      _searchController.clear();
                      setState(() {
                        _searchResults = [];
                      });
                    },
                  )
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
          ),
          enabled: !widget.disabled,
          onChanged: (value) {
            // تأخير البحث حتى يتوقف المستخدم عن الكتابة
            Future.delayed(const Duration(milliseconds: 500), () {
              if (value == _searchController.text) {
                _performSearch(value);
              }
            });
          },
          textInputAction: TextInputAction.search,
          onSubmitted: _performSearch,
        ),
        
        // حالة التحميل
        if (_isLoading)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            alignment: Alignment.center,
            child: const CircularProgressIndicator(strokeWidth: 2),
          ),
          
        // رسالة الخطأ
        if (_errorMessage.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(8),
            margin: const EdgeInsets.only(top: 8),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(Icons.error_outline, color: Colors.red.shade700, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _errorMessage,
                    style: TextStyle(color: Colors.red.shade700, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          
        // قائمة نتائج البحث
        if (_searchResults.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 8),
            constraints: const BoxConstraints(maxHeight: 250),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: _searchResults.length,
              separatorBuilder: (context, index) => Divider(
                height: 1,
                color: Colors.grey.shade200,
              ),
              itemBuilder: (context, index) {
                final result = _searchResults[index];
                return ListTile(
                  title: Text(
                    result.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    '${result.city ?? ''} ${result.country ?? ''}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12),
                  ),
                  leading: Icon(
                    _getIconForLocationType(result.type),
                    color: AppTheme.primaryColor,
                  ),
                  dense: true,
                  onTap: () {
                    // استدعاء الدالة المرتبطة عند اختيار الموقع
                    widget.onLocationSelected(result);
                  },
                );
              },
            ),
          ),
      ],
    );
  }
  
  // تحديد أيقونة مناسبة حسب نوع الموقع
  IconData _getIconForLocationType(String? type) {
    switch (type) {
      case 'city':
        return Icons.location_city;
      case 'building':
        return Icons.home;
      case 'amenity':
        return Icons.local_activity;
      case 'shop':
        return Icons.shopping_cart;
      case 'road':
        return Icons.add_road;
      default:
        return Icons.place;
    }
  }
} 