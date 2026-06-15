import 'package:equatable/equatable.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Ingrédient
// ─────────────────────────────────────────────────────────────────────────────

class Ingredient extends Equatable {
  final int id;
  final String nom;
  final int typeAlimentId;
  final String typeAlimentLibelle;

  const Ingredient({
    required this.id,
    required this.nom,
    required this.typeAlimentId,
    required this.typeAlimentLibelle,
  });

  factory Ingredient.fromJson(Map<String, dynamic> json) => Ingredient(
        id: json['id'] as int,
        nom: json['nom'] as String? ?? '',
        typeAlimentId: json['typeAlimentId'] as int? ?? 0,
        typeAlimentLibelle: json['typeAlimentLibelle'] as String? ?? '',
      );

  @override
  List<Object?> get props => [id, nom];
}

// ─────────────────────────────────────────────────────────────────────────────
// Ingrédient dans une alimentation
// ─────────────────────────────────────────────────────────────────────────────

class IngredientAlimentation {
  final int ingredientId;
  final String? ingredientNom;
  final double quantiteKg;
  final double prixUnitaire;
  final double? sousTotal;

  IngredientAlimentation({
    required this.ingredientId,
    this.ingredientNom,
    required this.quantiteKg,
    required this.prixUnitaire,
    this.sousTotal,
  });

  factory IngredientAlimentation.fromJson(Map<String, dynamic> json) =>
      IngredientAlimentation(
        ingredientId: json['ingredientId'] as int,
        ingredientNom: json['ingredientNom'] as String?,
        quantiteKg: (json['quantiteKg'] as num?)?.toDouble() ?? 0.0,
        prixUnitaire: (json['prixUnitaire'] as num?)?.toDouble() ?? 0.0,
        sousTotal: (json['sousTotal'] as num?)?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        'ingredientId': ingredientId,
        'quantiteKg': quantiteKg,
        'prixUnitaire': prixUnitaire,
      };
}

// ─────────────────────────────────────────────────────────────────────────────
// Alimentation enregistrée
// ─────────────────────────────────────────────────────────────────────────────

class Alimentation extends Equatable {
  final int? id;
  final String date; // yyyy-MM-dd (LocalDate serialisé)
  final String mode; // "ACHAT" ou "FABRICATION"
  final List<IngredientAlimentation> ingredients;
  final String? codeAnimal;
  final int? typeAnimalId;
  final double? coutTotal;
  final String? sourceReference;

  const Alimentation({
    this.id,
    required this.date,
    required this.mode,
    required this.ingredients,
    this.codeAnimal,
    this.typeAnimalId,
    this.coutTotal,
    this.sourceReference,
  });

  factory Alimentation.fromJson(Map<String, dynamic> json) => Alimentation(
        id: json['id'] as int?,
        date: json['date'] as String? ?? '',
        mode: json['mode'] as String? ?? '',
        ingredients: (json['ingredients'] as List?)
                ?.map((j) => IngredientAlimentation.fromJson(
                    j as Map<String, dynamic>))
                .toList() ??
            [],
        codeAnimal: json['codeAnimal'] as String?,
        typeAnimalId: json['typeAnimalId'] as int?,
        coutTotal: (json['coutTotal'] as num?)?.toDouble(),
        sourceReference: json['sourceReference'] as String?,
      );

  @override
  List<Object?> get props => [id, date, mode];
}

/// Requête création alimentation (POST /api/alimentations)
class AlimentationCreate {
  final String date; // yyyy-MM-dd
  final String mode;
  final List<IngredientAlimentation> ingredients;
  final String? codeAnimal;
  final int? typeAnimalId;
  final int? fournisseurId;
  final String? sourceReference;

  AlimentationCreate({
    required this.date,
    required this.mode,
    required this.ingredients,
    this.codeAnimal,
    this.typeAnimalId,
    this.fournisseurId,
    this.sourceReference,
  });

  Map<String, dynamic> toJson() => {
        'date': date,
        'mode': mode,
        'ingredients': ingredients.map((i) => i.toJson()).toList(),
        if (codeAnimal != null) 'codeAnimal': codeAnimal,
        if (typeAnimalId != null) 'typeAnimalId': typeAnimalId,
        if (fournisseurId != null) 'fournisseurId': fournisseurId,
        if (sourceReference != null) 'sourceReference': sourceReference,
      };
}

// ─────────────────────────────────────────────────────────────────────────────
// Ration de référence (recommandation officielle)
// ─────────────────────────────────────────────────────────────────────────────

class RationReference extends Equatable {
  final String stadePhysiologique;
  final double sonMaisPct;
  final double drecheBrasseriePct;
  final double drecheDoloPct;
  final double tourteauCotonPct;
  final double farinePoissonPct;
  final double coquillagePct;
  final double selPct;
  final double quantiteJournaliereMinKg;
  final double quantiteJournaliereMaxKg;
  final double eauJournaliereLitres;
  final double coutEstimeParKgFcfa;
  final bool coutConformeRegleEconomique;
  final String sourceReference;
  final String noteEconomique;

