import '../models/alimentation_models.dart';
import '../services/api_service.dart';
import '../../core/constants/app_constants.dart';

/// Repository alimentation
///
/// Couvre : enregistrement rations, ingrédients, ration de référence, calcul coût
class AlimentationRepository {
  final ApiService _apiService;

  AlimentationRepository({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  // ── Alimentations ─────────────────────────────────────────────────────────

  Future<ApiResult<List<Alimentation>>> getAlimentations() async {
    final result = await _apiService.get(AppConstants.alimentationsEndpoint);

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(result.error ?? 'Erreur chargement alimentations');
    }
    try {
      final list = result.data as List;
      return ApiResult.success(list
          .map((j) => Alimentation.fromJson(j as Map<String, dynamic>))
          .toList());
    } catch (e) {
      return ApiResult.error('Erreur de traitement: $e');
    }
  }

  Future<ApiResult<Alimentation>> createAlimentation(
      AlimentationCreate data) async {
    final result = await _apiService.post(AppConstants.alimentationsEndpoint,
        body: data.toJson());

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(
          result.error ?? 'Erreur création alimentation');
    }
    try {
      return ApiResult.success(
          Alimentation.fromJson(result.data as Map<String, dynamic>));
    } catch (e) {
      return ApiResult.error('Erreur de traitement: $e');
    }
  }

  // ── Ingrédients ───────────────────────────────────────────────────────────

  Future<ApiResult<List<Ingredient>>> getIngredients() async {
    final result = await _apiService.get(AppConstants.ingredientsEndpoint);

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(result.error ?? 'Erreur ingrédients');
    }
    try {
      final list = result.data as List;
      return ApiResult.success(list
          .map((j) => Ingredient.fromJson(j as Map<String, dynamic>))
          .toList());
    } catch (e) {
      return ApiResult.error('Erreur de traitement: $e');
    }
  }

  // ── Ration de référence ───────────────────────────────────────────────────

  /// Mapping libellé affiché → valeur enum backend
  static const Map<String, String> _stadeEnumMap = {
    'Porcelet': 'PORCELET_SEVRAGE',
    'Croissance': 'CROISSANCE',
    'Finition': 'FINITION',
    'Truie gestante': 'TRUIE_GESTANTE',
    'Truie allaitante': 'TRUIE_ALLAITANTE',
    'Truie vide': 'TRUIE_VIDE',
    'Verrat': 'VERRAT',
  };

  /// GET /api/alimentations/ration-reference?stade=TRUIE_GESTANTE
  Future<ApiResult<RationReference>> getRationReference(
      String stadeLibelle) async {
    // Convertir le libellé en valeur enum (ex: "Truie gestante" → "TRUIE_GESTANTE")
    final stadeEnum = _stadeEnumMap[stadeLibelle] ?? stadeLibelle.toUpperCase();
    final endpoint =
        '${AppConstants.rationReferenceEndpoint}?stade=${Uri.encodeComponent(stadeEnum)}';
    final result = await _apiService.get(endpoint);

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(
          result.error ?? 'Erreur ration de référence');
    }
    try {
      return ApiResult.success(
          RationReference.fromJson(result.data as Map<String, dynamic>));
    } catch (e) {
      return ApiResult.error('Erreur de traitement: $e');
    }
  }

  // ── Calcul coût ration ────────────────────────────────────────────────────

  /// POST /api/alimentations/calculer-cout
  Future<ApiResult<CoutRation>> calculerCout(
      List<IngredientAlimentation> ingredients) async {
    final body = {
      'ingredients': ingredients.map((i) => i.toJson()).toList(),
    };
    final result =
        await _apiService.post(AppConstants.calculerCoutRationEndpoint, body: body);

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(result.error ?? 'Erreur calcul coût');
    }
    try {
      return ApiResult.success(
          CoutRation.fromJson(result.data as Map<String, dynamic>));
    } catch (e) {
      return ApiResult.error('Erreur de traitement: $e');
    }
  }
}
