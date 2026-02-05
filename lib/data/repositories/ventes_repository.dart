import '../models/vente_models.dart';
import '../services/api_service.dart';
import '../../core/constants/app_constants.dart';

/// Repository des ventes
class VentesRepository {
  final ApiService _apiService;

  VentesRepository({ApiService? apiService})
    : _apiService = apiService ?? ApiService();

  /// Récupère la liste des types de vente
  Future<ApiResult<List<TypeVente>>> getTypeVentes() async {
    final result = await _apiService.get(AppConstants.typeVentesEndpoint);

    print('🏷️ [getTypeVentes] isSuccess: ${result.isSuccess}');
    print('🏷️ [getTypeVentes] Raw data: ${result.data}');
    print('🏷️ [getTypeVentes] Error: ${result.error}');

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(
        result.error ?? 'Erreur lors de la récupération des types de vente',
      );
    }

    try {
      if (result.data is List) {
        final typesList = result.data as List;
        print('🏷️ [getTypeVentes] typesList.length: ${typesList.length}');

        final types = typesList
            .map((json) => TypeVente.fromJson(json as Map<String, dynamic>))
            .toList();

        print(
          '🏷️ [getTypeVentes] Types parsés: ${types.length} → ${types.map((t) => t.nom)}',
        );
        return ApiResult.success(types);
      }
      print(
        '🏷️ [getTypeVentes] ⚠️ data n\'est pas une List, type: ${result.data.runtimeType}',
      );
      return ApiResult.error('Format de données invalide');
    } catch (e) {
      print('🏷️ [getTypeVentes] ❌ Exception: $e');
      return ApiResult.error('Erreur: $e');
    }
  }

  /// Récupère les animaux disponibles (non vendus)
  /// Récupère les animaux disponibles (vendu = false)
  Future<ApiResult<List<AnimalDisponible>>> getAnimauxDisponibles() async {
    final result = await _apiService.get(
      AppConstants.animauxDisponiblesEndpoint,
    );

    print('🐷 [getAnimauxDisponibles] isSuccess: ${result.isSuccess}');
    print('🐷 [getAnimauxDisponibles] Raw data: ${result.data}');
    print('🐷 [getAnimauxDisponibles] Error: ${result.error}');

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(
        result.error ?? 'Erreur lors de la récupération des animaux',
      );
    }

    try {
      if (result.data is List) {
        final animauxList = result.data as List;
        print(
          '🐷 [getAnimauxDisponibles] animauxList.length: ${animauxList.length}',
        );

        final animaux = animauxList
            .map(
              (json) => AnimalDisponible.fromJson(json as Map<String, dynamic>),
            )
            .where((animal) => animal.vendu == false)
            .toList();

        print(
          '🐷 [getAnimauxDisponibles] Après filtre vendu=false: ${animaux.length}',
        );
        print(
          '🐷 [getAnimauxDisponibles] Animaux: ${animaux.map((a) => '${a.codeAnimal} vendu=${a.vendu}')}',
        );
        return ApiResult.success(animaux);
      }
      print(
        '🐷 [getAnimauxDisponibles] ⚠️ data n\'est pas une List, type: ${result.data.runtimeType}',
      );
      return ApiResult.error('Format de données invalide');
    } catch (e) {
      print('🐷 [getAnimauxDisponibles]  Exception: $e');
      return ApiResult.error('Erreurs: $e');
    }
  }

  /// Crée une nouvelle vente
  Future<ApiResult<Vente>> createVente(VenteCreate vente) async {
    final result = await _apiService.post(
      AppConstants.createVenteEndpoint,
      body: vente.toJson(),
    );

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(
        result.error ?? 'Erreur lors de la création de la vente',
      );
    }

    try {
      final createdVente = Vente.fromJson(result.data as Map<String, dynamic>);
      return ApiResult.success(createdVente);
    } catch (e) {
      return ApiResult.error('Erreur: $e');
    }
  }
}
