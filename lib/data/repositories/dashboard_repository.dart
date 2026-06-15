import '../models/dashboard_models.dart';
import '../models/animal_models.dart';
import '../services/api_service.dart';
import '../services/python_api_service.dart' hide ApiResult;
import '../../core/constants/app_constants.dart';

/// Repository du Dashboard
///
/// Agrège : stats reproduction, effectif par type, synthèse financière, KPIs Python
class DashboardRepository {
  final ApiService _springApi;
  final PythonApiService _pythonApi;

  DashboardRepository({ApiService? springApi, PythonApiService? pythonApi})
      : _springApi = springApi ?? ApiService(),
        _pythonApi = pythonApi ?? PythonApiService();

  Future<ApiResult<ReproductionStats>> getReproductionStats() async {
    final result =
        await _springApi.get(AppConstants.reproductionStatsEndpoint);
    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(
          result.error ?? 'Erreur statistiques reproduction');
    }
    try {
      return ApiResult.success(
          ReproductionStats.fromJson(result.data! as Map<String, dynamic>));
    } catch (e) {
      return ApiResult.error('Erreur traitement: $e');
    }
  }

  /// Effectif par type d'animal (GET /api/animaux/count-by-type)
  Future<ApiResult<List<AnimalCountByType>>> getCountByType() async {
    final result =
        await _springApi.get(AppConstants.animauxCountByTypeEndpoint);
    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(result.error ?? 'Erreur comptage animaux');
    }
    try {
      final list = result.data as List;
      return ApiResult.success(list
          .map((j) =>
              AnimalCountByType.fromJson(j as Map<String, dynamic>))
          .toList());
    } catch (e) {
      return ApiResult.error('Erreur traitement: $e');
    }
  }

  /// KPIs bruts (GET /kpi/raw — Python)
  Future<ApiResult<Map<String, dynamic>>> getKpiRaw() async {
    final result = await _pythonApi.get(AppConstants.kpiRawEndpoint);
    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(result.error ?? 'Erreur KPIs');
    }
    return ApiResult.success(result.data as Map<String, dynamic>);
  }
}
