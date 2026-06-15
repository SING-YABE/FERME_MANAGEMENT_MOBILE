import '../models/reproduction_models.dart';
import '../models/dashboard_models.dart';
import '../services/api_service.dart';
import '../../core/constants/app_constants.dart';

/// Repository des reproductions
///
/// Entrées : données saillies, identifiants
/// Sorties : [Reproduction], [AlerteMiseBas], [ReproductionStats]
class ReproductionsRepository {
  final ApiService _apiService;

  ReproductionsRepository({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  // ── Lecture ────────────────────────────────────────────────────────────────

  Future<ApiResult<List<Reproduction>>> getReproductions() async {
    final result =
        await _apiService.get(AppConstants.reproductionsEndpoint);

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(
          result.error ?? 'Erreur chargement reproductions');
    }
    try {
      final list = result.data as List;
      return ApiResult.success(list
          .map((j) => Reproduction.fromJson(j as Map<String, dynamic>))
          .toList());
    } catch (e) {
      return ApiResult.error('Erreur de traitement: $e');
    }
  }

  Future<ApiResult<Reproduction>> getReproductionById(int id) async {
    final result =
        await _apiService.get('${AppConstants.reproductionsEndpoint}/$id');

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(result.error ?? 'Reproduction introuvable');
    }
    try {
      return ApiResult.success(
          Reproduction.fromJson(result.data as Map<String, dynamic>));
    } catch (e) {
      return ApiResult.error('Erreur de traitement: $e');
    }
  }

  Future<ApiResult<ReproductionStats>> getStats() async {
    final result =
        await _apiService.get(AppConstants.reproductionStatsEndpoint);

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(result.error ?? 'Erreur stats reproduction');
    }
    try {
      return ApiResult.success(
          ReproductionStats.fromJson(result.data as Map<String, dynamic>));
    } catch (e) {
      return ApiResult.error('Erreur de traitement: $e');
    }
  }

  Future<ApiResult<List<AlerteMiseBas>>> getAlertes() async {
    final result =
        await _apiService.get(AppConstants.reproductionAlertesEndpoint);

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(result.error ?? 'Erreur alertes mise-bas');
    }
    try {
      final list = result.data as List;
      return ApiResult.success(list
          .map((j) => AlerteMiseBas.fromJson(j as Map<String, dynamic>))
          .toList());
    } catch (e) {
      return ApiResult.error('Erreur de traitement: $e');
    }
  }

  // ── Écriture ───────────────────────────────────────────────────────────────

  Future<ApiResult<Reproduction>> createReproduction(
      ReproductionCreate data) async {
    final result = await _apiService.post(
        AppConstants.reproductionsEndpoint,
        body: data.toJson());

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(
          result.error ?? 'Erreur création reproduction');
    }
    try {
      return ApiResult.success(
          Reproduction.fromJson(result.data as Map<String, dynamic>));
    } catch (e) {
      return ApiResult.error('Erreur de traitement: $e');
    }
  }

  Future<ApiResult<Reproduction>> updateReproduction(
      int id, Map<String, dynamic> data) async {
    final result = await _apiService.put(
        '${AppConstants.reproductionsEndpoint}/$id',
        body: data);

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(
          result.error ?? 'Erreur mise à jour reproduction');
    }
    try {
      return ApiResult.success(
          Reproduction.fromJson(result.data as Map<String, dynamic>));
    } catch (e) {
      return ApiResult.error('Erreur de traitement: $e');
    }
  }
}
