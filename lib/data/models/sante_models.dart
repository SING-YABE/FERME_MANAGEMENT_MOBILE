import 'package:equatable/equatable.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Pesées
// ─────────────────────────────────────────────────────────────────────────────

/// Pesée d'un animal (réponse)
class Pesee extends Equatable {
  final int id;
  final int animalId;
  final String codeAnimal;
  final double poids;
  final String datePesee;
  final String? observations;
  /// Gain Moyen Quotidien (g/jour) depuis la pesée précédente
  final double? gmqDepuisPrecedente;

  const Pesee({
    required this.id,
    required this.animalId,
    required this.codeAnimal,
    required this.poids,
    required this.datePesee,
    this.observations,
    this.gmqDepuisPrecedente,
  });

  factory Pesee.fromJson(Map<String, dynamic> json) => Pesee(
        id: json['id'] as int,
        animalId: json['animalId'] as int,
        codeAnimal: json['codeAnimal'] as String? ?? '',
        poids: (json['poids'] as num?)?.toDouble() ?? 0.0,
        datePesee: json['datePesee'] as String? ?? '',
        observations: json['observations'] as String?,
        gmqDepuisPrecedente:
            (json['gmqDepuisPrecedente'] as num?)?.toDouble(),
      );

  @override
  List<Object?> get props => [id, animalId, datePesee];
}

/// Requête création pesée (POST /api/pesees)
class PeseeCreate {
  final int animalId;
  final double poids;
  final String datePesee; // dd/MM/yyyy
  final String? observations;

  PeseeCreate({
    required this.animalId,
    required this.poids,
    required this.datePesee,
    this.observations,
  });

  Map<String, dynamic> toJson() => {
        'animalId': animalId,
        'poids': poids,
        'datePesee': datePesee,
        if (observations != null) 'observations': observations,
      };
}

// ─────────────────────────────────────────────────────────────────────────────
// Soins animaux
// ─────────────────────────────────────────────────────────────────────────────

/// Soin enregistré sur un animal (réponse)
class SoinAnimal extends Equatable {
  final int id;
  final String? animalCode;
  final String dateSoin;
  final String motif;
  final String traitement;
  final String? traitementApporte;
  final double cout;
  final double coutMedicament;
  final double totalPrestation;
  final String veterinaire;
  final String? observations;
  final bool soinCollectif;

  const SoinAnimal({
    required this.id,
    this.animalCode,
    required this.dateSoin,
    required this.motif,
    required this.traitement,
    this.traitementApporte,
    required this.cout,
    required this.coutMedicament,
    required this.totalPrestation,
    required this.veterinaire,
    this.observations,
    required this.soinCollectif,
  });

  factory SoinAnimal.fromJson(Map<String, dynamic> json) => SoinAnimal(
        id: json['id'] as int,
        animalCode: json['animalCode'] as String?,
        dateSoin: json['dateSoin'] as String? ?? '',
        motif: json['motif'] as String? ?? '',
        traitement: json['traitement'] as String? ?? '',
        traitementApporte: json['traitementApporte'] as String?,
        cout: (json['cout'] as num?)?.toDouble() ?? 0.0,
        coutMedicament:
            (json['coutMedicament'] as num?)?.toDouble() ?? 0.0,
        totalPrestation:
            (json['totalPrestation'] as num?)?.toDouble() ?? 0.0,
        veterinaire: json['veterinaire'] as String? ?? '',
        observations: json['observations'] as String?,
        soinCollectif: json['soinCollectif'] as bool? ?? false,
      );

  @override
  List<Object?> get props => [id, animalCode, dateSoin];
}

/// Requête création soin (POST /api/soins)
class SoinCreate {
  final String? codeAnimal;
  final bool applyToAll;
  final String dateSoin; // dd/MM/yyyy
  final String motif;
  final String traitement;
  final String? traitementApporte;
  final double cout;
  final double coutMedicament;
  final String veterinaire;
  final String? observations;

  SoinCreate({
    this.codeAnimal,
    this.applyToAll = false,
    required this.dateSoin,
    required this.motif,
    required this.traitement,
    this.traitementApporte,
    this.cout = 0.0,
    this.coutMedicament = 0.0,
    required this.veterinaire,
    this.observations,
  });

  Map<String, dynamic> toJson() => {
        if (codeAnimal != null) 'codeAnimal': codeAnimal,
        'applyToAll': applyToAll,
        'dateSoin': dateSoin,
        'motif': motif,
        'traitement': traitement,
        if (traitementApporte != null)
          'traitementApporte': traitementApporte,
        'cout': cout,
        'coutMedicament': coutMedicament,
        'veterinaire': veterinaire,
        if (observations != null) 'observations': observations,
      };
}

// ─────────────────────────────────────────────────────────────────────────────
// Bilan santé animal
// ─────────────────────────────────────────────────────────────────────────────

class SoinResume extends Equatable {
  final String dateSoin;
  final String motif;
  final String traitement;
  final double coutTotal;
  final String veterinaire;

  const SoinResume({
    required this.dateSoin,
    required this.motif,
    required this.traitement,
    required this.coutTotal,
    required this.veterinaire,
  });

  factory SoinResume.fromJson(Map<String, dynamic> json) => SoinResume(
        dateSoin: json['dateSoin'] as String? ?? '',
        motif: json['motif'] as String? ?? '',
        traitement: json['traitement'] as String? ?? '',
        coutTotal: (json['coutTotal'] as num?)?.toDouble() ?? 0.0,
        veterinaire: json['veterinaire'] as String? ?? '',
      );

  @override
  List<Object?> get props => [dateSoin, motif];
}

class BilanSante extends Equatable {
  final int animalId;
  final String codeAnimal;
  final String typeAnimal;
  final int nbVisitesSoins;
  final double coutTotalSoins;
  final double coutTotalMedicaments;
  final double coutTotalPrestations;
  final String? derniereVisite;
  final List<String> motifsPrincipaux;
  final List<SoinResume> soins;

  const BilanSante({
    required this.animalId,
    required this.codeAnimal,
    required this.typeAnimal,
    required this.nbVisitesSoins,
    required this.coutTotalSoins,
    required this.coutTotalMedicaments,
    required this.coutTotalPrestations,
    this.derniereVisite,
    required this.motifsPrincipaux,
    required this.soins,
  });

  factory BilanSante.fromJson(Map<String, dynamic> json) => BilanSante(
        animalId: json['animalId'] as int,
        codeAnimal: json['codeAnimal'] as String? ?? '',
        typeAnimal: json['typeAnimal'] as String? ?? '',
        nbVisitesSoins: json['nbVisitesSoins'] as int? ?? 0,
        coutTotalSoins:
            (json['coutTotalSoins'] as num?)?.toDouble() ?? 0.0,
        coutTotalMedicaments:
            (json['coutTotalMedicaments'] as num?)?.toDouble() ?? 0.0,
        coutTotalPrestations:
            (json['coutTotalPrestations'] as num?)?.toDouble() ?? 0.0,
        derniereVisite: json['derniereVisite'] as String?,
        motifsPrincipaux:
            (json['motifsPrincipaux'] as List?)
                ?.map((e) => e as String)
                .toList() ??
            [],
        soins: (json['soins'] as List?)
                ?.map((e) =>
                    SoinResume.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
      );

  @override
  List<Object?> get props => [animalId, codeAnimal];
}
