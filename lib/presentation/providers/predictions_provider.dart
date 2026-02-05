import 'package:flutter/foundation.dart';
import '../../data/models/prediction_models.dart';
import '../../data/repositories/predictions_repository.dart';

/// Provider des prédictions
class PredictionsProvider with ChangeNotifier {
  final PredictionsRepository _repository;

  bool _isLoadingPonctuelle = false;
  bool _isLoadingFuture = false;

  PredictionPonctuelle? _predictionPonctuelle;
  PredictionFuture? _predictionFuture;

  String? _errorPonctuelle;
  String? _errorFuture;

  PredictionsProvider({PredictionsRepository? repository})
    : _repository = repository ?? PredictionsRepository();

  // Getters
  bool get isLoadingPonctuelle => _isLoadingPonctuelle;

  bool get isLoadingFuture => _isLoadingFuture;

  bool get isLoading => _isLoadingPonctuelle || _isLoadingFuture;

  PredictionPonctuelle? get predictionPonctuelle => _predictionPonctuelle;

  PredictionFuture? get predictionFuture => _predictionFuture;

  String? get errorPonctuelle => _errorPonctuelle;

  String? get errorFuture => _errorFuture;

  /// Charge une prédiction ponctuelle
  Future<bool> loadPredictionPonctuelle({
    required String animalType,
    required String predictionDate,
  }) async {
    _isLoadingPonctuelle = true;
    _errorPonctuelle = null;
    _predictionPonctuelle = null;
    notifyListeners();

    final result = await _repository.getPredictionPonctuelle(
      animalType: animalType,
      predictionDate: predictionDate,
    );

    _isLoadingPonctuelle = false;

    if (result.isSuccess && result.data != null) {
      _predictionPonctuelle = result.data;
      _errorPonctuelle = null;
      notifyListeners();
      return true;
    } else {
      _errorPonctuelle = result.error;
      notifyListeners();
      return false;
    }
  }

  /// Charge les prédictions futures
  Future<bool> loadPredictionFuture({
    required String animalType,
    required int months,
  }) async {
    _isLoadingFuture = true;
    _errorFuture = null;
    _predictionFuture = null;
    notifyListeners();

    final result = await _repository.getPredictionFuture(
      animalType: animalType,
      months: months,
    );

    _isLoadingFuture = false;

    if (result.isSuccess && result.data != null) {
      _predictionFuture = result.data;
      _errorFuture = null;
      notifyListeners();
      return true;
    } else {
      _errorFuture = result.error;
      notifyListeners();
      return false;
    }
  }

  /// Réinitialise la prédiction ponctuelle
  void clearPonctuelle() {
    _predictionPonctuelle = null;
    _errorPonctuelle = null;
    notifyListeners();
  }

  /// Réinitialise la prédiction future
  void clearFuture() {
    _predictionFuture = null;
    _errorFuture = null;
    notifyListeners();
  }

  /// Réinitialise tout
  void clearAll() {
    _predictionPonctuelle = null;
    _predictionFuture = null;
    _errorPonctuelle = null;
    _errorFuture = null;
    notifyListeners();
  }
}
