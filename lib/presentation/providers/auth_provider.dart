import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../data/models/auth_models.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/services/api_service.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

/// Provider d'authentification.
///
/// Expose le profil complet (rôle + permissions effectives) après login.
/// Méthodes utilitaires pour contrôler l'affichage conditionnel dans les widgets.
class AuthProvider with ChangeNotifier {
  final AuthRepository _authRepository;

  AuthStatus _status = AuthStatus.initial;
  UserProfile? _profile;
  String? _errorMessage;
  Timer? _sessionTimer;

  AuthProvider({AuthRepository? authRepository})
      : _authRepository = authRepository ?? AuthRepository() {
    // Déclenche le logout automatiquement quand l'API reçoit un 401
    ApiService.onUnauthorized = () => logout();
  }

  // ─── Getters ─────────────────────────────────────────────────────────────

  AuthStatus get status           => _status;
  UserProfile? get profile        => _profile;
  String? get errorMessage        => _errorMessage;
  bool get isAuthenticated        => _status == AuthStatus.authenticated;
  bool get isLoading              => _status == AuthStatus.loading;
  String? get role                => _profile?.role;
  List<String> get permissions    => _profile?.permissions ?? [];
  String? get displayName         =>
      _profile != null ? '${_profile!.prenom} ${_profile!.nom}' : null;

  // ─── Vérifications d'accès ────────────────────────────────────────────────

  bool hasRole(String roleName)           => _profile?.hasRole(roleName) ?? false;
  bool hasAnyRole(List<String> roles)     => _profile?.hasAnyRole(roles) ?? false;
  bool hasPermission(String permission)   => _profile?.hasPermission(permission) ?? false;
  bool hasAnyPermission(List<String> p)   => _profile?.hasAnyPermission(p) ?? false;

  // ─── Actions ─────────────────────────────────────────────────────────────

  /// Initialise l'état au démarrage depuis la session stockée
  Future<void> initialize() async {
    try {
      if (await _authRepository.isLoggedIn()) {
        _profile = await _authRepository.getCurrentProfile();
        _status = _profile != null
            ? AuthStatus.authenticated
            : AuthStatus.unauthenticated;
        if (_status == AuthStatus.authenticated) _startSessionTimer();
      } else {
        _status = AuthStatus.unauthenticated;
      }
    } catch (_) {
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  /// Démarre un timer qui vérifie l'expiration du token toutes les 30 secondes.
  void _startSessionTimer() {
    _sessionTimer?.cancel();
    _sessionTimer = Timer.periodic(const Duration(seconds: 30), (_) async {
      if (_status == AuthStatus.authenticated) {
        final valid = await _authRepository.isLoggedIn();
        if (!valid) {
          await logout();
        }
      }
    });
  }

  /// Connecte l'utilisateur et charge son profil complet avec permissions
  Future<bool> login(String email, String password) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    final result = await _authRepository.login(
      LoginRequest(email: email, password: password),
    );

    if (result.isSuccess && result.data != null) {
      _profile = result.data;
      _status = AuthStatus.authenticated;
      _startSessionTimer(); // démarre la surveillance d'expiration
      notifyListeners();
      return true;
    } else {
      _status = AuthStatus.error;
      _errorMessage = result.error;
      notifyListeners();
      return false;
    }
  }

  /// Déconnecte l'utilisateur
  Future<void> logout() async {
    _sessionTimer?.cancel();
    _sessionTimer = null;
    await _authRepository.logout();
    _profile = null;
    _status = AuthStatus.unauthenticated;
    _errorMessage = null;
    notifyListeners();
  }

  /// Recharge le profil depuis /api/me (après modification d'overrides par l'admin)
  Future<void> refreshProfile() async {
    final result = await _authRepository.refreshProfile();
    if (result.isSuccess && result.data != null) {
      _profile = result.data;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
