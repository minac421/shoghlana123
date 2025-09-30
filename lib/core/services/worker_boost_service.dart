import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/worker_boost_model.dart';

/// خدمة إدارة تعزيز الصنايعية
class WorkerBoostService {
  static WorkerBoostService? _instance;
  static WorkerBoostService get instance => _instance ??= WorkerBoostService._();
  WorkerBoostService._();

  static const String _boostsKey = 'worker_boosts';
  final Uuid _uuid = const Uuid();

  /// بدء تعزيز جديد للصنايعي
  Future<WorkerBoostModel?> startBoost({
    required String workerId,
    required WorkerBoostType boostType,
    BoostLevel level = BoostLevel.basic,
  }) async {
    try {
      final templates = WorkerBoostTemplates.getAvailableBoosts();
      final template = templates.firstWhere(
        (t) => t['type'] == boostType && t['level'] == level,
        orElse: () => templates.first,
      );

      final boost = WorkerBoostModel(
        id: _uuid.v4(),
        workerId: workerId,
        type: boostType,
        level: level,
        title: template['title'],
        description: template['description'],
        benefits: template['benefits'],
        requiredAds: template['required_ads'],
        duration: Duration(hours: template['duration_hours']),
        adsWatched: 0,
        isActive: false,
      );

      await _saveBoost(boost);
      return boost;
    } catch (e) {
      return null;
    }
  }

  /// الحصول على جميع تعزيزات الصنايعي
  Future<List<WorkerBoostModel>> getWorkerBoosts(String workerId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final boostsJson = prefs.getStringList('${_boostsKey}_$workerId') ?? [];
      
      return boostsJson
          .map((json) => _parseBoost(jsonDecode(json)))
          .where((boost) => boost != null)
          .cast<WorkerBoostModel>()
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// الحصول على التعزيزات النشطة للصنايعي
  Future<List<WorkerBoostModel>> getActiveBoosts(String workerId) async {
    try {
      final allBoosts = await getWorkerBoosts(workerId);
      return allBoosts.where((boost) => boost.isActive && !boost.isExpired).toList();
    } catch (e) {
      return [];
    }
  }

  /// الحصول على التعزيزات المتاحة
  List<Map<String, dynamic>> getAvailableBoosts() {
    return WorkerBoostTemplates.getAvailableBoosts();
  }

  /// مشاهدة إعلان لتقدم التعزيز
  Future<bool> watchAdForBoost({
    required String boostId,
    required String workerId,
  }) async {
    // محاكاة مشاهدة الإعلان
    await Future.delayed(const Duration(seconds: 2));
    return true;
  }

  /// حفظ التعزيز
  Future<void> _saveBoost(WorkerBoostModel boost) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = '${_boostsKey}_${boost.workerId}';
      final boosts = prefs.getStringList(key) ?? [];
      boosts.add(jsonEncode(boost.toJson()));
      await prefs.setStringList(key, boosts);
    } catch (e) {
      // Handle error
    }
  }

  /// تحليل JSON للتعزيز
  WorkerBoostModel? _parseBoost(Map<String, dynamic> json) {
    try {
      return WorkerBoostModel(
        id: json['id'] as String,
        workerId: json['workerId'] as String,
        type: WorkerBoostType.values.firstWhere(
          (e) => e.toString().split('.').last == json['type'],
          orElse: () => WorkerBoostType.priorityListing,
        ),
        level: BoostLevel.values.firstWhere(
          (e) => e.toString().split('.').last == json['level'],
          orElse: () => BoostLevel.basic,
        ),
        title: json['title'] as String,
        description: json['description'] as String,
        benefits: json['benefits'] as String,
        requiredAds: json['requiredAds'] as int,
        duration: Duration(seconds: json['duration'] as int),
        isActive: json['isActive'] as bool? ?? false,
        adsWatched: json['adsWatched'] as int? ?? 0,
      );
    } catch (e) {
      return null;
    }
  }
}
