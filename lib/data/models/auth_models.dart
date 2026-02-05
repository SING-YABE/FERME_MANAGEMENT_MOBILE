
import 'package:equatable/equatable.dart';

/// Requête de connexion
///
/// Contient les informations d'identification de l'utilisateur
class LoginRequest extends Equatable {
  final String email;
  final String password;

  const LoginRequest({
    required this.email,
    required this.password,
  });

  /// Convertit l'objet en Map pour l'envoi JSON
  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
    };
  }

  @override
  List<Object?> get props => [email, password];
}

/// Réponse de connexion
///
/// Contient le token JWT et les informations de l'utilisateur
class LoginResponse extends Equatable {
  final String token;
  final String? role;
  final String username;

  const LoginResponse({
    required this.token,
    this.role,
    required this.username,
  });

  /// Crée une instance depuis un Map JSON
  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      token: json['token'] as String,
      role: json['role'] as String?,
      username: json['username'] as String,
    );
  }

  /// Convertit l'objet en Map
  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'role': role,
      'username': username,
    };
  }

  @override
  List<Object?> get props => [token, role, username];
}

/// Utilisateur connecté
///
/// Représente l'utilisateur actuellement authentifié
class AuthUser extends Equatable {
  final String username;
  final String? role;

  const AuthUser({
    required this.username,
    this.role,
  });

  @override
  List<Object?> get props => [username, role];
}