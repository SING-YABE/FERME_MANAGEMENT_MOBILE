import '../models/alerte_models.dart';
import '../services/python_api_service.dart';
import '../../core/constants/app_constants.dart';

/// Repository alertes IA et prédictions aliments (Python backend)
///
/// Entrées  : type d'aliment, date, nb mois
/// Sorties  : [AlertesIASummary], [PredictionAliment], [PredictionAlimentFuture]
class AlertesRepository {
  final PythonApiService _api;

  AlertesRepository({PythonApiService? api})
      : _api = api ?? PythonApiService();

  // ── Alertes IA ─────────────────────────────────────────────────────────────

  /// GET /advisor/alerts
  Future<ApiResult<AlertesIASummary>> getAlertes() async {
    final result = await _api.get(AppConstants.advisorAlertsEndpoint);

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(result.error ?? 'Erreur alertes IA');
    }
    try {
      return ApiResult.success(
          AlertesIASummary.fromJson(result.data as Map<String, dynamic>));
    } catch (e) {
      return ApiResult.error('Erreur de traitement: $e');
    }
  }

  // ── Prédictions prix aliments ──────────────────────────────────────────────

  /// GET /predict/aliment?aliment_type=...&prediction_date=...
  Future<ApiResult<PredictionAliment>> predictAliment({
    required String alimentType,
    required String predictionDate, // yyyy-MM-dd
    String? categorie,
  }) async {
    var endpoint =
        '${AppConstants.predictAlimentEndpoint}?aliment_type=${Uri.encodeComponent(alimentType)}&prediction_date=$predictionDate';
    if (categorie != null) {
      endpoint += '&categorie=${Uri.encodeComponent(categorie)}';
    }

    final result = await _api.get(endpoint);

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(result.error ?? 'Erreur prédiction aliment');
    }
    try {
      return ApiResult.success(
          PredictionAliment.fromJson(result.data as Map<String, dynamic>));
    } catch (e) {
      return ApiResult.error('Erreur de traitement: $e');
    }
  }

  /// GET /predict/aliment/future?aliment_type=...&months=...
  Future<ApiResult<PredictionAlimentFuture>> predictAlimentFuture({
    required String alimentType,
    int months = 3,
    String? categorie,
  }) async {
    var endpoint =
        '${AppConstants.predictAlimentFutureEndpoint}?aliment_type=${Uri.encodeComponent(alimentType)}&months=$months';
    if (categorie != null) {
      endpoint += '&categorie=${Uri.encodeComponent(categorie)}';
    }

    final result = await _api.get(endpoint);

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(result.error ?? 'Erreur prédiction future aliment');
    }
    try {
      return ApiResult.success(
          PredictionAlimentFuture.fromJson(result.data as Map<String, dynamic>));
    } catch (e) {
      return ApiResult.error('Erreur de traitement: $e');
    }
  }
}
