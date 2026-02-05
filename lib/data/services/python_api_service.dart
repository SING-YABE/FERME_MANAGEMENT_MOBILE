import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../core/constants/app_constants.dart';

/// Résultat API
class ApiResult<T> {
  final T? data;
  final String? error;
  final bool isSuccess;

  ApiResult.success(this.data)
      : error = null,
        isSuccess = true;

  ApiResult.error(this.error)
      : data = null,
        isSuccess = false;
}

/// Service API Python (pour les dépenses)
class PythonApiService {
  final http.Client _client;
  final String baseUrl;

  PythonApiService({
    http.Client? client,
    this.baseUrl = AppConstants.pythonBaseUrl,
  }) : _client = client ?? http.Client();

  /// Headers par défaut
  Map<String, String> _getHeaders() {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
  }

  /// GET request
  Future<ApiResult<dynamic>> get(String endpoint) async {
    try {
      final url = '$baseUrl$endpoint';
      final headers = _getHeaders();

      final response = await _client
          .get(
        Uri.parse(url),
        headers: headers,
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

  /// POST request
  Future<ApiResult<dynamic>> post(
      String endpoint, {
        Map<String, dynamic>? body,
      }) async {
    try {
      final url = '$baseUrl$endpoint';
      final headers = _getHeaders();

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

  /// Traite la réponse HTTP
  ApiResult<dynamic> _handleResponse(http.Response response) {
    try {
      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (response.body.isEmpty) {
          return ApiResult.success({});
        }

        final data = jsonDecode(response.body);
        return ApiResult.success(data);
      } else if (response.statusCode == 422) {
        // Validation error
        try {
          final data = jsonDecode(response.body);
          final detail = data['detail'];
          if (detail is List && detail.isNotEmpty) {
            return ApiResult.error('Erreur de validation: ${detail[0]['msg']}');
          }
          return ApiResult.error('Erreur de validation des données');
        } catch (_) {
          return ApiResult.error('Erreur de validation');
        }
      } else {
        try {
          final data = jsonDecode(response.body);
          return ApiResult.error(
            data['detail'] as String? ?? 'Erreur ${response.statusCode}',
          );
        } catch (_) {
          return ApiResult.error('Erreur ${response.statusCode}');
        }
      }
    } catch (e) {
      return ApiResult.error('Erreur lors du traitement de la réponse: $e');
    }
  }

  void dispose() {
    _client.close();
  }
}