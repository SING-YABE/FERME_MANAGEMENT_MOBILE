import 'package:equatable/equatable.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Synthèse financière (Spring Boot)
// ─────────────────────────────────────────────────────────────────────────────

/// GET /api/synthese
class SyntheseFinanciere extends Equatable {
  final double totalVentes;
  final double totalCharges;
  final double beneficeNet;

  const SyntheseFinanciere({
    required this.totalVentes,
    required this.totalCharges,
    required this.beneficeNet,
  });

  factory SyntheseFinanciere.fromJson(Map<String, dynamic> json) =>
      SyntheseFinanciere(
        totalVentes: (json['totalVentes'] as num?)?.toDouble() ?? 0.0,
        totalCharges: (json['totalCharges'] as num?)?.toDouble() ?? 0.0,
        beneficeNet: (json['beneficeNet'] as num?)?.toDouble() ?? 0.0,
      );

  bool get estBeneficiaire => beneficeNet >= 0;

  @override
  List<Object?> get props => [totalVentes, totalCharges, beneficeNet];
}

// ─────────────────────────────────────────────────────────────────────────────
// Dépenses (Python FastAPI)
// ─────────────────────────────────────────────────────────────────────────────

/// Dépense (réponse Python GET /expenses/)
class Depense extends Equatable {
  final int id;
  final String date;
  final int typeDepenseId;
  final String? typeDepenseNom;
  final String description;
  final double montant;
  final String modePaiement;
  final String? observations;

  const Depense({
    required this.id,
    required this.date,
    required this.typeDepenseId,
    this.typeDepenseNom,
    required this.description,
    required this.montant,
    required this.modePaiement,
    this.observations,
  });

  factory Depense.fromJson(Map<String, dynamic> json) => Depense(
        id: json['id'] as int,
        date: json['date'] as String? ?? '',
        typeDepenseId: json['type_depense_id'] as int? ?? 0,
        typeDepenseNom: json['type_depense_nom'] as String?,
        description: json['description'] as String? ?? '',
        montant: (json['montant'] as num?)?.toDouble() ?? 0.0,
        modePaiement: json['mode_paiement'] as String? ?? '',
        observations: json['observations'] as String?,
      );

  @override
  List<Object?> get props => [id, date, description];
}

/// Résumé des dépenses (GET /expenses/stats/summary)
class DepenseSummary extends Equatable {
  final double totalMontant;
  final int nombreDepenses;
  final Map<String, double> parType;

  const DepenseSummary({
    required this.totalMontant,
    required this.nombreDepenses,
    required this.parType,
  });

  factory DepenseSummary.fromJson(Map<String, dynamic> json) {
    final parType = <String, double>{};
    final raw = json['par_type'] as Map<String, dynamic>?;
    raw?.forEach((k, v) => parType[k] = (v as num).toDouble());

    return DepenseSummary(
      totalMontant: (json['total_montant'] as num?)?.toDouble() ?? 0.0,
      nombreDepenses: json['nombre_depenses'] as int? ?? 0,
      parType: parType,
    );
  }

  @override
  List<Object?> get props => [totalMontant, nombreDepenses];
}

/// Type de dépense
class TypeDepense extends Equatable {
  final int id;
  final String nom;

  const TypeDepense({required this.id, required this.nom});

  factory TypeDepense.fromJson(Map<String, dynamic> json) => TypeDepense(
        id: json['id'] as int,
        nom: json['nom'] as String? ?? '',
      );

  @override
  List<Object?> get props => [id, nom];
}
