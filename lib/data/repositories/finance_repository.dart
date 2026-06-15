import '../models/finance_models.dart';
import '../services/api_service.dart';
import '../services/python_api_service.dart' hide ApiResult;
import '../../core/constants/app_constants.dart';

/// Repository finances
///
/// Couvre : synthèse (Spring), dépenses list + stats (Python)
class FinanceRepository {
  final ApiService _springApi;
  final PythonApiService _pythonApi;

  FinanceRepository({
    ApiService? springApi,
    PythonApiService? pythonApi,
  })  : _springApi = springApi ?? ApiService(),
        _pythonApi = pythonApi ?? PythonApiService();

  // ── Synthèse Spring Boot ──────────────────────────────────────────────────

  Future<ApiResult<SyntheseFinanciere>> getSynthese() async {
    final result = await _springApi.get(AppConstants.syntheseEndpoint);

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(result.error ?? 'Erreur synthèse financière');
    }
    try {
      return ApiResult.success(
          SyntheseFinanciere.fromJson(result.data as Map<String, dynamic>));
    } catch (e) {
      return ApiResult.error('Erreur de traitement: $e');
    }
  }

  // ── Dépenses Python ───────────────────────────────────────────────────────

  Future<ApiResult<List<Depense>>> getDepenses({
    int? typeDepenseId,
    String? dateDebut,
    String? dateFin,
  }) async {
    var endpoint = AppConstants.depensesEndpoint;
    final params = <String>[];
    if (typeDepenseId != null) params.add('type_depense_id=$typeDepenseId');
    if (dateDebut != null) params.add('date_debut=$dateDebut');
    if (dateFin != null) params.add('date_fin=$dateFin');
    if (params.isNotEmpty) endpoint += '?${params.join('&')}';

    final result = await _pythonApi.get(endpoint);

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(result.error ?? 'Erreur chargement dépenses');
    }
    try {
      final list = result.data as List;
      return ApiResult.success(list
          .map((j) => Depense.fromJson(j as Map<String, dynamic>))
          .toList());
    } catch (e) {
      return ApiResult.error('Erreur de traitement: $e');
    }
  }

  Future<ApiResult<DepenseSummary>> getDepensesSummary() async {
    final result =
        await _pythonApi.get(AppConstants.depensesStatsEndpoint);

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(result.error ?? 'Erreur stats dépenses');
    }
    try {
      return ApiResult.success(
          DepenseSummary.fromJson(result.data as Map<String, dynamic>));
    } catch (e) {
      return ApiResult.error('Erreur de traitement: $e');
    }
  }

  Future<ApiResult<List<TypeDepense>>> getTypeDepenses() async {
    final result = await _pythonApi.get(AppConstants.typeDepensesEndpoint);

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(result.error ?? 'Erreur types dépenses');
    }
    try {
      final list = result.data as List;
      return ApiResult.success(list
          .map((j) => TypeDepense.fromJson(j as Map<String, dynamic>))
          .toList());
    } catch (e) {
      return ApiResult.error('Erreur de traitement: $e');
    }
  }
}
