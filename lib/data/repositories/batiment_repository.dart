import '../models/batiment_models.dart';
import '../services/api_service.dart';
import '../../core/constants/app_constants.dart';

/// Repository des bâtiments et boxes
///
/// Entrées : DTOs
/// Sorties : [Batiment], [Box]
class BatimentRepository {
  final ApiService _apiService;

  BatimentRepository({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  // ── Bâtiments ─────────────────────────────────────────────────────────────

  Future<ApiResult<List<Batiment>>> getBatiments() async {
    final result = await _apiService.get(AppConstants.batimentsEndpoint);
    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(result.error ?? 'Erreur chargement bâtiments');
    }
    try {
      final list = result.data as List;
      return ApiResult.success(
          list.map((j) => Batiment.fromJson(j as Map<String, dynamic>)).toList());
    } catch (e) {
      return ApiResult.error('Erreur traitement: $e');
    }
  }

  Future<ApiResult<Batiment>> createBatiment(Batiment batiment) async {
    final result = await _apiService.post(
      AppConstants.batimentsEndpoint,
      body: batiment.toJson(),
    );
    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(result.error ?? 'Erreur création bâtiment');
    }
    try {
      return ApiResult.success(
          Batiment.fromJson(result.data as Map<String, dynamic>));
    } catch (e) {
      return ApiResult.error('Erreur traitement: $e');
    }
  }

  Future<ApiResult<Batiment>> updateBatiment(int id, Batiment batiment) async {
    final result = await _apiService.put(
      '${AppConstants.batimentsEndpoint}/$id',
      body: batiment.toJson(),
    );
    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(result.error ?? 'Erreur mise à jour bâtiment');
    }
    try {
      return ApiResult.success(
          Batiment.fromJson(result.data as Map<String, dynamic>));
    } catch (e) {
      return ApiResult.error('Erreur traitement: $e');
    }
  }

  Future<ApiResult<void>> deleteBatiment(int id) async {
    final result = await _apiService.delete(
        '${AppConstants.batimentsEndpoint}/$id');
    if (!result.isSuccess) {
      return ApiResult.error(result.error ?? 'Erreur suppression bâtiment');
    }
    return ApiResult.success(null);
  }

  // ── Boxes ──────────────────────────────────────────────────────────────────

  Future<ApiResult<List<Box>>> getBoxes() async {
    final result = await _apiService.get(AppConstants.boxesEndpoint);
    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(result.error ?? 'Erreur chargement boxes');
    }
    try {
      final list = result.data as List;
      return ApiResult.success(
          list.map((j) => Box.fromJson(j as Map<String, dynamic>)).toList());
    } catch (e) {
      return ApiResult.error('Erreur traitement: $e');
    }
  }

  Future<ApiResult<List<Box>>> getBoxesByBatiment(int batimentId) async {
    final result = await _apiService.get(
        '${AppConstants.boxesEndpoint}/batiment/$batimentId');
    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(result.error ?? 'Erreur chargement boxes');
    }
    try {
      final list = result.data as List;
      return ApiResult.success(
          list.map((j) => Box.fromJson(j as Map<String, dynamic>)).toList());
    } catch (e) {
      return ApiResult.error('Erreur traitement: $e');
    }
  }

  Future<ApiResult<Box>> createBox(int numero, int capaciteMax, int batimentId) async {
    final result = await _apiService.post(
      AppConstants.boxesEndpoint,
      body: {
        'numero': numero,
        'capaciteMax': capaciteMax,
        'batimentId': batimentId,
      },
    );
    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(result.error ?? 'Erreur création box');
    }
    try {
      return ApiResult.success(
          Box.fromJson(result.data as Map<String, dynamic>));
    } catch (e) {
      return ApiResult.error('Erreur traitement: $e');
    }
  }

  Future<ApiResult<void>> deleteBox(int id) async {
    final result = await _apiService.delete(
        '${AppConstants.boxesEndpoint}/$id');
    if (!result.isSuccess) {
      return ApiResult.error(result.error ?? 'Erreur suppression box');
    }
    return ApiResult.success(null);
  }
}
