import 'package:equatable/equatable.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Alertes IA (Python /advisor/alerts)
// ─────────────────────────────────────────────────────────────────────────────

/// Une alerte individuelle retournée par le conseiller IA
class AlerteIA extends Equatable {
  final String message;
  final String level; // "critical" | "warning"
  final String? type;

  const AlerteIA({
    required this.message,
    required this.level,
    this.type,
  });

  factory AlerteIA.fromJson(Map<String, dynamic> json) => AlerteIA(
        message: json['message'] as String? ?? '',
        level: json['level'] as String? ?? 'warning',
        type: json['type'] as String?,
      );

  bool get isCritical => level == 'critical';

  @override
  List<Object?> get props => [message, level, type];
}

/// Résumé des alertes IA (réponse complète de /advisor/alerts)
class AlertesIASummary extends Equatable {
  final List<AlerteIA> alerts;
  final int totalAlerts;
  final int criticalCount;
  final int warningCount;
  final String? error;

  const AlertesIASummary({
    required this.alerts,
    required this.totalAlerts,
    required this.criticalCount,
    required this.warningCount,
    this.error,
  });

  factory AlertesIASummary.fromJson(Map<String, dynamic> json) {
    final alertsList = (json['alerts'] as List?)
            ?.map((j) => AlerteIA.fromJson(j as Map<String, dynamic>))
            .toList() ??
        [];

    final summary = json['summary'] as Map<String, dynamic>?;
    final byLevel = summary?['by_level'] as Map<String, dynamic>?;

    return AlertesIASummary(
      alerts: alertsList,
      totalAlerts: summary?['total_alerts'] as int? ?? alertsList.length,
      criticalCount: byLevel?['critical'] as int? ?? 0,
      warningCount: byLevel?['warning'] as int? ?? 0,
      error: json['error'] as String?,
    );
  }

  bool get hasAlerts => alerts.isNotEmpty;
  bool get hasCritical => criticalCount > 0;

  @override
  List<Object?> get props => [totalAlerts, criticalCount, warningCount];
}

// ─────────────────────────────────────────────────────────────────────────────
// Prédictions prix aliments (Python)
// ─────────────────────────────────────────────────────────────────────────────

/// Prédiction d'un aliment à une date donnée
class PredictionAliment extends Equatable {
  final String alimentType;
  final String date;
  final double prixPredit;
  final int intervalleMin;
  final int intervalleMax;
  final String? categorie;
  final String? confiance;

  const PredictionAliment({
    required this.alimentType,
    required this.date,
    required this.prixPredit,
    required this.intervalleMin,
    required this.intervalleMax,
    this.categorie,
    this.confiance,
  });

  factory PredictionAliment.fromJson(Map<String, dynamic> json) =>
      PredictionAliment(
        alimentType: json['aliment_type'] as String? ?? '',
        date: json['date'] as String? ?? '',
        prixPredit: (json['prix_predit'] as num?)?.toDouble() ?? 0.0,
        intervalleMin: json['intervalle_min'] as int? ?? 0,
        intervalleMax: json['intervalle_max'] as int? ?? 0,
        categorie: json['categorie'] as String?,
        confiance: json['confiance'] as String?,
      );

  @override
  List<Object?> get props => [alimentType, date, prixPredit];
}

/// Prédictions futures d'un aliment sur N mois
class PredictionAlimentFuture extends Equatable {
  final String alimentType;
  final int months;
  final List<PredictionAliment> predictions;

  const PredictionAlimentFuture({
    required this.alimentType,
    required this.months,
    required this.predictions,
  });

  factory PredictionAlimentFuture.fromJson(Map<String, dynamic> json) {
    final list = (json['predictions'] as List?)
            ?.map((j) => PredictionAliment.fromJson(j as Map<String, dynamic>))
            .toList() ??
        [];
    return PredictionAlimentFuture(
      alimentType: json['aliment_type'] as String? ?? '',
      months: json['months'] as int? ?? list.length,
      predictions: list,
    );
  }

  double get prixMoyen {
    if (predictions.isEmpty) return 0;
    return predictions.fold<double>(0, (s, p) => s + p.prixPredit) /
        predictions.length;
  }

  String get tendance {
    if (predictions.length < 2) return 'stable';
    final delta = predictions.last.prixPredit - predictions.first.prixPredit;
    final pct = delta / predictions.first.prixPredit * 100;
    if (pct.abs() < 5) return 'stable';
    return pct > 0 ? 'hausse' : 'baisse';
  }

  @override
  List<Object?> get props => [alimentType, months];
}
