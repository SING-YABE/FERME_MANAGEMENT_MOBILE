import 'package:equatable/equatable.dart';

/// Type de vente
class TypeVente extends Equatable {
  final int id;
  final String nom;

  const TypeVente({required this.id, required this.nom});

  factory TypeVente.fromJson(Map<String, dynamic> json) {
    return TypeVente(id: json['id'] as int, nom: json['nom'] as String);
  }

  @override
  List<Object?> get props => [id, nom];
}

/// Animal disponible à la vente
/// Animal disponible à la vente
class AnimalDisponible extends Equatable {
  final int id;
  final String codeAnimal;
  final String typeAnimalNom;
  final double poidsInitial;
  final bool vendu;
  final String? observations;

  const AnimalDisponible({
    required this.id,
    required this.codeAnimal,
    required this.typeAnimalNom,
    required this.poidsInitial,
    required this.vendu,
    this.observations,
  });

  factory AnimalDisponible.fromJson(Map<String, dynamic> json) {
    return AnimalDisponible(
      id: json['id'] as int,
      codeAnimal: json['codeAnimal'] as String,
      typeAnimalNom: json['typeAnimal']?['nom'] as String? ?? 'Inconnu',
      poidsInitial: (json['poidsInitial'] as num?)?.toDouble() ?? 0.0,
      vendu: json['vendu'] as bool? ?? false,
      observations: json['observations'] as String?,
    );
  }

  /// Affichage pour le dropdown
  String get displayName =>
      '$codeAnimal ($typeAnimalNom - ${poidsInitial.toStringAsFixed(1)} kg)';

  @override
  List<Object?> get props => [
    id,
    codeAnimal,
    typeAnimalNom,
    poidsInitial,
    vendu,
    observations,
  ];
}

/// Animal dans une vente (item du formulaire)
class AnimalVente {
  final String codeAnimal;
  final int typeVenteId;
  final double poidsVente;
  final double prixUnitaire;

  AnimalVente({
    required this.codeAnimal,
    required this.typeVenteId,
    required this.poidsVente,
    required this.prixUnitaire,
  });

  Map<String, dynamic> toJson() {
    return {
      'codeAnimal': codeAnimal,
      'typeVenteId': typeVenteId,
      'poidsVente': poidsVente,
      'prixUnitaire': prixUnitaire,
    };
  }

  double get montantTotal => poidsVente * prixUnitaire;

  AnimalVente copyWith({
    String? codeAnimal,
    int? typeVenteId,
    double? poidsVente,
    double? prixUnitaire,
  }) {
    return AnimalVente(
      codeAnimal: codeAnimal ?? this.codeAnimal,
      typeVenteId: typeVenteId ?? this.typeVenteId,
      poidsVente: poidsVente ?? this.poidsVente,
      prixUnitaire: prixUnitaire ?? this.prixUnitaire,
    );
  }
}

/// Vente à créer (Request)
class VenteCreate {
  final String dateVente;
  final String dateEnlevement;
  final String dateEnlevementAuPlusTard;
  final String client;
  final List<AnimalVente> animaux;

  VenteCreate({
    required this.dateVente,
    required this.dateEnlevement,
    required this.dateEnlevementAuPlusTard,
    required this.client,
    required this.animaux,
  });

  Map<String, dynamic> toJson() {
    return {
      'dateVente': dateVente,
      'dateEnlevement': dateEnlevement,
      'dateEnlevementAuPlusTard': dateEnlevementAuPlusTard,
      'client': client,
      'animaux': animaux.map((a) => a.toJson()).toList(),
    };
  }

  double get montantTotal => animaux.fold(0, (sum, a) => sum + a.montantTotal);

  int get nombreAnimaux => animaux.length;
}

/// Vente (Response)
class Vente extends Equatable {
  final int id;
  final String dateVente;
  final String dateEnlevement;
  final String dateEnlevementAuPlusTard;
  final String client;
  final double montantTotal;
  final int nombreAnimaux;

  const Vente({
    required this.id,
    required this.dateVente,
    required this.dateEnlevement,
    required this.dateEnlevementAuPlusTard,
    required this.client,
    required this.montantTotal,
    required this.nombreAnimaux,
  });

  factory Vente.fromJson(Map<String, dynamic> json) {
    return Vente(
      id: json['id'] as int,
      dateVente: json['dateVente'] as String,
      dateEnlevement: json['dateEnlevement'] as String,
      dateEnlevementAuPlusTard: json['dateEnlevementAuPlusTard'] as String,
      client: json['client'] as String,
      montantTotal: (json['montantTotal'] as num?)?.toDouble() ?? 0.0,
      nombreAnimaux: json['nombreAnimaux'] as int? ?? 0,
    );
  }

  @override
  List<Object?> get props => [
    id,
    dateVente,
    dateEnlevement,
    dateEnlevementAuPlusTard,
    client,
    montantTotal,
    nombreAnimaux,
  ];
}
