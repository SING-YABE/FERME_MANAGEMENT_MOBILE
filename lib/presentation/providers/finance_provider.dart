import 'package:flutter/foundation.dart';
import '../../data/models/finance_models.dart';
import '../../data/repositories/finance_repository.dart';

/// Provider finances
///
/// Gère : synthèse financière, liste dépenses, stats dépenses
class FinanceProvider with ChangeNotifier {
  final FinanceRepository _repository;

  FinanceProvider({FinanceRepository? repository})
      : _repository = repository ?? FinanceRepository();

  bool _isLoadingSynthese = false;
  bool _isLoadingDepenses = false;
  bool _isLoadingSummary = false;

  SyntheseFinanciere? _synthese;
  List<Depense> _depenses = [];
  DepenseSummary? _depenseSummary;
  List<TypeDepense> _typeDepenses = [];

  String? _syntheseError;
  String? _depensesError;

  // ── Getters ────────────────────────────────────────────────────────────────
  bool get isLoadingSynthese => _isLoadingSynthese;
  bool get isLoadingDepenses => _isLoadingDepenses;
  bool get isLoadingSummary => _isLoadingSummary;
  bool get isLoadingAny =>
      _isLoadingSynthese || _isLoadingDepenses || _isLoadingSummary;

  SyntheseFinanciere? get synthese => _synthese;
  List<Depense> get depenses => _depenses;
  DepenseSummary? get depenseSummary => _depenseSummary;
  List<TypeDepense> get typeDepenses => _typeDepenses;

  String? get syntheseError => _syntheseError;
  String? get depensesError => _depensesError;

  // ── Chargements ────────────────────────────────────────────────────────────

  Future<void> loadSynthese() async {
    _isLoadingSynthese = true;
    _syntheseError = null;
    notifyListeners();

    final result = await _repository.getSynthese();
    if (result.isSuccess && result.data != null) {
      _synthese = result.data;
    } else {
      _syntheseError = result.error;
    }

    _isLoadingSynthese = false;
    notifyListeners();
  }

  Future<void> loadDepenses({int? typeDepenseId}) async {
    _isLoadingDepenses = true;
    _depensesError = null;
    notifyListeners();

    final result =
        await _repository.getDepenses(typeDepenseId: typeDepenseId);
    if (result.isSuccess && result.data != null) {
      _depenses = result.data!;
    } else {
      _depensesError = result.error;
    }

    _isLoadingDepenses = false;
    notifyListeners();
  }

  Future<void> loadDepensesSummary() async {
    _isLoadingSummary = true;
    notifyListeners();

    final result = await _repository.getDepensesSummary();
    if (result.isSuccess && result.data != null) {
      _depenseSummary = result.data;
    }

    _isLoadingSummary = false;
    notifyListeners();
  }

  Future<void> loadTypeDepenses() async {
    final result = await _repository.getTypeDepenses();
    if (result.isSuccess && result.data != null) {
      _typeDepenses = result.data!;
      notifyListeners();
    }
  }

  Future<void> loadAll() async {
    await Future.wait([
      loadSynthese(),
      loadDepenses(),
      loadDepensesSummary(),
      loadTypeDepenses(),
    ]);
  }
}
