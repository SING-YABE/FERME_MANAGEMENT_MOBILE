import 'package:flutter/material.dart';

// ─── Enums ────────────────────────────────────────────────────────────────────

enum StatutTache {
  aFaire,
  enCours,
  enAttenteValidation,
  validee,
  invalidee,
  expiree;

  static StatutTache fromString(String s) {
    switch (s) {
      case 'EN_COURS':              return StatutTache.enCours;
      case 'EN_ATTENTE_VALIDATION': return StatutTache.enAttenteValidation;
      case 'VALIDEE':               return StatutTache.validee;
      case 'INVALIDEE':             return StatutTache.invalidee;
      case 'EXPIREE':               return StatutTache.expiree;
      default:                      return StatutTache.aFaire;
    }
  }

  String get label {
    switch (this) {
      case StatutTache.aFaire:              return 'À faire';
      case StatutTache.enCours:             return 'En cours';
      case StatutTache.enAttenteValidation: return 'À valider';
      case StatutTache.validee:             return 'Validée';
      case StatutTache.invalidee:           return 'Invalidée';
      case StatutTache.expiree:             return 'Expirée';
    }
  }

  Color get color {
    switch (this) {
      case StatutTache.aFaire:              return Colors.grey;
      case StatutTache.enCours:             return Colors.blue;
      case StatutTache.enAttenteValidation: return Colors.orange;
      case StatutTache.validee:             return Colors.green;
      case StatutTache.invalidee:           return Colors.red;
      case StatutTache.expiree:             return Colors.red.shade800;
    }
  }

  String get apiValue {
    switch (this) {
      case StatutTache.aFaire:              return 'A_FAIRE';
      case StatutTache.enCours:             return 'EN_COURS';
      case StatutTache.enAttenteValidation: return 'EN_ATTENTE_VALIDATION';
      case StatutTache.validee:             return 'VALIDEE';
      case StatutTache.invalidee:           return 'INVALIDEE';
      case StatutTache.expiree:             return 'EXPIREE';
    }
  }
}

enum PrioriteTache { haute, normale, basse;
  static PrioriteTache fromString(String s) => s == 'HAUTE' ? haute : s == 'BASSE' ? basse : normale;
  String get label => this == haute ? '🔴 Haute' : this == basse ? '🟢 Basse' : '🟡 Normale';
  Color get color  => this == haute ? Colors.red : this == basse ? Colors.green : Colors.orange;
}

// ─── Modèles ──────────────────────────────────────────────────────────────────

class TypeTache {
  final int id;
  final String nom;
  final String description;
  final String couleur;
  final String icone;

  const TypeTache({ required this.id, required this.nom, required this.description,
    required this.couleur, required this.icone });

  factory TypeTache.fromJson(Map<String, dynamic> j) => TypeTache(
    id: j['id'], nom: j['nom'], description: j['description'] ?? '',
    couleur: j['couleur'] ?? '#2d8a4e', icone: j['icone'] ?? '',
  );

  Color get flutterColor {
    final hex = couleur.replaceAll('#', '');
    return Color(int.parse('FF$hex', radix: 16));
  }
}

class UtilisateurLight {
  final int id;
  final String nom;
  final String prenom;
  final String email;
  final String poste;

  const UtilisateurLight({ required this.id, required this.nom, required this.prenom,
    required this.email, required this.poste });

  factory UtilisateurLight.fromJson(Map<String, dynamic> j) => UtilisateurLight(
    id: j['id'], nom: j['nom'], prenom: j['prenom'], email: j['email'], poste: j['poste'] ?? '',
  );

  String get initiales => '${prenom.isNotEmpty ? prenom[0] : ''}${nom.isNotEmpty ? nom[0] : ''}'.toUpperCase();
  String get nomComplet => '$prenom $nom';
}

class PreuveTache {
  final int id;
  final String urlFichier;
  final DateTime dateUpload;

