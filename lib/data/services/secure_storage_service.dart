import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/auth_models.dart';

/// Service de stockage sécurisé.
///
/// Stocke la session complète (token + profil + permissions) sous forme JSON chiffré.
/// Remplace le stockage fragmenté (token/role/username séparés).
class SecureStorageService {
  final FlutterSecureStorage _storage;

  static const String _sessionKey = 'auth_session';

  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  // ─── Session ──────────────────────────────────────────────────────────────

  /// Sauvegarde la session complète (token + profil)
  Future<void> saveSession(AuthSession session) async {
    await _storage.write(key: _sessionKey, value: jsonEncode(session.toJson()));
  }

  /// Récupère la session stockée, ou null si absente/corrompue
  Future<AuthSession?> getSession() async {
    final raw = await _storage.read(key: _sessionKey);
    if (raw == null) return null;
    try {
      return AuthSession.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  /// Supprime la session (logout)
  Future<void> clearSession() async {
    await _storage.delete(key: _sessionKey);
  }

  // ─── Accès rapides ────────────────────────────────────────────────────────

  Future<String?> getToken() async => (await getSession())?.token;

  Future<UserProfile?> getProfile() async => (await getSession())?.profile;

  Future<bool> hasToken() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // ─── Rétro-compatibilité ──────────────────────────────────────────────────

  /// Sauvegarde depuis l'ancienne API — conservé pour les repositories existants
  Future<void> saveUserData(LoginResponse response) async {
    // Ne fait rien ici : la session est sauvegardée par AuthRepository après /api/me
    // Méthode gardée pour éviter les erreurs de compilation dans les anciens appels
  }

  Future<String?> getRole() async => (await getProfile())?.role;

  Future<String?> getUsername() async => (await getProfile())?.email;

  Future<void> clearUserData() => clearSession();

  Future<void> clearAll() => _storage.deleteAll();
}
