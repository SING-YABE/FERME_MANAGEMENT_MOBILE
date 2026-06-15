import 'package:flutter/foundation.dart';
import '../../data/models/sante_models.dart';
import '../../data/repositories/sante_repository.dart';

/// Provider santé des animaux
///
/// Gère : pesées, soins, bilan santé
class SanteProvider with ChangeNotifier {
  final SanteRepository _repository;

  SanteProvider({SanteRepository? repository})
      : _repository = repository ?? SanteRepository();

  bool _isLoadingPesees = false;
  bool _isLoadingSoins = false;
  bool _isLoadingBilan = false;
  bool _isSaving = false;

  List<Pesee> _pesees = [];
  List<SoinAnimal> _soins = [];
  BilanSante? _bilanSante;

  String? _peseesError;
  String? _soinsError;
  String? _bilanError;
  String? _saveError;
  String? _saveSuccess;

  // ── Getters ────────────────────────────────────────────────────────────────
  bool get isLoadingPesees => _isLoadingPesees;
  bool get isLoadingSoins => _isLoadingSoins;
  bool get isLoadingBilan => _isLoadingBilan;
  bool get isSaving => _isSaving;

  List<Pesee> get pesees => _pesees;
  List<SoinAnimal> get soins => _soins;
  BilanSante? get bilanSante => _bilanSante;

  String? get peseesError => _peseesError;
  String? get soinsError => _soinsError;
  String? get bilanError => _bilanError;
  String? get saveError => _saveError;
  String? get saveSuccess => _saveSuccess;

  // ── Chargements ────────────────────────────────────────────────────────────

  Future<void> loadPeseesByAnimal(int animalId) async {
    _isLoadingPesees = true;
    _peseesError = null;
    notifyListeners();

    final result = await _repository.getPeseesByAnimal(animalId);
    if (result.isSuccess && result.data != null) {
      _pesees = result.data!;
    } else {
      _peseesError = result.error;
    }

    _isLoadingPesees = false;
    notifyListeners();
  }

  Future<void> loadSoinsByAnimal(String codeAnimal) async {
    _isLoadingSoins = true;
    _soinsError = null;
    notifyListeners();

    final result = await _repository.getSoinsByAnimal(codeAnimal);
    if (result.isSuccess && result.data != null) {
      _soins = result.data!;
    } else {
      _soinsError = result.error;
    }

    _isLoadingSoins = false;
    notifyListeners();
  }

  Future<void> loadAllSoins() async {
    _isLoadingSoins = true;
    notifyListeners();

    final result = await _repository.getAllSoins();
    if (result.isSuccess && result.data != null) {
      _soins = result.data!;
    }

    _isLoadingSoins = false;
    notifyListeners();
  }

  Future<void> loadBilanSante(int animalId) async {
    _isLoadingBilan = true;
    _bilanError = null;
    notifyListeners();

    final result = await _repository.getBilanSante(animalId);
    if (result.isSuccess && result.data != null) {
      _bilanSante = result.data;
    } else {
      _bilanError = result.error;
    }

    _isLoadingBilan = false;
    notifyListeners();
  }

  // ── Actions ────────────────────────────────────────────────────────────────

  Future<bool> createPesee(PeseeCreate data) async {
    _isSaving = true;
    _saveError = null;
    _saveSuccess = null;
    notifyListeners();

    final result = await _repository.createPesee(data);

    _isSaving = false;
    if (result.isSuccess && result.data != null) {
      _pesees.insert(0, result.data!);
      _saveSuccess = 'Pesée enregistrée avec succès';
      notifyListeners();
      return true;
    } else {
      _saveError = result.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> createSoin(SoinCreate data) async {
    _isSaving = true;
    _saveError = null;
    _saveSuccess = null;
    notifyListeners();

    final result = await _repository.createSoin(data);

    _isSaving = false;
    if (result.isSuccess && result.data != null) {
      _soins.insert(0, result.data!);
      _saveSuccess = 'Soin enregistré avec succès';
      notifyListeners();
      return true;
    } else {
      _saveError = result.error;
      notifyListeners();
      return false;
    }
  }

  void clearMessages() {
    _saveError = null;
    _saveSuccess = null;
    notifyListeners();
  }

  void clearData() {
    _pesees = [];
    _soins = [];
    _bilanSante = null;
    notifyListeners();
  }
}
