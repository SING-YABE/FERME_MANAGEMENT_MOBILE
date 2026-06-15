import 'package:flutter/foundation.dart';
import '../../data/models/reproduction_models.dart';
import '../../data/models/dashboard_models.dart';
import '../../data/repositories/reproductions_repository.dart';

/// Provider des reproductions
///
/// Gère : liste, détail, stats, alertes mise-bas, création
class ReproductionsProvider with ChangeNotifier {
  final ReproductionsRepository _repository;

  ReproductionsProvider({ReproductionsRepository? repository})
      : _repository = repository ?? ReproductionsRepository();

  bool _isLoading = false;
  bool _isLoadingAlertes = false;
  bool _isSaving = false;

  List<Reproduction> _reproductions = [];
  List<AlerteMiseBas> _alertes = [];
  ReproductionStats? _stats;

  String? _error;
  String? _alertesError;
  String? _saveError;
  String? _saveSuccess;

  // ── Getters ────────────────────────────────────────────────────────────────
  bool get isLoading => _isLoading;
  bool get isLoadingAlertes => _isLoadingAlertes;
  bool get isSaving => _isSaving;

  List<Reproduction> get reproductions => _reproductions;
  List<AlerteMiseBas> get alertes => _alertes;
  List<AlerteMiseBas> get alertesImminentes =>
      _alertes.where((a) => a.estImminente).toList();
  ReproductionStats? get stats => _stats;

  String? get error => _error;
  String? get alertesError => _alertesError;
  String? get saveError => _saveError;
  String? get saveSuccess => _saveSuccess;

  // ── Chargements ────────────────────────────────────────────────────────────

  Future<void> loadReproductions() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _repository.getReproductions();
    if (result.isSuccess && result.data != null) {
      _reproductions = result.data!;
    } else {
      _error = result.error;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadStats() async {
    final result = await _repository.getStats();
    if (result.isSuccess && result.data != null) {
      _stats = result.data;
      notifyListeners();
    }
  }

  Future<void> loadAlertes() async {
    _isLoadingAlertes = true;
    _alertesError = null;
    notifyListeners();

    final result = await _repository.getAlertes();
    if (result.isSuccess && result.data != null) {
      _alertes = result.data!;
    } else {
      _alertesError = result.error;
    }

    _isLoadingAlertes = false;
    notifyListeners();
  }

  Future<void> loadAll() async {
    await Future.wait([loadReproductions(), loadStats(), loadAlertes()]);
  }

  // ── Actions ────────────────────────────────────────────────────────────────

  Future<bool> createReproduction(ReproductionCreate data) async {
    _isSaving = true;
    _saveError = null;
    _saveSuccess = null;
    notifyListeners();

    final result = await _repository.createReproduction(data);

    _isSaving = false;
    if (result.isSuccess && result.data != null) {
      _reproductions.insert(0, result.data!);
      _saveSuccess = 'Saillie enregistrée avec succès';
      notifyListeners();
      return true;
    } else {
      _saveError = result.error;
      notifyListeners();
      return false;
    }
  }

  void clearMessages() {
    _saveError = null;
    _saveSuccess = null;
    notifyListeners();
  }
}
