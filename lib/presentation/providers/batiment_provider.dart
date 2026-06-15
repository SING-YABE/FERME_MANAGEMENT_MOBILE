import 'package:flutter/foundation.dart';
import '../../data/models/batiment_models.dart';
import '../../data/repositories/batiment_repository.dart';

/// Provider des bâtiments et boxes
///
/// Gère : liste bâtiments, liste boxes, CRUD complet
class BatimentProvider with ChangeNotifier {
  final BatimentRepository _repository;

  BatimentProvider({BatimentRepository? repository})
      : _repository = repository ?? BatimentRepository();

  bool _isLoading = false;
  bool _isLoadingBoxes = false;
  String? _error;

  List<Batiment> _batiments = [];
  List<Box> _boxes = [];
  int? _selectedBatimentId;

  // ── Getters ────────────────────────────────────────────────────────────────
  bool get isLoading => _isLoading;
  bool get isLoadingBoxes => _isLoadingBoxes;
  String? get error => _error;

  List<Batiment> get batiments => _batiments;
  List<Box> get boxes => _boxes;
  int? get selectedBatimentId => _selectedBatimentId;

  List<Box> boxesForBatiment(int batimentId) =>
      _boxes.where((b) => b.batimentId == batimentId).toList();

  // ── Chargements ────────────────────────────────────────────────────────────

  Future<void> loadBatiments() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _repository.getBatiments();
    if (result.isSuccess && result.data != null) {
      _batiments = result.data!;
    } else {
      _error = result.error;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadBoxes() async {
    _isLoadingBoxes = true;
    notifyListeners();

    final result = await _repository.getBoxes();
    if (result.isSuccess && result.data != null) {
      _boxes = result.data!;
    }

    _isLoadingBoxes = false;
    notifyListeners();
  }

  Future<void> loadBoxesByBatiment(int batimentId) async {
    _isLoadingBoxes = true;
    _selectedBatimentId = batimentId;
    notifyListeners();

    final result = await _repository.getBoxesByBatiment(batimentId);
    if (result.isSuccess && result.data != null) {
      // Merge: replace boxes for this batiment
      _boxes = [
        ..._boxes.where((b) => b.batimentId != batimentId),
        ...result.data!,
      ];
    }

    _isLoadingBoxes = false;
    notifyListeners();
  }

  Future<void> loadAll() async {
    await Future.wait([loadBatiments(), loadBoxes()]);
  }

  // ── CRUD Bâtiments ─────────────────────────────────────────────────────────

  Future<Batiment?> createBatiment(String nom, String localisation) async {
    final result = await _repository.createBatiment(
      Batiment(id: 0, nom: nom, localisation: localisation),
    );
    if (result.isSuccess && result.data != null) {
      _batiments = [..._batiments, result.data!];
      notifyListeners();
      return result.data;
    }
    return null;
  }

  Future<Batiment?> updateBatiment(int id, String nom, String localisation) async {
    final result = await _repository.updateBatiment(
      id,
      Batiment(id: id, nom: nom, localisation: localisation),
    );
    if (result.isSuccess && result.data != null) {
      _batiments = _batiments
          .map((b) => b.id == id ? result.data! : b)
          .toList();
      notifyListeners();
      return result.data;
    }
    return null;
  }

  Future<bool> deleteBatiment(int id) async {
    final result = await _repository.deleteBatiment(id);
    if (result.isSuccess) {
      _batiments = _batiments.where((b) => b.id != id).toList();
      _boxes = _boxes.where((b) => b.batimentId != id).toList();
      notifyListeners();
      return true;
    }
    return false;
  }

  // ── CRUD Boxes ─────────────────────────────────────────────────────────────

  Future<Box?> createBox(int numero, int capaciteMax, int batimentId) async {
    final result = await _repository.createBox(numero, capaciteMax, batimentId);
    if (result.isSuccess && result.data != null) {
      _boxes = [..._boxes, result.data!];
      notifyListeners();
      return result.data;
    }
    return null;
  }

  Future<bool> deleteBox(int id) async {
    final result = await _repository.deleteBox(id);
    if (result.isSuccess) {
      _boxes = _boxes.where((b) => b.id != id).toList();
      notifyListeners();
      return true;
    }
    return false;
  }

  void clear() {
    _batiments = [];
    _boxes = [];
    _error = null;
    notifyListeners();
  }
}
