import 'package:equatable/equatable.dart';

// ─── Constantes des rôles ─────────────────────────────────────────────────────

/// Noms des rôles tels que définis dans le backend.
class Roles {
  static const String administrateur = 'ROLE_ADMINISTRATEUR';
  static const String gerant         = 'ROLE_GERANT';
  static const String responsable    = 'ROLE_RESPONSABLE';
  static const String ouvrier        = 'ROLE_OUVRIER';

  /// Rôles ayant accès à la supervision
  static const List<String> superviseurs = [administrateur, gerant, responsable];

  /// Rôles ayant accès à la configuration de la ferme
  static const List<String> management = [administrateur, gerant];
}

// ─── Constantes des permissions ───────────────────────────────────────────────

/// Permissions correspondant exactement à l'enum Permission.kt du backend.
class Permissions {
  // Animaux
  static const String animalRead         = 'ANIMAL_READ';
  static const String animalStats        = 'ANIMAL_STATS';
  static const String animalWrite        = 'ANIMAL_WRITE';
  static const String animalDelete       = 'ANIMAL_DELETE';
  static const String animalPhoto        = 'ANIMAL_PHOTO';
  static const String deplacementRead    = 'DEPLACEMENT_READ';
  static const String deplacementWrite   = 'DEPLACEMENT_WRITE';
  static const String peseeRead          = 'PESEE_READ';
  static const String peseeWrite         = 'PESEE_WRITE';
  static const String reproductionRead   = 'REPRODUCTION_READ';
  static const String reproductionWrite  = 'REPRODUCTION_WRITE';
  static const String reproductionDelete = 'REPRODUCTION_DELETE';
  static const String reproductionStats  = 'REPRODUCTION_STATS';
  static const String reproductionAlertes= 'REPRODUCTION_ALERTES';
  static const String reproductionIssf   = 'REPRODUCTION_ISSF';

  // Santé
  static const String etatSanteRead    = 'ETAT_SANTE_READ';
  static const String etatSanteWrite   = 'ETAT_SANTE_WRITE';
  static const String etatSanteDelete  = 'ETAT_SANTE_DELETE';
  static const String soinRead         = 'SOIN_READ';
  static const String soinWrite        = 'SOIN_WRITE';
  static const String soinStats        = 'SOIN_STATS';
  static const String santeBilan       = 'SANTE_BILAN';

  // Alimentation
  static const String alimentationRead   = 'ALIMENTATION_READ';
  static const String alimentationWrite  = 'ALIMENTATION_WRITE';
  static const String alimentationDelete = 'ALIMENTATION_DELETE';
  static const String alimentationStats  = 'ALIMENTATION_STATS';
  static const String alimentationRation = 'ALIMENTATION_RATION';
  static const String alimentationCout   = 'ALIMENTATION_COUT';

  // Finance
  static const String depenseRead    = 'DEPENSE_READ';
  static const String depenseWrite   = 'DEPENSE_WRITE';
  static const String depenseDelete  = 'DEPENSE_DELETE';
  static const String chargeRead     = 'CHARGE_READ';
  static const String chargeWrite    = 'CHARGE_WRITE';
  static const String chargeStats    = 'CHARGE_STATS';
  static const String venteRead      = 'VENTE_READ';
  static const String venteWrite     = 'VENTE_WRITE';
  static const String venteDelete    = 'VENTE_DELETE';
  static const String factureRead    = 'FACTURE_READ';
  static const String syntheseRead   = 'SYNTHESE_READ';

  // Référentiels
  static const String typeAnimalRead   = 'TYPE_ANIMAL_READ';
  static const String typeAnimalWrite  = 'TYPE_ANIMAL_WRITE';
  static const String typeAlimentRead  = 'TYPE_ALIMENT_READ';
  static const String typeAlimentWrite = 'TYPE_ALIMENT_WRITE';
  static const String ingredientRead   = 'INGREDIENT_READ';
  static const String ingredientWrite  = 'INGREDIENT_WRITE';
  static const String traitementRead   = 'TRAITEMENT_READ';
  static const String traitementWrite  = 'TRAITEMENT_WRITE';
  static const String fournisseurRead  = 'FOURNISSEUR_READ';
  static const String fournisseurWrite = 'FOURNISSEUR_WRITE';

