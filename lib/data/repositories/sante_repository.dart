import '../models/sante_models.dart';
import '../services/api_service.dart';
import '../../core/constants/app_constants.dart';

/// Repository santé des animaux
///
/// Couvre : pesées, soins, bilan santé
class SanteRepository {
  final ApiService _apiService;

  SanteRepository({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  // ── Pesées ────────────────────────────────────────────────────────────────

  /// Liste des pesées d'un animal (GET /api/pesees/animal/{animalId})
  Future<ApiResult<List<Pesee>>> getPeseesByAnimal(int animalId) async {
    final result = await _apiService
        .get('${AppConstants.peseesEndpoint}/animal/$animalId');

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(result.error ?? 'Erreur pesées');
    }
    try {
      final list = result.data as List;
      return ApiResult.success(
          list.map((j) => Pesee.fromJson(j as Map<String, dynamic>)).toList());
    } catch (e) {
      return ApiResult.error('Erreur de traitement: $e');
    }
  }

  /// Crée une pesée (POST /api/pesees)
  Future<ApiResult<Pesee>> createPesee(PeseeCreate data) async {
    final result = await _apiService.post(AppConstants.peseesEndpoint,
        body: data.toJson());

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(result.error ?? 'Erreur création pesée');
    }
    try {
      return ApiResult.success(
          Pesee.fromJson(result.data as Map<String, dynamic>));
    } catch (e) {
      return ApiResult.error('Erreur de traitement: $e');
    }
  }

  // ── Soins ─────────────────────────────────────────────────────────────────

  /// Liste des soins d'un animal (GET /api/soins/animal/{code})
  Future<ApiResult<List<SoinAnimal>>> getSoinsByAnimal(
      String codeAnimal) async {
    final result = await _apiService
        .get('${AppConstants.soinsEndpoint}/animal/$codeAnimal');

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(result.error ?? 'Erreur soins animal');
    }
    try {
      final list = result.data as List;
      return ApiResult.success(list
          .map((j) => SoinAnimal.fromJson(j as Map<String, dynamic>))
          .toList());
    } catch (e) {
      return ApiResult.error('Erreur de traitement: $e');
    }
  }

  /// Tous les soins (GET /api/soins)
  Future<ApiResult<List<SoinAnimal>>> getAllSoins() async {
    final result = await _apiService.get(AppConstants.soinsEndpoint);

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(result.error ?? 'Erreur soins');
    }
    try {
      final list = result.data as List;
      return ApiResult.success(list
          .map((j) => SoinAnimal.fromJson(j as Map<String, dynamic>))
          .toList());
    } catch (e) {
      return ApiResult.error('Erreur de traitement: $e');
    }
  }

  /// Crée un soin (POST /api/soins)
  Future<ApiResult<SoinAnimal>> createSoin(SoinCreate data) async {
    final result = await _apiService.post(AppConstants.soinsEndpoint,
        body: data.toJson());

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(result.error ?? 'Erreur création soin');
    }
    try {
      return ApiResult.success(
          SoinAnimal.fromJson(result.data as Map<String, dynamic>));
    } catch (e) {
      return ApiResult.error('Erreur de traitement: $e');
    }
  }

  // ── Bilan santé ───────────────────────────────────────────────────────────

  /// Bilan sanitaire complet d'un animal (GET /api/animaux/{id}/bilan-sante)
  Future<ApiResult<BilanSante>> getBilanSante(int animalId) async {
    final result = await _apiService
        .get('${AppConstants.animauxEndpoint}/$animalId/bilan-sante');

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(result.error ?? 'Erreur bilan santé');
    }
    try {
      return ApiResult.success(
          BilanSante.fromJson(result.data as Map<String, dynamic>));
    } catch (e) {
      return ApiResult.error('Erreur de traitement: $e');
    }
  }
}
