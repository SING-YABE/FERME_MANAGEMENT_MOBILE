import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

/// Widget qui affiche [child] uniquement si l'utilisateur a la [permission].
///
/// Affiche [fallback] (rien par défaut) si la permission est absente.
///
/// Exemple :
/// ```dart
/// PermissionGuard(
///   permission: Permissions.venteWrite,
///   child: ElevatedButton(onPressed: creerVente, child: Text('Créer vente')),
/// )
/// ```
class PermissionGuard extends StatelessWidget {
  final String permission;
  final Widget child;
  final Widget fallback;

  const PermissionGuard({
    super.key,
    required this.permission,
    required this.child,
    this.fallback = const SizedBox.shrink(),
  });

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return auth.hasPermission(permission) ? child : fallback;
  }
}

/// Widget qui affiche [child] si l'utilisateur a AU MOINS UNE des [permissions].
class AnyPermissionGuard extends StatelessWidget {
  final List<String> permissions;
  final Widget child;
  final Widget fallback;

  const AnyPermissionGuard({
    super.key,
    required this.permissions,
    required this.child,
    this.fallback = const SizedBox.shrink(),
  });

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return auth.hasAnyPermission(permissions) ? child : fallback;
  }
}

/// Widget qui affiche [child] uniquement si l'utilisateur a le [role].
///
/// Exemple :
/// ```dart
/// RoleGuard(
///   role: Roles.administrateur,
///   child: AdminPanel(),
/// )
/// ```
class RoleGuard extends StatelessWidget {
  final String role;
  final Widget child;
  final Widget fallback;

  const RoleGuard({
    super.key,
    required this.role,
    required this.child,
    this.fallback = const SizedBox.shrink(),
  });

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return auth.hasRole(role) ? child : fallback;
  }
}

/// Widget qui affiche [child] si l'utilisateur a AU MOINS UN des [roles].
///
/// Exemple :
/// ```dart
/// AnyRoleGuard(
///   roles: Roles.superviseurs,
///   child: SupervisionPanel(),
/// )
/// ```
class AnyRoleGuard extends StatelessWidget {
  final List<String> roles;
  final Widget child;
  final Widget fallback;

  const AnyRoleGuard({
    super.key,
    required this.roles,
    required this.child,
    this.fallback = const SizedBox.shrink(),
  });

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return auth.hasAnyRole(roles) ? child : fallback;
  }
}
