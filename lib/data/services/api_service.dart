import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../core/constants/app_constants.dart';
import 'secure_storage_service.dart';

/// Classe de résultat pour gérer les succès et erreurs
class ApiResult<T> {
  final T? data;
  final String? error;
  final bool isSuccess;

  ApiResult.success(this.data) : error = null, isSuccess = true;

  ApiResult.error(this.error) : data = null, isSuccess = false;
}

/// Service API
///
/// Gère toutes les communications HTTP avec le backend
/// Centralise la gestion des headers, tokens et erreurs
class ApiService {
  final http.Client _client;
  final SecureStorageService _storageService;

  final String baseUrl;

  ApiService({
    http.Client? client,
    SecureStorageService? storageService,
    this.baseUrl = AppConstants.baseUrl,
  }) : _client = client ?? http.Client(),
       _storageService = storageService ?? SecureStorageService();

  /// Obtient l'URL complète de l'API
  String _getApiUrl(String endpoint) {
    return '$baseUrl${AppConstants.apiPath}$endpoint';
  }

  /// Construit les headers par défaut avec le token si disponible
  Future<Map<String, String>> _getHeaders({bool includeAuth = true}) async {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (includeAuth) {
      final token = await _storageService.getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  /// Effectue une requête POST
  ///
  /// [endpoint] - Point de terminaison de l'API
  /// [body] - Corps de la requête
  /// [includeAuth] - Inclure le token d'authentification
  Future<ApiResult<dynamic>> post(
    String endpoint, {
    Map<String, dynamic>? body,
    bool includeAuth = true,
  }) async {
    try {
      final url = endpoint.startsWith('http') ? endpoint : _getApiUrl(endpoint);
      final headers = await _getHeaders(includeAuth: includeAuth);

      final response = await _client
          .post(
            Uri.parse(url),
            headers: headers,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(AppConstants.apiTimeout);

      return _handleResponse(response);
    } on SocketException {
      return ApiResult.error(AppConstants.networkErrorMessage);
    } on http.ClientException {
      return ApiResult.error(AppConstants.networkErrorMessage);
    } catch (e) {
      return ApiResult.error('${AppConstants.unknownErrorMessage}: $e');
    }
  }

  /// Effectue une requête GET
  ///
  /// [endpoint] - Point de terminaison de l'API
  /// [includeAuth] - Inclure le token d'authentification
  Future<ApiResult<dynamic>> get(
    String endpoint, {
    bool includeAuth = true,
  }) async {
    try {
      final url = endpoint.startsWith('http') ? endpoint : _getApiUrl(endpoint);
      final headers = await _getHeaders(includeAuth: includeAuth);

      final response = await _client
          .get(Uri.parse(url), headers: headers)
          .timeout(AppConstants.apiTimeout);

      return _handleResponse(response);
    } on SocketException {
      return ApiResult.error(AppConstants.networkErrorMessage);
    } on http.ClientException {
      return ApiResult.error(AppConstants.networkErrorMessage);
    } catch (e) {
      return ApiResult.error('${AppConstants.unknownErrorMessage}: $e');
    }
  }

  /// Traite la réponse HTTP
  /// Traite la réponse HTTP
  ApiResult<dynamic> _handleResponse(http.Response response) {
    try {
      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (response.body.isEmpty) {
          return ApiResult.success({});
        }

        // 👈 plus de cast forcé, on garde tel quel (List ou Map)
        final data = jsonDecode(response.body);
        return ApiResult.success(data);
      } else if (response.statusCode == 401) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return ApiResult.error(
          data['error'] as String? ?? AppConstants.loginErrorMessage,
        );
      } else {
        try {
          final data = jsonDecode(response.body) as Map<String, dynamic>;
          return ApiResult.error(
            data['error'] as String? ?? 'Erreur ${response.statusCode}',
          );
        } catch (_) {
          return ApiResult.error('Erreur ${response.statusCode}');
        }
      }
    } catch (e) {
      return ApiResult.error('Erreur lors du traitement de la réponse: $e');
    }
  }

  Future<ApiResult<dynamic>> getPython(
    String endpoint, {
    bool includeAuth = false,
  }) async {
    try {
      final url = '${AppConstants.pythonBaseUrl}$endpoint';
      final headers = await _getHeaders(includeAuth: includeAuth);

      final response = await _client
          .get(Uri.parse(url), headers: headers)
          .timeout(AppConstants.apiTimeout);

      return _handleResponse(response);
    } catch (e) {
      return ApiResult.error('${AppConstants.unknownErrorMessage}: $e');
    }
  }

  /// Ferme le client HTTP
  void dispose() {
    _client.close();
  }
}
