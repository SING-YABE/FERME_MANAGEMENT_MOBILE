import 'package:flutter/foundation.dart';
import '../../data/models/alerte_models.dart';
import '../../data/repositories/alertes_repository.dart';

/// Provider alertes IA + prédictions aliments
class AlertesProvider with ChangeNotifier {
  final AlertesRepository _repository;

  AlertesProvider({AlertesRepository? repository})
      : _repository = repository ?? AlertesRepository();

  bool _isLoadingAlertes = false;
  bool _isLoadingPrediction = false;
  bool _isLoadingFuture = false;

  AlertesIASummary? _alertesSummary;
  PredictionAliment? _predictionAliment;
  PredictionAlimentFuture? _predictionFuture;

  String? _alertesError;
  String? _predictionError;

  // ── Getters ────────────────────────────────────────────────────────────────
  bool get isLoadingAlertes => _isLoadingAlertes;
  bool get isLoadingPrediction => _isLoadingPrediction;
  bool get isLoadingFuture => _isLoadingFuture;

  AlertesIASummary? get alertesSummary => _alertesSummary;
  PredictionAliment? get predictionAliment => _predictionAliment;
  PredictionAlimentFuture? get predictionFuture => _predictionFuture;

  int get nbAlertsCritiques => _alertesSummary?.criticalCount ?? 0;
  int get nbAlertsTotal => _alertesSummary?.totalAlerts ?? 0;

  String? get alertesError => _alertesError;
  String? get predictionError => _predictionError;

  // ── Chargements ────────────────────────────────────────────────────────────

  Future<void> loadAlertes() async {
    _isLoadingAlertes = true;
    _alertesError = null;
    notifyListeners();

    final result = await _repository.getAlertes();
    if (result.isSuccess && result.data != null) {
      _alertesSummary = result.data;
    } else {
      _alertesError = result.error;
    }

    _isLoadingAlertes = false;
    notifyListeners();
  }

  Future<void> predictAliment({
    required String alimentType,
    required String predictionDate,
    String? categorie,
  }) async {
    _isLoadingPrediction = true;
    _predictionError = null;
    _predictionAliment = null;
    notifyListeners();

    final result = await _repository.predictAliment(
      alimentType: alimentType,
      predictionDate: predictionDate,
      categorie: categorie,
    );

    if (result.isSuccess && result.data != null) {
      _predictionAliment = result.data;
    } else {
      _predictionError = result.error;
    }

    _isLoadingPrediction = false;
    notifyListeners();
  }

  Future<void> predictAlimentFuture({
    required String alimentType,
    int months = 3,
    String? categorie,
  }) async {
    _isLoadingFuture = true;
    _predictionError = null;
    _predictionFuture = null;
    notifyListeners();

    final result = await _repository.predictAlimentFuture(
      alimentType: alimentType,
      months: months,
      categorie: categorie,
    );

    if (result.isSuccess && result.data != null) {
      _predictionFuture = result.data;
    } else {
      _predictionError = result.error;
    }

    _isLoadingFuture = false;
    notifyListeners();
  }

  void clearPredictions() {
    _predictionAliment = null;
    _predictionFuture = null;
    _predictionError = null;
    notifyListeners();
  }
}