  const RationReference({
    required this.stadePhysiologique,
    required this.sonMaisPct,
    required this.drecheBrasseriePct,
    required this.drecheDoloPct,
    required this.tourteauCotonPct,
    required this.farinePoissonPct,
    required this.coquillagePct,
    required this.selPct,
    required this.quantiteJournaliereMinKg,
    required this.quantiteJournaliereMaxKg,
    required this.eauJournaliereLitres,
    required this.coutEstimeParKgFcfa,
    required this.coutConformeRegleEconomique,
    required this.sourceReference,
    required this.noteEconomique,
  });

  factory RationReference.fromJson(Map<String, dynamic> json) =>
      RationReference(
        stadePhysiologique: json['stadePhysiologique'] as String? ?? '',
        sonMaisPct: (json['sonMaïsPct'] as num?)?.toDouble() ?? 0.0,
        drecheBrasseriePct:
            (json['drecheBrasseriePct'] as num?)?.toDouble() ?? 0.0,
        drecheDoloPct:
            (json['drecheDoloPct'] as num?)?.toDouble() ?? 0.0,
        tourteauCotonPct:
            (json['tourteauCotonPct'] as num?)?.toDouble() ?? 0.0,
        farinePoissonPct:
            (json['farinePoissonPct'] as num?)?.toDouble() ?? 0.0,
        coquillagePct:
            (json['coquillagePct'] as num?)?.toDouble() ?? 0.0,
        selPct: (json['selPct'] as num?)?.toDouble() ?? 0.0,
        quantiteJournaliereMinKg:
            (json['quantiteJournaliereMinKg'] as num?)?.toDouble() ?? 0.0,
        quantiteJournaliereMaxKg:
            (json['quantiteJournaliereMaxKg'] as num?)?.toDouble() ?? 0.0,
        eauJournaliereLitres:
            (json['eauJournaliereLitres'] as num?)?.toDouble() ?? 0.0,
        coutEstimeParKgFcfa:
            (json['coutEstimeParKgFcfa'] as num?)?.toDouble() ?? 0.0,
        coutConformeRegleEconomique:
            json['coutConformeRegleEconomique'] as bool? ?? false,
        sourceReference: json['sourceReference'] as String? ?? '',
        noteEconomique: json['noteEconomique'] as String? ?? '',
      );

  @override
  List<Object?> get props => [stadePhysiologique];
}

// ─────────────────────────────────────────────────────────────────────────────
// Coût d'une ration calculée
// ─────────────────────────────────────────────────────────────────────────────

class DetailIngredientCout extends Equatable {
  final int ingredientId;
  final String ingredientNom;
  final double quantiteKg;
  final double prixUnitaireFcfa;
  final double sousTotalFcfa;

  const DetailIngredientCout({
    required this.ingredientId,
    required this.ingredientNom,
    required this.quantiteKg,
    required this.prixUnitaireFcfa,
    required this.sousTotalFcfa,
  });

  factory DetailIngredientCout.fromJson(Map<String, dynamic> json) =>
      DetailIngredientCout(
        ingredientId: json['ingredientId'] as int,
        ingredientNom: json['ingredientNom'] as String? ?? '',
        quantiteKg: (json['quantiteKg'] as num?)?.toDouble() ?? 0.0,
        prixUnitaireFcfa:
            (json['prixUnitaireFcfa'] as num?)?.toDouble() ?? 0.0,
        sousTotalFcfa:
            (json['sousTotalFcfa'] as num?)?.toDouble() ?? 0.0,
      );

  @override
  List<Object?> get props => [ingredientId];
}

class CoutRation extends Equatable {
  final double coutTotalFcfa;
  final double quantiteTotaleKg;
  final double coutParKgFcfa;
  final bool conformeRegleEconomique;
  final double seuilCoutMaxFcfa;
  final String? alerte;
  final List<DetailIngredientCout> detailIngredients;

  const CoutRation({
    required this.coutTotalFcfa,
    required this.quantiteTotaleKg,
    required this.coutParKgFcfa,
    required this.conformeRegleEconomique,
    required this.seuilCoutMaxFcfa,
    this.alerte,
    required this.detailIngredients,
  });

  factory CoutRation.fromJson(Map<String, dynamic> json) => CoutRation(
        coutTotalFcfa:
            (json['coutTotalFcfa'] as num?)?.toDouble() ?? 0.0,
        quantiteTotaleKg:
            (json['quantiteTotaleKg'] as num?)?.toDouble() ?? 0.0,
        coutParKgFcfa:
            (json['coutParKgFcfa'] as num?)?.toDouble() ?? 0.0,
        conformeRegleEconomique:
            json['conformeRegleEconomique'] as bool? ?? false,
        seuilCoutMaxFcfa:
            (json['seuilCoutMaxFcfa'] as num?)?.toDouble() ?? 100.0,
        alerte: json['alerte'] as String?,
        detailIngredients: (json['detailIngredients'] as List?)
                ?.map((j) => DetailIngredientCout.fromJson(
                    j as Map<String, dynamic>))
                .toList() ??
            [],
      );

  @override
  List<Object?> get props => [coutTotalFcfa, quantiteTotaleKg];
}
