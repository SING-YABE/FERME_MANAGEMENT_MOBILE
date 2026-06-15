import 'package:equatable/equatable.dart';
import 'animal_models.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Reproduction
// ─────────────────────────────────────────────────────────────────────────────

/// Réponse complète d'une reproduction (GET /api/reproductions)
class Reproduction extends Equatable {
  final int id;
  final Animal truie;
  final Animal verrat;
  final String dateSaillie;
  final String dateMiseBasPrevue;
  final String? dateMiseBasReelle;
  final int? nbNesVivants;
  final int? nbMortsNes;
  final int? nbSevres;
  final String? observations;

  const Reproduction({
    required this.id,
    required this.truie,
    required this.verrat,
    required this.dateSaillie,
    required this.dateMiseBasPrevue,
    this.dateMiseBasReelle,
    this.nbNesVivants,
    this.nbMortsNes,
    this.nbSevres,
    this.observations,
  });

  factory Reproduction.fromJson(Map<String, dynamic> json) {
    return Reproduction(
      id: json['id'] as int,
      truie: Animal.fromJson(json['truie'] as Map<String, dynamic>),
      verrat: Animal.fromJson(json['verrat'] as Map<String, dynamic>),
      dateSaillie: json['dateSaillie'] as String? ?? '',
      dateMiseBasPrevue: json['dateMiseBasPrevue'] as String? ?? '',
      dateMiseBasReelle: json['dateMiseBasReelle'] as String?,
      nbNesVivants: json['nbNesVivants'] as int?,
      nbMortsNes: json['nbMortsNes'] as int?,
      nbSevres: json['nbSevres'] as int?,
      observations: json['observations'] as String?,
    );
  }

  @override
  List<Object?> get props =>
      [id, truie.id, verrat.id, dateSaillie];
}

// ─────────────────────────────────────────────────────────────────────────────
// Création d'une reproduction
// ─────────────────────────────────────────────────────────────────────────────

/// Requête POST /api/reproductions
class ReproductionCreate {
  final String truieCode;
  final String verratCode;
  final String dateSaillie; // format dd/MM/yyyy
  final String? dateMiseBasReelle;
  final int? nbNesVivants;
  final int? nbMortsNes;
  final int? nbSevres;
  final String? observations;

  ReproductionCreate({
    required this.truieCode,
    required this.verratCode,
    required this.dateSaillie,
    this.dateMiseBasReelle,
    this.nbNesVivants,
    this.nbMortsNes,
    this.nbSevres,
    this.observations,
  });

  Map<String, dynamic> toJson() => {
        'truieCode': truieCode,
        'verratCode': verratCode,
        'dateSaillie': dateSaillie,
        if (dateMiseBasReelle != null) 'dateMiseBasReelle': dateMiseBasReelle,
        if (nbNesVivants != null) 'nbNesVivants': nbNesVivants,
        if (nbMortsNes != null) 'nbMortsNes': nbMortsNes,
        if (nbSevres != null) 'nbSevres': nbSevres,
        if (observations != null) 'observations': observations,
      };
}

// ─────────────────────────────────────────────────────────────────────────────
// Alertes mise-bas
// ─────────────────────────────────────────────────────────────────────────────

/// Alerte mise-bas imminente (GET /api/reproductions/alertes)
class AlerteMiseBas extends Equatable {
  final String truieCode;
  final String dateMiseBasPrevue;
  final int joursRestants;

  const AlerteMiseBas({
    required this.truieCode,
    required this.dateMiseBasPrevue,
    required this.joursRestants,
  });

  factory AlerteMiseBas.fromJson(Map<String, dynamic> json) {
    return AlerteMiseBas(
      truieCode: json['truieCode'] as String? ?? '',
      dateMiseBasPrevue: json['dateMiseBasPrevue'] as String? ?? '',
      joursRestants: (json['joursRestants'] as num?)?.toInt() ?? 0,
    );
  }

  bool get estImminente => joursRestants <= 3;
  bool get estCetteSemaine => joursRestants <= 7;

  @override
  List<Object?> get props => [truieCode, dateMiseBasPrevue];
}
