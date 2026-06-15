import 'package:equatable/equatable.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Bâtiment
// ─────────────────────────────────────────────────────────────────────────────

/// Représentation d'un bâtiment (GET /api/batiments)
class Batiment extends Equatable {
  final int id;
  final String nom;
  final String localisation;

  const Batiment({
    required this.id,
    required this.nom,
    required this.localisation,
  });

  factory Batiment.fromJson(Map<String, dynamic> json) => Batiment(
        id: json['id'] as int,
        nom: json['nom'] as String? ?? '',
        localisation: json['localisation'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'nom': nom,
        'localisation': localisation,
      };

  @override
  List<Object?> get props => [id, nom, localisation];
}

// ─────────────────────────────────────────────────────────────────────────────
// Box
// ─────────────────────────────────────────────────────────────────────────────

/// Représentation d'un box (GET /api/boxes)
class Box extends Equatable {
  final int id;
  final int numero;
  final String code;
  final int capaciteMax;
  final int batimentId;
  final String batimentNom;
  final int occupationActuelle;

  const Box({
    required this.id,
    required this.numero,
    required this.code,
    required this.capaciteMax,
    required this.batimentId,
    required this.batimentNom,
    required this.occupationActuelle,
  });

  factory Box.fromJson(Map<String, dynamic> json) => Box(
        id: json['id'] as int,
        numero: json['numero'] as int? ?? 0,
        code: json['code'] as String? ?? '',
        capaciteMax: json['capaciteMax'] as int? ?? 0,
        batimentId: json['batimentId'] as int? ?? 0,
        batimentNom: json['batimentNom'] as String? ?? '',
        occupationActuelle: json['occupationActuelle'] as int? ?? 0,
      );

  int get placesDisponibles => capaciteMax - occupationActuelle;

  @override
  List<Object?> get props => [id, code, batimentId];
}
