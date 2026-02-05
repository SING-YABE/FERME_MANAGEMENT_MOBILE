import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/auth_models.dart';
import '../../core/constants/app_constants.dart';

/// Service de stockage sécurisé
///
/// Gère le stockage persistant des données sensibles comme les tokens
/// Utilise flutter_secure_storage pour un chiffrement natif
class SecureStorageService {
  final FlutterSecureStorage _storage;

  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  /// Sauvegarde le token JWT
  Future<void> saveToken(String token) async {
    await _storage.write(key: AppConstants.tokenKey, value: token);
  }

  /// Récupère le token JWT
  Future<String?> getToken() async {
    return await _storage.read(key: AppConstants.tokenKey);
  }

  /// Sauvegarde le rôle de l'utilisateur
  Future<void> saveRole(String? role) async {
    if (role != null) {
      await _storage.write(key: AppConstants.roleKey, value: role);
    }
  }

  /// Récupère le rôle de l'utilisateur
  Future<String?> getRole() async {
    return await _storage.read(key: AppConstants.roleKey);
  }

  /// Sauvegarde le nom d'utilisateur
  Future<void> saveUsername(String username) async {
    await _storage.write(key: AppConstants.usernameKey, value: username);
  }

  /// Récupère le nom d'utilisateur
  Future<String?> getUsername() async {
    return await _storage.read(key: AppConstants.usernameKey);
  }

  /// Sauvegarde toutes les données utilisateur
  Future<void> saveUserData(LoginResponse response) async {
    await Future.wait([
      saveToken(response.token),
      saveRole(response.role),
      saveUsername(response.username),
    ]);
  }

  /// Récupère l'utilisateur actuel
  Future<AuthUser?> getCurrentUser() async {
    final username = await getUsername();
    if (username == null) return null;

    final role = await getRole();
    return AuthUser(username: username, role: role);
  }

  /// Vérifie si un token existe
  Future<bool> hasToken() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  /// Supprime toutes les données utilisateur
  Future<void> clearUserData() async {
    await Future.wait([
      _storage.delete(key: AppConstants.tokenKey),
      _storage.delete(key: AppConstants.roleKey),
      _storage.delete(key: AppConstants.usernameKey),
    ]);
  }

  /// Supprime toutes les données stockées
  Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}