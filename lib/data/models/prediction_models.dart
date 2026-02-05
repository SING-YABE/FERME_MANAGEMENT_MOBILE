import 'package:equatable/equatable.dart';

/// Type d'animal pour les prédictions
class AnimalType {
  final String label;
  final String value;
  final String icon;

  const AnimalType({
    required this.label,
    required this.value,
    required this.icon,
  });

  /// Liste des types d'animaux disponibles (hardcodé)
  static const List<AnimalType> all = [
    AnimalType(label: 'Porcelet', value: 'porcelet', icon: '🐖'),
    AnimalType(label: 'Porc', value: 'porc', icon: '🐷'),
    AnimalType(label: 'Truie', value: 'truie', icon: '🐽'),
    AnimalType(label: 'Verrat', value: 'verrat', icon: '🐗'),
  ];
}

/// Prédiction ponctuelle (à une date précise)
class PredictionPonctuelle extends Equatable {
  final String animalType;
  final String date;
  final double prixPredit;
  final double intervalleMin;
  final double intervalleMax;
  final String confiance;

  const PredictionPonctuelle({
    required this.animalType,
    required this.date,
    required this.prixPredit,
    required this.intervalleMin,
    required this.intervalleMax,
    required this.confiance,
  });

  factory PredictionPonctuelle.fromJson(Map<String, dynamic> json) {
    return PredictionPonctuelle(
      animalType: json['animal_type'] as String,
      date: json['date'] as String,
      prixPredit: (json['prix_predit'] as num).toDouble(),
      intervalleMin: (json['intervalle_min'] as num).toDouble(),
      intervalleMax: (json['intervalle_max'] as num).toDouble(),
      confiance: json['confiance'] as String,
    );
  }

  /// Calcule la marge d'erreur en pourcentage
  double get margeErreur {
    return ((intervalleMax - intervalleMin) / prixPredit * 100);
  }

  /// Retourne la couleur selon le niveau de confiance
  String get confianceNiveau {
    final conf = confiance.toLowerCase();
    if (conf.contains('haute') || conf.contains('élevée')) return 'haute';
    if (conf.contains('faible')) return 'faible';
    return 'moyenne';
  }

  @override
  List<Object?> get props => [
    animalType,
    date,
    prixPredit,
    intervalleMin,
    intervalleMax,
    confiance,
  ];
}

/// Prédiction future (évolution sur plusieurs mois)
class PredictionFuture extends Equatable {
  final List<PredictionPonctuelle> predictions;

  const PredictionFuture({required this.predictions});

  factory PredictionFuture.fromJson(Map<String, dynamic> json) {
    final predList = json['predictions'] as List;
    final predictions = predList
        .map((p) => PredictionPonctuelle.fromJson(p as Map<String, dynamic>))
        .toList();

    return PredictionFuture(predictions: predictions);
  }

  /// Prix moyen sur toute la période
  double get prixMoyen {
    if (predictions.isEmpty) return 0;
    final sum = predictions.fold<double>(0, (s, p) => s + p.prixPredit);
    return sum / predictions.length;
  }

  /// Prix minimum prédit
  double get prixMin {
    if (predictions.isEmpty) return 0;
    return predictions.map((p) => p.prixPredit).reduce((a, b) => a < b ? a : b);
  }

  /// Prix maximum prédit
  double get prixMax {
    if (predictions.isEmpty) return 0;
    return predictions.map((p) => p.prixPredit).reduce((a, b) => a > b ? a : b);
  }

  /// Tendance générale (hausse, baisse, stable)
  String get tendance {
    if (predictions.length < 2) return 'stable';
    final first = predictions.first.prixPredit;
    final last = predictions.last.prixPredit;
    final diff = ((last - first) / first * 100).abs();

    if (diff < 5) return 'stable';
    return last > first ? 'hausse' : 'baisse';
  }

  @override
  List<Object?> get props => [predictions];
}
