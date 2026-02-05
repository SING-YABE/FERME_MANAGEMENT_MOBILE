import '../models/auth_models.dart';
import '../services/api_service.dart';
import '../services/secure_storage_service.dart';
import '../../core/constants/app_constants.dart';

/// Repository d'authentification
///
/// Couche d'abstraction entre l'API et l'application
/// Gère la logique métier liée à l'authentification
class AuthRepository {
  final ApiService _apiService;
  final SecureStorageService _storageService;

  AuthRepository({
    ApiService? apiService,
    SecureStorageService? storageService,
  })  : _apiService = apiService ?? ApiService(),
        _storageService = storageService ?? SecureStorageService();

  /// Connecte l'utilisateur
  ///
  /// Envoie les identifiants au serveur et stocke le token en cas de succès
  ///
  /// Returns [ApiResult<AuthUser>] avec l'utilisateur connecté ou une erreur
  Future<ApiResult<AuthUser>> login(LoginRequest request) async {
    // Appel API
    final result = await _apiService.post(
      AppConstants.loginEndpoint,
      body: request.toJson(),
      includeAuth: false,
    );

    if (!result.isSuccess || result.data == null) {
      return ApiResult.error(result.error ?? AppConstants.loginErrorMessage);
    }

    try {
      // Parse la réponse
      final loginResponse = LoginResponse.fromJson(result.data!);

      // Stocke les données utilisateur
      await _storageService.saveUserData(loginResponse);

      // Retourne l'utilisateur
      final user = AuthUser(
        username: loginResponse.username,
        role: loginResponse.role,
      );

      return ApiResult.success(user);
    } catch (e) {
      return ApiResult.error('Erreur lors du traitement de la réponse: $e');
    }
  }

  /// Déconnecte l'utilisateur
  ///
  /// Supprime le token et les données utilisateur du stockage
  Future<void> logout() async {
    await _storageService.clearUserData();
  }

  /// Vérifie si l'utilisateur est connecté
  ///
  /// Returns true si un token valide existe
  Future<bool> isLoggedIn() async {
    return await _storageService.hasToken();
  }

  /// Récupère l'utilisateur actuellement connecté
  ///
  /// Returns [AuthUser] ou null si aucun utilisateur n'est connecté
  Future<AuthUser?> getCurrentUser() async {
    return await _storageService.getCurrentUser();
  }

  /// Récupère le token actuel
  Future<String?> getToken() async {
    return await _storageService.getToken();
  }
}