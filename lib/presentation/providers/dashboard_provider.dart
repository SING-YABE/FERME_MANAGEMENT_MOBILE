import 'package:flutter/foundation.dart';
import '../../data/models/dashboard_models.dart';
import '../../data/models/animal_models.dart';
import '../../data/repositories/dashboard_repository.dart';

/// Provider du Dashboard
///
/// Agrège : stats reproduction, effectif par type, KPIs Python
class DashboardProvider with ChangeNotifier {
  final DashboardRepository _repository;

  DashboardProvider({DashboardRepository? repository})
      : _repository = repository ?? DashboardRepository();

  // États
  bool _isLoadingStats = false;
  bool _isLoadingCount = false;
  bool _isLoadingKpi = false;

  // Données
  ReproductionStats? _reproductionStats;
  List<AnimalCountByType> _countByType = [];
  Map<String, dynamic>? _kpiRaw;

  // Erreurs
  String? _statsError;

  // ── Getters ────────────────────────────────────────────────────────────────
  bool get isLoadingStats => _isLoadingStats;
  bool get isLoadingAny =>
      _isLoadingStats || _isLoadingCount || _isLoadingKpi;

  ReproductionStats? get reproductionStats => _reproductionStats;
  List<AnimalCountByType> get countByType => _countByType;
  Map<String, dynamic>? get kpiRaw => _kpiRaw;
  int get totalAnimaux => _countByType.fold(0, (s, c) => s + c.count);
  String? get statsError => _statsError;

  // ── Chargements ────────────────────────────────────────────────────────────

  Future<void> loadReproductionStats() async {
    _isLoadingStats = true;
    _statsError = null;
    notifyListeners();

    final result = await _repository.getReproductionStats();
    if (result.isSuccess && result.data != null) {
      _reproductionStats = result.data;
    } else {
      _statsError = result.error;
    }

    _isLoadingStats = false;
    notifyListeners();
  }

  Future<void> loadCountByType() async {
    _isLoadingCount = true;
    notifyListeners();

    final result = await _repository.getCountByType();
    if (result.isSuccess && result.data != null) {
      // Fusionner les entrées ayant le même nom (le backend peut retourner
      // plusieurs types distincts avec le même libellé, ex: "Porcelet" x2)
      final merged = <String, int>{};
      for (final item in result.data!) {
        if (item.typeAnimal.isEmpty) continue;
        merged[item.typeAnimal] =
            (merged[item.typeAnimal] ?? 0) + item.count;
      }
      _countByType = merged.entries
          .where((e) => e.value > 0)
          .map((e) => AnimalCountByType(typeAnimal: e.key, count: e.value))
          .toList()
        ..sort((a, b) => b.count.compareTo(a.count)); // tri décroissant
    }

    _isLoadingCount = false;
    notifyListeners();
  }

  Future<void> loadKpiRaw() async {
    _isLoadingKpi = true;
    notifyListeners();

    final result = await _repository.getKpiRaw();
    if (result.isSuccess && result.data != null) {
      _kpiRaw = result.data;
    }

    _isLoadingKpi = false;
    notifyListeners();
  }

  Future<void> loadAllData() async {
    await Future.wait([
      loadReproductionStats(),
      loadCountByType(),
      loadKpiRaw(),
    ]);
  }

  Future<void> refresh() async => loadAllData();

  void clear() {
    _reproductionStats = null;
    _countByType = [];
    _kpiRaw = null;
    _statsError = null;
    notifyListeners();
  }
}