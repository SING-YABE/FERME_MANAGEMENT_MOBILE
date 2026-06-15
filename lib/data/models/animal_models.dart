import 'package:equatable/equatable.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Animal complet (réponse backend)
// ─────────────────────────────────────────────────────────────────────────────

/// Représentation complète d'un animal (GET /api/animaux/{id} ou GET /api/animaux)
class Animal extends Equatable {
  final int id;
  final String codeAnimal;
  final int typeAnimalId;
  final String typeAnimalNom;
  final String dateEntree;
  final String? dateNaissance;
  final double poidsInitial;
  final int etatSanteId;
  final String etatSanteLibelle;
  final int boxId;
  final String boxCode;
  final String batimentNom;
  final String? observations;
  final bool vendu;
  final String? photoUrl;

  const Animal({
    required this.id,
    required this.codeAnimal,
    required this.typeAnimalId,
    required this.typeAnimalNom,
    required this.dateEntree,
    this.dateNaissance,
    required this.poidsInitial,
    required this.etatSanteId,
    required this.etatSanteLibelle,
    required this.boxId,
    required this.boxCode,
    required this.batimentNom,
    this.observations,
    required this.vendu,
    this.photoUrl,
  });

  factory Animal.fromJson(Map<String, dynamic> json) {
    return Animal(
      id: json['id'] as int,
      codeAnimal: json['codeAnimal'] as String,
      typeAnimalId: json['typeAnimalId'] as int? ?? 0,
      typeAnimalNom: json['typeAnimalNom'] as String? ?? '',
      dateEntree: json['dateEntree'] as String? ?? '',
      dateNaissance: json['dateNaissance'] as String?,
      poidsInitial: (json['poidsInitial'] as num?)?.toDouble() ?? 0.0,
      etatSanteId: json['etatSanteId'] as int? ?? 0,
      etatSanteLibelle: json['etatSanteLibelle'] as String? ?? '',
      boxId: json['boxId'] as int? ?? 0,
      boxCode: json['boxCode'] as String? ?? '',
      batimentNom: json['batimentNom'] as String? ?? '',
      observations: json['observations'] as String?,
      vendu: json['vendu'] as bool? ?? false,
      photoUrl: json['photoUrl'] as String?,
    );
  }

  String get displayName => '$codeAnimal ($typeAnimalNom)';

  @override
  List<Object?> get props => [id, codeAnimal, typeAnimalId, vendu];
}

// ─────────────────────────────────────────────────────────────────────────────
// Comptage par type d'animal (dashboard)
// ─────────────────────────────────────────────────────────────────────────────

/// Un type d'animal avec son effectif (GET /api/animaux/count-by-type)
class AnimalCountByType extends Equatable {
  final String typeAnimal;
  final int count;

  const AnimalCountByType({required this.typeAnimal, required this.count});

  factory AnimalCountByType.fromJson(Map<String, dynamic> json) {
    // Le backend retourne { "id": ..., "nom": "Truie", "prefix": "T", "total": 5 }
    return AnimalCountByType(
      typeAnimal: json['nom'] as String?
          ?? json['typeAnimal'] as String?
          ?? json['type'] as String?
          ?? '',
      count: (json['total'] as num?)?.toInt()
          ?? (json['count'] as num?)?.toInt()
          ?? 0,
    );
  }

  @override
  List<Object?> get props => [typeAnimal, count];
}

// ─────────────────────────────────────────────────────────────────────────────
// Création / mise à jour d'un animal
// ─────────────────────────────────────────────────────────────────────────────

/// Requête de création d'un animal (POST /api/animaux)
/// Le codeAnimal est généré automatiquement par le backend.
class AnimalCreate {
  final int typeAnimalId;
  final String dateEntree;
  final String? dateNaissance;
  final double poidsInitial;
  final int etatSanteId;
  final int boxId;
  final String? observations;

  AnimalCreate({
    required this.typeAnimalId,
    required this.dateEntree,
    this.dateNaissance,
    required this.poidsInitial,
    required this.etatSanteId,
    required this.boxId,
    this.observations,
  });

  Map<String, dynamic> toJson() => {
        'typeAnimalId': typeAnimalId,
        'dateEntree': dateEntree,
        if (dateNaissance != null) 'dateNaissance': dateNaissance,
        'poidsInitial': poidsInitial,
        'etatSanteId': etatSanteId,
        'boxId': boxId,
        if (observations != null) 'observations': observations,
      };
}

// ─────────────────────────────────────────────────────────────────────────────
// Type d'animal (référentiel)
// ─────────────────────────────────────────────────────────────────────────────

class TypeAnimal extends Equatable {
  final int id;
  final String nom;

  const TypeAnimal({required this.id, required this.nom});

  factory TypeAnimal.fromJson(Map<String, dynamic> json) =>
      TypeAnimal(id: json['id'] as int, nom: json['nom'] as String);

  @override
  List<Object?> get props => [id, nom];
}