  // Infrastructure
  static const String batimentRead  = 'BATIMENT_READ';
  static const String batimentWrite = 'BATIMENT_WRITE';
  static const String boxRead       = 'BOX_READ';
  static const String boxWrite      = 'BOX_WRITE';

  // Settings
  static const String settingsRead           = 'SETTINGS_READ';
  static const String settingsWrite          = 'SETTINGS_WRITE';
  static const String parametresEleveurRead  = 'PARAMETRES_ELEVEUR_READ';
  static const String parametresEleveurWrite = 'PARAMETRES_ELEVEUR_WRITE';

  // Administration
  static const String utilisateurRead  = 'UTILISATEUR_READ';
  static const String utilisateurWrite = 'UTILISATEUR_WRITE';
  static const String roleManage       = 'ROLE_MANAGE';
  static const String permissionManage = 'PERMISSION_MANAGE';

  // Tâches
  static const String tacheReadOwn   = 'TACHE_READ_OWN';
  static const String tacheReadAll   = 'TACHE_READ_ALL';
  static const String tacheCreate    = 'TACHE_CREATE';
  static const String tacheComplete  = 'TACHE_COMPLETE';
  static const String tacheValidate  = 'TACHE_VALIDATE';
  static const String typeTacheManage= 'TYPE_TACHE_MANAGE';
}

// ─── Modèles ──────────────────────────────────────────────────────────────────

/// Requête de connexion
class LoginRequest extends Equatable {
  final String email;
  final String password;

  const LoginRequest({required this.email, required this.password});

  Map<String, dynamic> toJson() => {'email': email, 'password': password};

  @override
  List<Object?> get props => [email, password];
}

/// Réponse brute du POST /login
class LoginResponse extends Equatable {
  final String token;
  final String? role;
  final String username;

  const LoginResponse({required this.token, this.role, required this.username});

  factory LoginResponse.fromJson(Map<String, dynamic> json) => LoginResponse(
        token: json['token'] as String,
        role: json['role'] as String?,
        username: json['username'] as String,
      );

  Map<String, dynamic> toJson() => {'token': token, 'role': role, 'username': username};

  @override
  List<Object?> get props => [token, role, username];
}

/// Profil complet retourné par GET /api/me (après login)
class UserProfile extends Equatable {
  final int id;
  final String nom;
  final String prenom;
  final String email;
  final String poste;
  final String role;
  final List<String> permissions;

  const UserProfile({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.email,
    required this.poste,
    required this.role,
    required this.permissions,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        id          : json['id'] as int,
        nom         : json['nom'] as String,
        prenom      : json['prenom'] as String,
        email       : json['email'] as String,
        poste       : json['poste'] as String,
        role        : json['role'] as String,
        permissions : List<String>.from(json['permissions'] as List),
      );

  Map<String, dynamic> toJson() => {
        'id': id, 'nom': nom, 'prenom': prenom,
        'email': email, 'poste': poste,
        'role': role, 'permissions': permissions,
      };

  /// Vérifie si l'utilisateur possède une permission spécifique
  bool hasPermission(String permission) => permissions.contains(permission);

  /// Vérifie si l'utilisateur a au moins une des permissions listées
  bool hasAnyPermission(List<String> perms) => perms.any(permissions.contains);

  /// Vérifie si l'utilisateur a le rôle donné
  bool hasRole(String roleName) => role == roleName;

  /// Vérifie si l'utilisateur a au moins un des rôles listés
  bool hasAnyRole(List<String> roles) => roles.contains(role);

  @override
  List<Object?> get props => [id, email, role, permissions];
}

/// Données stockées en session (token + profil)
class AuthSession extends Equatable {
  final String token;
  final UserProfile profile;

  const AuthSession({required this.token, required this.profile});

  factory AuthSession.fromJson(Map<String, dynamic> json) => AuthSession(
        token  : json['token'] as String,
        profile: UserProfile.fromJson(json['profile'] as Map<String, dynamic>),
      );

  Map<String, dynamic> toJson() => {
        'token': token,
        'profile': profile.toJson(),
      };

  @override
  List<Object?> get props => [token, profile];
}
