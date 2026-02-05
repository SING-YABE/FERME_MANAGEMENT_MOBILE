import '../models/depense_models.dart';
import '../services/python_api_service.dart';
import '../../core/constants/app_constants.dart';

/// Repository des dépenses
class DepensesRepository {
  final PythonApiService _apiService;

  DepensesRepository({PythonApiService? apiService})
    : _apiService = apiService ?? PythonApiService();

  /// Récupère la liste des types de dépenses
  Future<ApiResult<List<TypeDepense>>> getTypeDepenses() async {
    final result = await _apiService.get(AppConstants.typeDepensesEndpoint);

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(
        result.error ?? 'Erreur lors de la récupération des types de dépenses',
      );
    }

    try {
      if (result.data is List) {
        final typesList = result.data as List;
        final types = typesList
            .map((json) => TypeDepense.fromJson(json as Map<String, dynamic>))
            .toList();
        return ApiResult.success(types);
      }
      return ApiResult.error('Format de données invalide');
    } catch (e) {
      return ApiResult.error('Erreur lors du traitement: $e');
    }
  }

  /// Crée une nouvelle dépense
  Future<ApiResult<Depense>> createDepense(DepenseCreate depense) async {
    final result = await _apiService.post(
      AppConstants.createDepenseEndpoint,
      body: depense.toJson(),
    );

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(
        result.error ?? 'Erreur lors de la création de la dépense',
      );
    }

    try {
      final createdDepense = Depense.fromJson(
        result.data as Map<String, dynamic>,
      );
      return ApiResult.success(createdDepense);
    } catch (e) {
      return ApiResult.error('Erreur lors du traitement: $e');
    }
  }
}
