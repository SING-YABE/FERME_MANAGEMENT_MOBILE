import '../models/animal_models.dart';
import '../services/api_service.dart';
import '../../core/constants/app_constants.dart';

/// Repository des animaux
///
/// Entrées : identifiants, filtres
/// Sorties : [Animal], [AnimalCountByType], [TypeAnimal]
class AnimauxRepository {
  final ApiService _apiService;

  AnimauxRepository({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  // ── Lecture ────────────────────────────────────────────────────────────────

  /// Liste complète des animaux (optionnellement filtrés)
  Future<ApiResult<List<Animal>>> getAnimaux() async {
    final result = await _apiService.get(AppConstants.animauxEndpoint);

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(
          result.error ?? 'Erreur lors de la récupération des animaux');
    }
    try {
      final list = result.data as List;
      return ApiResult.success(
          list.map((j) => Animal.fromJson(j as Map<String, dynamic>)).toList());
    } catch (e) {
      return ApiResult.error('Erreur de traitement: $e');
    }
  }

  /// Détail d'un animal par son id (GET /api/animaux/{id})
  Future<ApiResult<Animal>> getAnimalById(int id) async {
    final result =
        await _apiService.get('${AppConstants.animauxEndpoint}/$id');

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(
          result.error ?? 'Animal introuvable');
    }
    try {
      return ApiResult.success(
          Animal.fromJson(result.data as Map<String, dynamic>));
    } catch (e) {
      return ApiResult.error('Erreur de traitement: $e');
    }
  }

  /// Effectif par type d'animal (GET /api/animaux/count-by-type)
  Future<ApiResult<List<AnimalCountByType>>> getCountByType() async {
    final result =
        await _apiService.get(AppConstants.animauxCountByTypeEndpoint);

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(
          result.error ?? 'Erreur comptage par type');
    }
    try {
      final list = result.data as List;
      return ApiResult.success(list
          .map((j) =>
              AnimalCountByType.fromJson(j as Map<String, dynamic>))
          .toList());
    } catch (e) {
      return ApiResult.error('Erreur de traitement: $e');
    }
  }

  /// Bilan sanitaire d'un animal (GET /api/animaux/{id}/bilan-sante)
  Future<ApiResult<Map<String, dynamic>>> getBilanSante(int animalId) async {
    final result = await _apiService
        .get('${AppConstants.animauxEndpoint}/$animalId/bilan-sante');

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(
          result.error ?? 'Erreur bilan santé');
    }
    return ApiResult.success(result.data as Map<String, dynamic>);
  }

  // ── Écriture ───────────────────────────────────────────────────────────────

  /// Crée un nouvel animal (POST /api/animaux)
  Future<ApiResult<Animal>> createAnimal(AnimalCreate data) async {
    final result = await _apiService.post(AppConstants.animauxEndpoint,
        body: data.toJson());

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(
          result.error ?? 'Erreur création animal');
    }
    try {
      return ApiResult.success(
          Animal.fromJson(result.data as Map<String, dynamic>));
    } catch (e) {
      return ApiResult.error('Erreur de traitement: $e');
    }
  }

  /// Met à jour un animal (PUT /api/animaux/{id})
  Future<ApiResult<Animal>> updateAnimal(
      int id, Map<String, dynamic> data) async {
    final result = await _apiService.put(
        '${AppConstants.animauxEndpoint}/$id',
        body: data);

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(
          result.error ?? 'Erreur mise à jour animal');
    }
    try {
      return ApiResult.success(
          Animal.fromJson(result.data as Map<String, dynamic>));
    } catch (e) {
      return ApiResult.error('Erreur de traitement: $e');
    }
  }

  // ── Référentiel ────────────────────────────────────────────────────────────

  /// Liste des types d'animaux (GET /api/type-animaux)
  Future<ApiResult<List<TypeAnimal>>> getTypeAnimaux() async {
    final result =
        await _apiService.get(AppConstants.typeAnimauxEndpoint);

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(
          result.error ?? 'Erreur types animaux');
    }
    try {
      final list = result.data as List;
      return ApiResult.success(list
          .map((j) => TypeAnimal.fromJson(j as Map<String, dynamic>))
          .toList());
    } catch (e) {
      return ApiResult.error('Erreur de traitement: $e');
    }
  }
}
