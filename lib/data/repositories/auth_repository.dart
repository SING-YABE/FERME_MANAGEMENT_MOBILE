import 'dart:convert';
import '../models/auth_models.dart';
import '../services/api_service.dart';
import '../services/secure_storage_service.dart';
import '../../core/constants/app_constants.dart';

/// Repository d'authentification.
///
/// Login en deux étapes :
///   1. POST /login   → obtient le token JWT
///   2. GET  /api/me  → récupère le profil complet avec permissions effectives
class AuthRepository {
  final ApiService _apiService;
  final SecureStorageService _storageService;

  AuthRepository({
    ApiService? apiService,
    SecureStorageService? storageService,
  })  : _apiService = apiService ?? ApiService(),
        _storageService = storageService ?? SecureStorageService();

  // ─── Login ───────────────────────────────────────────────────────────────

  Future<ApiResult<UserProfile>> login(LoginRequest request) async {
    // Étape 1 : authentification → récupère le token
    final loginResult = await _apiService.post(
      AppConstants.loginEndpoint,
      body: request.toJson(),
      includeAuth: false,
    );

    if (!loginResult.isSuccess || loginResult.data == null) {
      return ApiResult.error(loginResult.error ?? AppConstants.loginErrorMessage);
    }

    late String token;
    try {
      final loginResponse = LoginResponse.fromJson(
        Map<String, dynamic>.from(loginResult.data as Map),
      );
      token = loginResponse.token;
    } catch (e) {
      return ApiResult.error('Erreur de parsing login: $e');
    }

    // Étape 2 : profil complet avec permissions
    final profileResult = await _apiService.getWithToken(
      AppConstants.meEndpoint,
      token: token,
    );

    if (!profileResult.isSuccess || profileResult.data == null) {
      return ApiResult.error('Impossible de charger le profil utilisateur');
    }

    try {
      final profile = UserProfile.fromJson(
        Map<String, dynamic>.from(profileResult.data as Map),
      );
      await _storageService.saveSession(AuthSession(token: token, profile: profile));
      return ApiResult.success(profile);
    } catch (e) {
      return ApiResult.error('Erreur de parsing profil: $e');
    }
  }

  // ─── Rafraîchir le profil ─────────────────────────────────────────────────

  Future<ApiResult<UserProfile>> refreshProfile() async {
    final result = await _apiService.get(AppConstants.meEndpoint);
    if (!result.isSuccess || result.data == null) {
      return ApiResult.error('Impossible de rafraîchir le profil');
    }
    try {
      final profile = UserProfile.fromJson(
        Map<String, dynamic>.from(result.data as Map),
      );
      final session = await _storageService.getSession();
      if (session != null) {
        await _storageService.saveSession(
          AuthSession(token: session.token, profile: profile),
        );
      }
      return ApiResult.success(profile);
    } catch (e) {
      return ApiResult.error('Erreur parsing profil: $e');
    }
  }

  // ─── Session ─────────────────────────────────────────────────────────────

  Future<void> logout() async => _storageService.clearSession();

  Future<bool> isLoggedIn() async {
    final token = await _storageService.getToken();
    if (token == null || token.isEmpty) return false;
    return !_isTokenExpired(token);
  }

  /// Décode le JWT et vérifie si le champ `exp` est dépassé.
  bool _isTokenExpired(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return true;
      // Le payload JWT est en base64url — on ajoute le padding si nécessaire
      final payload = parts[1];
      final padded = payload.padRight((payload.length + 3) ~/ 4 * 4, '=');
      final decoded = utf8.decode(base64Url.decode(padded));
      final Map<String, dynamic> data = jsonDecode(decoded);
      final exp = data['exp'];
      if (exp == null) return false;
      // `exp` est en secondes Unix
      return DateTime.fromMillisecondsSinceEpoch(exp * 1000).isBefore(DateTime.now());
    } catch (_) {
      return true; // Token malformé → expiré
    }
  }

  Future<UserProfile?> getCurrentProfile() async => _storageService.getProfile();

  Future<String?> getToken() async => _storageService.getToken();
}
