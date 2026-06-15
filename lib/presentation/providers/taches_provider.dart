import 'dart:io';
import 'package:flutter/foundation.dart';
import '../../data/models/tache_models.dart';
import '../../data/repositories/taches_repository.dart';

class TachesProvider with ChangeNotifier {
  final TachesRepository _repo;

  TachesProvider({TachesRepository? repo}) : _repo = repo ?? TachesRepository();

  List<Tache> tachesJour    = [];
  List<Tache> tachesAVenir  = [];
  List<Tache> historique    = [];

  bool isLoading    = false;
  String? errorMsg  = null;

  Future<void> chargerTout() async {
    isLoading = true; errorMsg = null; notifyListeners();
    await Future.wait([
      _loadJour(),
      _loadAVenir(),
      _loadHistorique(),
    ]);
    isLoading = false; notifyListeners();
  }

  Future<void> _loadJour() async {
    final r = await _repo.mesTachesAujourdhui();
    if (r.isSuccess) tachesJour = r.data ?? [];
  }

  Future<void> _loadAVenir() async {
    final r = await _repo.mesTachesAVenir();
    if (r.isSuccess) tachesAVenir = r.data ?? [];
  }

  Future<void> _loadHistorique() async {
    final r = await _repo.monHistorique();
    if (r.isSuccess) historique = r.data ?? [];
  }

  Future<bool> demarrer(int assignationId) async {
    final r = await _repo.demarrer(assignationId);
    if (r.isSuccess) { await chargerTout(); return true; }
    errorMsg = r.error; notifyListeners(); return false;
  }

  Future<bool> soumettre(int assignationId, String? commentaire) async {
    final r = await _repo.soumettre(assignationId, commentaire);
    if (r.isSuccess) { await chargerTout(); return true; }
    errorMsg = r.error; notifyListeners(); return false;
  }

  Future<bool> uploadPreuve(int assignationId, File file) async {
    final r = await _repo.uploadPreuve(assignationId, file);
    if (r.isSuccess) { await chargerTout(); return true; }
    errorMsg = r.error; notifyListeners(); return false;
  }

  void clearError() { errorMsg = null; notifyListeners(); }
}
