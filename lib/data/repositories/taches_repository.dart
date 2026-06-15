import 'dart:io';
import '../models/tache_models.dart';
import '../services/api_service.dart';
import '../../core/constants/app_constants.dart';

class TachesRepository {
  final ApiService _api;
  TachesRepository({ApiService? api}) : _api = api ?? ApiService();

  // ── Mes tâches ──────────────────────────────────────────────────────────────

  Future<ApiResult<List<Tache>>> mesTachesAujourdhui() =>
      _fetchList('${AppConstants.tachesEndpoint}/moi/aujourd-hui');

  Future<ApiResult<List<Tache>>> mesTachesAVenir() =>
      _fetchList('${AppConstants.tachesEndpoint}/moi/a-venir');

  Future<ApiResult<List<Tache>>> monHistorique() =>
      _fetchList('${AppConstants.tachesEndpoint}/moi/historique');

  // ── Actions ouvrier ─────────────────────────────────────────────────────────

  Future<ApiResult<AssignationTache>> demarrer(int assignationId) async {
    final r = await _api.post('${AppConstants.tachesEndpoint}/assignations/$assignationId/demarrer');
    return _mapAssignation(r);
  }

  Future<ApiResult<AssignationTache>> soumettre(int assignationId, String? commentaire) async {
    final r = await _api.post('${AppConstants.tachesEndpoint}/assignations/$assignationId/soumettre',
        body: {'commentaireOuvrier': commentaire});
    return _mapAssignation(r);
  }

  Future<ApiResult<dynamic>> uploadPreuve(int assignationId, File file) async {
    return _api.uploadFile(
      '${AppConstants.tachesEndpoint}/assignations/$assignationId/preuves',
      file: file,
      fieldName: 'file',
    );
  }

  // ── Types ────────────────────────────────────────────────────────────────────

  Future<ApiResult<List<TypeTache>>> getTypes() async {
    final r = await _api.get(AppConstants.typesTachesEndpoint);
    if (!r.isSuccess || r.data == null) return ApiResult.error(r.error ?? 'Erreur');
    final list = (r.data as List).map((e) => TypeTache.fromJson(Map<String, dynamic>.from(e))).toList();
    return ApiResult.success(list);
  }

  // ── Helpers ──────────────────────────────────────────────────────────────────

  Future<ApiResult<List<Tache>>> _fetchList(String endpoint) async {
    final r = await _api.get(endpoint);
    if (!r.isSuccess || r.data == null) return ApiResult.error(r.error ?? 'Erreur');
    final list = (r.data as List).map((e) => Tache.fromJson(Map<String, dynamic>.from(e))).toList();
    return ApiResult.success(list);
  }

  ApiResult<AssignationTache> _mapAssignation(ApiResult<dynamic> r) {
    if (!r.isSuccess || r.data == null) return ApiResult.error(r.error ?? 'Erreur');
    return ApiResult.success(AssignationTache.fromJson(Map<String, dynamic>.from(r.data as Map)));
  }
}