  const PreuveTache({ required this.id, required this.urlFichier, required this.dateUpload });

  factory PreuveTache.fromJson(Map<String, dynamic> j) => PreuveTache(
    id: j['id'], urlFichier: j['urlFichier'],
    dateUpload: DateTime.parse(j['dateUpload']),
  );
}

class AssignationTache {
  final int id;
  final UtilisateurLight assignee;
  final StatutTache statut;
  final DateTime? dateDebut;
  final DateTime? dateSoumission;
  final String? commentaireOuvrier;
  final DateTime? dateValidation;
  final UtilisateurLight? validateur;
  final String? commentaireValidateur;
  final List<PreuveTache> preuves;

  const AssignationTache({
    required this.id, required this.assignee, required this.statut,
    this.dateDebut, this.dateSoumission, this.commentaireOuvrier,
    this.dateValidation, this.validateur, this.commentaireValidateur,
    this.preuves = const [],
  });

  factory AssignationTache.fromJson(Map<String, dynamic> j) => AssignationTache(
    id: j['id'],
    assignee: UtilisateurLight.fromJson(j['assignee']),
    statut: StatutTache.fromString(j['statut'] ?? 'A_FAIRE'),
    dateDebut:          j['dateDebut']      != null ? DateTime.parse(j['dateDebut'])      : null,
    dateSoumission:     j['dateSoumission'] != null ? DateTime.parse(j['dateSoumission']) : null,
    commentaireOuvrier: j['commentaireOuvrier'],
    dateValidation:     j['dateValidation'] != null ? DateTime.parse(j['dateValidation']) : null,
    validateur:         j['validateur']     != null ? UtilisateurLight.fromJson(j['validateur']) : null,
    commentaireValidateur: j['commentaireValidateur'],
    preuves: (j['preuves'] as List? ?? []).map((p) => PreuveTache.fromJson(p)).toList(),
  );
}

class Tache {
  final int id;
  final String titre;
  final String description;
  final TypeTache? typeTache;
  final PrioriteTache priorite;
  final DateTime dateEcheance;
  final String recurrence;
  final String? batiment;
  final String? box;
  final String? notes;
  /// URL audio d'instruction en langue locale (optionnel)
  final String? audioInstructionUrl;
  final UtilisateurLight? createur;
  final DateTime dateCreation;
  final List<AssignationTache> assignations;
  final StatutTache statutGlobal;

  const Tache({
    required this.id, required this.titre, required this.description,
    this.typeTache, required this.priorite, required this.dateEcheance,
    required this.recurrence, this.batiment, this.box, this.notes,
    this.audioInstructionUrl,
    this.createur, required this.dateCreation,
    this.assignations = const [], required this.statutGlobal,
  });

  factory Tache.fromJson(Map<String, dynamic> j) => Tache(
    id: j['id'], titre: j['titre'], description: j['description'] ?? '',
    typeTache:    j['typeTache']  != null ? TypeTache.fromJson(j['typeTache']) : null,
    priorite:     PrioriteTache.fromString(j['priorite'] ?? 'NORMALE'),
    dateEcheance: DateTime.parse(j['dateEcheance']),
    recurrence:   j['recurrence'] ?? 'UNIQUE',
    batiment:     j['batiment'],
    box:          j['box'],
    notes:                j['notes'],
    audioInstructionUrl:  j['audioInstructionUrl'],
    createur:     j['createur'] != null ? UtilisateurLight.fromJson(j['createur']) : null,
    dateCreation: DateTime.parse(j['dateCreation']),
    assignations: (j['assignations'] as List? ?? []).map((a) => AssignationTache.fromJson(a)).toList(),
    statutGlobal: StatutTache.fromString(j['statutGlobal'] ?? 'A_FAIRE'),
  );

  /// Retourne l'assignation de l'utilisateur courant (par email)
  AssignationTache? monAssignation(String email) =>
      assignations.where((a) => a.assignee.email == email).firstOrNull;
}
