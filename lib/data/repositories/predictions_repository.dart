import '../models/prediction_models.dart';
import '../services/api_service.dart';
import '../../core/constants/app_constants.dart';

/// Repository des prédictions
class PredictionsRepository {
  final ApiService _apiService;

  PredictionsRepository({ApiService? apiService})
    : _apiService = apiService ?? ApiService();

  /// Récupère une prédiction ponctuelle
  Future<ApiResult<PredictionPonctuelle>> getPredictionPonctuelle({
    required String animalType,
    required String predictionDate,
  }) async {
    final endpoint =
        '${AppConstants.predictPonctuelleEndpoint}?animal_type=$animalType&prediction_date=$predictionDate';
    final result = await _apiService.getPython(endpoint);

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(
        result.error ?? 'Erreur lors de la récupération de la prédiction',
      );
    }

    try {
      final prediction = PredictionPonctuelle.fromJson(
        result.data as Map<String, dynamic>,
      );
      return ApiResult.success(prediction);
    } catch (e) {
      return ApiResult.error('Erreur de traitement: $e');
    }
  }

  /// Récupère les prédictions futures (évolution)
  Future<ApiResult<PredictionFuture>> getPredictionFuture({
    required String animalType,
    required int months,
  }) async {
    final endpoint =
        '${AppConstants.predictFutureEndpoint}?animal_type=$animalType&months=$months';

    final result = await _apiService.getPython(endpoint);

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(
        result.error ?? 'Erreur lors de la récupération des prédictions',
      );
    }

    try {
      final prediction = PredictionFuture.fromJson(
        result.data as Map<String, dynamic>,
      );
      return ApiResult.success(prediction);
    } catch (e) {
      return ApiResult.error('Erreur de traitement: $e');
    }
  }
}
