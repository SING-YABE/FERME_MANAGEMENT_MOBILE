/// Résultat générique pour toutes les requêtes API
///
/// Utilisé par ApiService et PythonApiService
class ApiResult<T> {
  final T? data;
  final String? error;
  final bool isSuccess;

  ApiResult.success(this.data) : error = null, isSuccess = true;
  ApiResult.error(this.error) : data = null, isSuccess = false;
}
