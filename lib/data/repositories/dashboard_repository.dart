import '../models/dashboard_models.dart';
import '../services/api_service.dart';
import '../../core/constants/app_constants.dart';

/// Repository du Dashboard
///
/// Gère la récupération des données du tableau de bord
class DashboardRepository {
  final ApiService _apiService;

  DashboardRepository({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  /// Récupère les statistiques de reproduction
  ///
  /// Returns [ApiResult<ReproductionStats>] avec les données ou une erreur
  Future<ApiResult<ReproductionStats>> getReproductionStats() async {
    final result = await _apiService.get(
      AppConstants.reproductionStatsEndpoint,
    );

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(
        result.error ?? 'Erreur lors de la récupération des statistiques',
      );
    }

    try {
      final stats = ReproductionStats.fromJson(result.data!);
      return ApiResult.success(stats);
    } catch (e) {
      return ApiResult.error('Erreur lors du traitement des données: $e');
    }
  }
}