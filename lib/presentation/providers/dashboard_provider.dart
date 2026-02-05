import 'package:flutter/foundation.dart';
import '../../data/models/dashboard_models.dart';
import '../../data/repositories/dashboard_repository.dart';

/// Provider du Dashboard
///
/// Gère l'état des données du tableau de bord
class DashboardProvider with ChangeNotifier {
  final DashboardRepository _repository;

  // États de chargement
  bool _isLoadingStats = false;

  // Données
  ReproductionStats? _reproductionStats;

  // Messages d'erreur
  String? _statsError;

  DashboardProvider({DashboardRepository? repository})
      : _repository = repository ?? DashboardRepository();

  // Getters - États de chargement
  bool get isLoadingStats => _isLoadingStats;
  bool get isLoadingAny => _isLoadingStats;

  // Getters - Données
  ReproductionStats? get reproductionStats => _reproductionStats;

  // Getters - Erreurs
  String? get statsError => _statsError;

  /// Charge toutes les données du dashboard
  Future<void> loadAllData() async {
    await loadReproductionStats();
  }

  /// Charge les statistiques de reproduction
  Future<void> loadReproductionStats() async {
    _isLoadingStats = true;
    _statsError = null;
    notifyListeners();

    final result = await _repository.getReproductionStats();

    if (result.isSuccess && result.data != null) {
      _reproductionStats = result.data;
      _statsError = null;
    } else {
      _statsError = result.error;
    }

    _isLoadingStats = false;
    notifyListeners();
  }

  /// Rafraîchit toutes les données
  Future<void> refresh() async {
    await loadAllData();
  }

  /// Efface toutes les données et erreurs
  void clear() {
    _reproductionStats = null;
    _statsError = null;
    notifyListeners();
  }
}