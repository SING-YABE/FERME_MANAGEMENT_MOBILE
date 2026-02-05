import 'package:equatable/equatable.dart';

/// Statistiques de reproduction
///
/// Représente toutes les statistiques du dashboard de reproduction
class ReproductionStats extends Equatable {
  final int truiesGestantes;
  final int misesBasMois;
  final int porceletsSevres;
  final double tauxReussite;
  final int totalSaillies;

  const ReproductionStats({
    required this.truiesGestantes,
    required this.misesBasMois,
    required this.porceletsSevres,
    required this.tauxReussite,
    required this.totalSaillies,
  });

  factory ReproductionStats.fromJson(Map<String, dynamic> json) {
    return ReproductionStats(
      truiesGestantes: json['truiesGestantes'] as int? ?? 0,
      misesBasMois: json['misesBasMois'] as int? ?? 0,
      porceletsSevres: json['porceletsSevres'] as int? ?? 0,
      tauxReussite: (json['tauxReussite'] as num?)?.toDouble() ?? 0.0,
      totalSaillies: json['totalSaillies'] as int? ?? 0,
    );
  }

  @override
  List<Object?> get props => [
    truiesGestantes,
    misesBasMois,
    porceletsSevres,
    tauxReussite,
    totalSaillies,
  ];
}