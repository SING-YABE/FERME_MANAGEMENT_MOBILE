import 'package:equatable/equatable.dart';

/// Type de dépense
class TypeDepense extends Equatable {
  final int id;
  final String nom;

  const TypeDepense({
    required this.id,
    required this.nom,
  });

  factory TypeDepense.fromJson(Map<String, dynamic> json) {
    return TypeDepense(
      id: json['id'] as int,
      nom: json['nom'] as String,
    );
  }

  @override
  List<Object?> get props => [id, nom];
}

/// Dépense à créer (Request)
class DepenseCreate {
  final String date; // Format: "2026-02-03"
  final int typeDepenseId;
  final String description;
  final double montant;
  final String modePaiement;
  final String? observations;

  DepenseCreate({
    required this.date,
    required this.typeDepenseId,
    required this.description,
    required this.montant,
    required this.modePaiement,
    this.observations,
  });

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'type_depense_id': typeDepenseId,
      'description': description,
      'montant': montant,
      'mode_paiement': modePaiement,
      if (observations != null && observations!.isNotEmpty)
        'observations': observations,
    };
  }
}

/// Dépense (Response)
class Depense extends Equatable {
  final int id;
  final String date;
  final int typeDepenseId;
  final String description;
  final double montant;
  final String modePaiement;
  final String? observations;

  const Depense({
    required this.id,
    required this.date,
    required this.typeDepenseId,
    required this.description,
    required this.montant,
    required this.modePaiement,
    this.observations,
  });

  factory Depense.fromJson(Map<String, dynamic> json) {
    return Depense(
      id: json['id'] as int,
      date: json['date'] as String,
      typeDepenseId: json['type_depense_id'] as int,
      description: json['description'] as String,
      montant: (json['montant'] as num).toDouble(),
      modePaiement: json['mode_paiement'] as String,
      observations: json['observations'] as String?,
    );
  }

  @override
  List<Object?> get props => [
    id,
    date,
    typeDepenseId,
    description,
    montant,
    modePaiement,
    observations,
  ];
}

/// Modes de paiement disponibles
class ModesPaiement {
  static const List<String> all = [
    'Espèces',
    'Mobile Money',
    'Virement bancaire',
    'Chèque',
    'Dépôt',
  ];
}