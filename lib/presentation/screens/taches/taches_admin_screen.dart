import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/tache_models.dart';
import '../../../data/services/api_service.dart';
import '../../../core/constants/app_constants.dart';
import 'tache_detail_screen.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/audio_recorder_widget.dart';
import '../../widgets/audio_player_widget.dart';
import '../../widgets/assignee_picker_field.dart';

const String _adminBaseUrl = 'http://10.0.2.2:8080';

/// Écran tâches complet — vue Responsable/Admin
/// Équivalent du back-office web : toutes les tâches, validation, création.
class TachesAdminScreen extends StatefulWidget {
  const TachesAdminScreen({super.key});

  @override
  State<TachesAdminScreen> createState() => _TachesAdminScreenState();
}

class _TachesAdminScreenState extends State<TachesAdminScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  final _api = ApiService();

  bool _loading = true;
  List<Tache> _aujourd_hui = [];
  List<Tache> _a_valider = [];
  List<Tache> _a_venir = [];
  List<Tache> _historique = [];
  List<TypeTache> _types = [];
  List<Map<String, dynamic>> _assignables = [];

  Map<String, int> _stats = {
    'aFaire': 0,
    'enCours': 0,
    'enAttenteValidation': 0,
    'validees': 0,
    'invalidees': 0,
  };

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 5, vsync: this);
    _charger();
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  // ── Chargement ─────────────────────────────────────────────────────────────

  Future<void> _charger() async {
    setState(() => _loading = true);
    await Future.wait([
      _fetch('/api/taches/admin/aujourd-hui').then((l) => _aujourd_hui = l),
      _fetch('/api/taches/admin/a-valider').then((l) => _a_valider = l),
      _fetch('/api/taches/admin/a-venir').then((l) => _a_venir = l),
      _fetch('/api/taches/admin/passees').then((l) => _historique = l),
      _fetchStats(),
      _fetchTypes(),
      _fetchAssignables(),
    ]);
    setState(() => _loading = false);
  }

  Future<List<Tache>> _fetch(String endpoint) async {
    final r = await _api.get(endpoint);
    if (r.isSuccess && r.data is List)
      return (r.data as List)
          .map((e) => Tache.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    return [];
  }

  Future<void> _fetchStats() async {
    final r = await _api.get('/api/taches/admin/stats');
    if (r.isSuccess && r.data is Map) {
      final d = r.data as Map;
      _stats = {
        'aFaire': (d['aFaire'] ?? 0) as int,
        'enCours': (d['enCours'] ?? 0) as int,
        'enAttenteValidation': (d['enAttenteValidation'] ?? 0) as int,
        'validees': (d['validees'] ?? 0) as int,
        'invalidees': (d['invalidees'] ?? 0) as int,
      };
    }
  }

  Future<void> _fetchTypes() async {
    final r = await _api.get(AppConstants.typesTachesEndpoint);
    if (r.isSuccess && r.data is List)
      _types = (r.data as List)
          .map((e) => TypeTache.fromJson(Map<String, dynamic>.from(e)))
          .toList();
  }

  Future<void> _fetchAssignables() async {
    final r = await _api.get('/api/taches/assignables');
    if (r.isSuccess && r.data is List)
      _assignables = List<Map<String, dynamic>>.from(r.data as List);
  }

  // ── Valider / Invalider ────────────────────────────────────────────────────

  Future<void> _valider(AssignationTache a) async {
    final comment = await _demanderCommentaire(
      required: false,
      titre: 'Valider la tâche',
    );
    if (comment == null) return;
    final r = await _api.post(
      '/api/taches/assignations/${a.id}/valider',
      body: {'commentaire': comment},
    );
    if (!mounted) return;
    _snack(
      r.isSuccess ? 'Tâche validée ✓' : (r.error ?? 'Erreur'),
      r.isSuccess,
    );
    if (r.isSuccess) _charger();
  }

  Future<void> _invalider(AssignationTache a) async {
    final comment = await _demanderCommentaire(
      required: true,
      titre: 'Refuser la soumission',
    );
    if (comment == null) return;
    final r = await _api.post(
      '/api/taches/assignations/${a.id}/invalider',
      body: {'commentaire': comment},
    );
    if (!mounted) return;
    _snack(r.isSuccess ? 'Tâche refusée' : (r.error ?? 'Erreur'), r.isSuccess);
    if (r.isSuccess) _charger();
  }

  Future<String?> _demanderCommentaire({
    required bool required,
    required String titre,
  }) async {
    final ctrl = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(titre),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: required
                ? 'Motif obligatoire…'
                : 'Commentaire (optionnel)…',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: FarmColors.primaryGreen,
            ),
            onPressed: () {
              if (required && ctrl.text.trim().isEmpty) return;
              Navigator.pop(context, ctrl.text.trim());
            },
            child: const Text(
              'Confirmer',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  // ── Créer tâche ────────────────────────────────────────────────────────────

  Future<void> _creerTache() async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          _TacheFormSheet(api: _api, types: _types, assignables: _assignables),
    );
    if (result == true) _charger();
  }

  // ── Supprimer tâche ────────────────────────────────────────────────────────

  Future<void> _supprimer(Tache t) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Supprimer la tâche ?'),
        content: Text('« ${t.titre} » sera supprimée définitivement.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final r = await _api.delete('/api/taches/${t.id}');
    if (!mounted) return;
    _snack(
      r.isSuccess ? 'Tâche supprimée' : (r.error ?? 'Erreur'),
      r.isSuccess,
    );
    if (r.isSuccess) _charger();
  }

  void _snack(String msg, bool ok) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: ok ? FarmColors.success : FarmColors.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final email = context.read<AuthProvider>().profile?.email ?? '';

    return Scaffold(
      backgroundColor: FarmColors.background,
      appBar: AppBar(
        title: const Text('Gestion des tâches'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _charger),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(96),
          child: Column(
            children: [
              // Stats
              if (!_loading) _statsBar(),
              // Tabs
              TabBar(
                controller: _tab,
                isScrollable: true,
                tabs: [
                  _badge('Aujourd\'hui', _aujourd_hui.length),
                  _badge('À valider', _a_valider.length, color: Colors.orange),
                  Tab(text: 'À venir'),
                  Tab(text: 'Historique'),
                  Tab(text: 'Types'),
                ],
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _creerTache,
        backgroundColor: FarmColors.primaryGreen,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tab,
              children: [
                _listeTaches(_aujourd_hui, email, showActions: true),
                _listeAValider(_a_valider, email),
                _listeTaches(_a_venir, email, showActions: true),
                _listeTaches(_historique, email, showActions: false),
                _listeTypes(),
              ],
            ),
    );
  }

  // ── Stats bar ─────────────────────────────────────────────────────────────

  Widget _statsBar() => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
    child: Row(
      children: [
        _statChip('À faire', _stats['aFaire']!, Colors.grey),
        _statChip('En cours', _stats['enCours']!, Colors.blue),
        _statChip('À valider', _stats['enAttenteValidation']!, Colors.orange),
        _statChip('Validées', _stats['validees']!, Colors.green),
        _statChip('Invalidées', _stats['invalidees']!, Colors.red),
      ],
    ),
  );

  Widget _statChip(String label, int count, Color color) => Container(
    margin: const EdgeInsets.only(right: 8),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: color.withOpacity(.1),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: color.withOpacity(.3)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$count',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: color,
            fontSize: 15,
          ),
        ),
        const SizedBox(width: 5),
        Text(label, style: TextStyle(fontSize: 11, color: color)),
      ],
    ),
  );

  Tab _badge(String label, int count, {Color color = Colors.blue}) => Tab(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label),
        if (count > 0) ...[
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$count',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ],
    ),
  );

  // ── Liste tâches ───────────────────────────────────────────────────────────

  Widget _listeTaches(
    List<Tache> taches,
    String email, {
    required bool showActions,
  }) {
    if (taches.isEmpty) return _empty('Aucune tâche');
    return RefreshIndicator(
      onRefresh: _charger,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 80),
        itemCount: taches.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (_, i) => _TacheCard(
          tache: taches[i],
          showActions: showActions,
          onTap: () => _ouvrirDetail(taches[i], email),
          onDelete: showActions ? () => _supprimer(taches[i]) : null,
        ),
      ),
    );
  }

  // ── Liste À valider ────────────────────────────────────────────────────────

  Widget _listeAValider(List<Tache> taches, String email) {
    if (taches.isEmpty) return _empty('Aucune soumission en attente');
    return RefreshIndicator(
      onRefresh: _charger,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 80),
        itemCount: taches.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) {
          final t = taches[i];
          return Column(
            children: t.assignations
                .where((a) => a.statut == StatutTache.enAttenteValidation)
                .map(
                  (a) => _ValidationCard(
                    tache: t,
                    assignation: a,
                    onValider: () => _valider(a),
                    onInvalider: () => _invalider(a),
                    onOuvrirDetail: () => _ouvrirDetail(t, email),
                  ),
                )
                .toList(),
          );
        },
      ),
    );
  }

  // ── Types de tâches ────────────────────────────────────────────────────────

  Widget _listeTypes() {
    if (_types.isEmpty) return _empty('Aucun type de tâche');
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: _types.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, i) {
        final t = _types[i];
        final color = _hexColor(t.couleur);
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(.04), blurRadius: 6),
            ],
          ),
          child: ListTile(
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.label_outline,
                color: Colors.white,
                size: 20,
              ),
            ),
            title: Text(
              t.nom,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: t.description.isNotEmpty
                ? Text(t.description, style: const TextStyle(fontSize: 12))
                : null,
          ),
        );
      },
    );
  }

  void _ouvrirDetail(Tache t, String email) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TacheDetailScreen(tache: t, userEmail: email),
      ),
    ).then((_) => _charger());
  }

  Widget _empty(String msg) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.inbox_outlined, size: 52, color: Colors.grey.shade400),
        const SizedBox(height: 10),
        Text(msg, style: TextStyle(color: Colors.grey.shade500)),
      ],
    ),
  );

  Color _hexColor(String hex) {
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return FarmColors.primaryGreen;
    }
  }
}

// ── Card tâche simple ─────────────────────────────────────────────────────────

class _TacheCard extends StatelessWidget {
  final Tache tache;
  final bool showActions;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  const _TacheCard({
    required this.tache,
    required this.showActions,
    required this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final t = tache;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(.04), blurRadius: 6),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    t.titre,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
                _StatutBadge(t.statutGlobal),
                if (showActions && onDelete != null) ...[
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: onDelete,
                    child: const Icon(
                      Icons.delete_outline,
                      size: 18,
                      color: Colors.red,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.access_time, size: 13, color: Colors.grey.shade500),
                const SizedBox(width: 4),
                Text(
                  '${t.dateEcheance.day.toString().padLeft(2, '0')}/${t.dateEcheance.month.toString().padLeft(2, '0')} ${t.dateEcheance.hour.toString().padLeft(2, '0')}h${t.dateEcheance.minute.toString().padLeft(2, '0')}',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                const SizedBox(width: 12),
                _PrioriteBadge(t.priorite),
                if (t.assignations.isNotEmpty) ...[
                  const Spacer(),
                  ...t.assignations
                      .take(3)
                      .map(
                        (a) => Container(
                          width: 24,
                          height: 24,
                          margin: const EdgeInsets.only(left: 3),
                          decoration: const BoxDecoration(
                            color: FarmColors.primaryGreen,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              a.assignee.initiales,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Card validation ───────────────────────────────────────────────────────────

class _ValidationCard extends StatelessWidget {
  final Tache tache;
  final AssignationTache assignation;
  final VoidCallback onValider;
  final VoidCallback onInvalider;
  final VoidCallback onOuvrirDetail;

  const _ValidationCard({
    required this.tache,
    required this.assignation,
    required this.onValider,
    required this.onInvalider,
    required this.onOuvrirDetail,
  });

  @override
  Widget build(BuildContext context) {
    final a = assignation;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border(left: BorderSide(color: Colors.orange, width: 4)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(.04), blurRadius: 6),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Titre + priorité
            Row(
              children: [
                Expanded(
                  child: Text(
                    tache.titre,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                _PrioriteBadge(tache.priorite),
              ],
            ),
            const SizedBox(height: 8),
            // Ouvrier + date soumission
            Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: FarmColors.primaryGreen,
                  child: Text(
                    a.assignee.initiales,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        a.assignee.nomComplet,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      if (a.dateSoumission != null)
                        Text(
                          'Soumis le ${a.dateSoumission!.day.toString().padLeft(2, '0')}/${a.dateSoumission!.month.toString().padLeft(2, '0')} à ${a.dateSoumission!.hour.toString().padLeft(2, '0')}h${a.dateSoumission!.minute.toString().padLeft(2, '0')}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            if (a.commentaireOuvrier != null) ...[
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '"${a.commentaireOuvrier}"',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.blue.shade700,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
            // Preuves (photos + audios)
            if (a.preuves.isNotEmpty) ...[
              const SizedBox(height: 8),
              // Photos
              ...a.preuves
                  .where((p) => !p.urlFichier.endsWith('.m4a'))
                  .map(
                    (p) => GestureDetector(
                      onTap: () => _ouvrirImage(
                        context,
                        '$_adminBaseUrl${p.urlFichier}',
                      ),
                      child: Container(
                        width: 56,
                        height: 56,
                        margin: const EdgeInsets.only(right: 6, bottom: 6),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          image: DecorationImage(
                            image: NetworkImage(
                              '$_adminBaseUrl${p.urlFichier}',
                            ),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  ),
              // Audios — player compact pour chaque fichier .m4a
              ...a.preuves
                  .where((p) => p.urlFichier.endsWith('.m4a'))
                  .map(
                    (p) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: AudioPlayerWidget(
                        audioUrl: '$_adminBaseUrl${p.urlFichier}',
                        label: 'Message vocal de l\'ouvrier',
                        color: Colors.orange.shade700,
                      ),
                    ),
                  ),
            ] else
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'Aucune preuve jointe',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade400),
                ),
              ),
            const SizedBox(height: 12),
            // Boutons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onInvalider,
                    icon: const Icon(Icons.close, size: 16, color: Colors.red),
                    label: const Text(
                      'Refuser',
                      style: TextStyle(color: Colors.red),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.red),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onValider,
                    icon: const Icon(
                      Icons.check,
                      size: 16,
                      color: Colors.white,
                    ),
                    label: const Text(
                      'Valider',
                      style: TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: FarmColors.success,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _ouvrirImage(BuildContext context, String url) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        child: InteractiveViewer(
          child: Image.network(url, fit: BoxFit.contain),
        ),
      ),
    );
  }
}

// ── Badges ────────────────────────────────────────────────────────────────────

class _StatutBadge extends StatelessWidget {
  final StatutTache statut;

  const _StatutBadge(this.statut);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: statut.color.withOpacity(.12),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: statut.color.withOpacity(.3)),
    ),
    child: Text(
      statut.label,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: statut.color,
      ),
    ),
  );
}

class _PrioriteBadge extends StatelessWidget {
  final PrioriteTache priorite;

  const _PrioriteBadge(this.priorite);

  @override
  Widget build(BuildContext context) => Text(
    priorite.label,
    style: TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w600,
      color: priorite.color,
    ),
  );
}

// ── Formulaire création tâche ─────────────────────────────────────────────────

class _TacheFormSheet extends StatefulWidget {
  final ApiService api;
  final List<TypeTache> types;
  final List<Map<String, dynamic>> assignables;

  const _TacheFormSheet({
    required this.api,
    required this.types,
    required this.assignables,
  });

  @override
  State<_TacheFormSheet> createState() => _TacheFormSheetState();
}

class _TacheFormSheetState extends State<_TacheFormSheet> {
  final _titreCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  DateTime _echeance = DateTime.now().add(const Duration(days: 1));
  String _priorite = 'NORMALE';
  String _recurrence = 'UNIQUE';
  int? _typeId;
  List<int> _assigneeIds = [];
  bool _saving = false;
  File? _audioInstruction; // audio optionnel en langue locale

  final _priorites = ['HAUTE', 'NORMALE', 'BASSE'];
  final _recurrences = ['UNIQUE', 'QUOTIDIENNE', 'HEBDOMADAIRE', 'MENSUELLE'];

  @override
  void dispose() {
    _titreCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _choisirDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _echeance,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (d == null) return;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_echeance),
    );
    if (t == null) return;
    setState(
      () => _echeance = DateTime(d.year, d.month, d.day, t.hour, t.minute),
    );
  }

  Future<void> _sauvegarder() async {
    if (_titreCtrl.text.trim().isEmpty || _assigneeIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Titre et assignés sont obligatoires'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    setState(() => _saving = true);
    final r = await widget.api.post(
      AppConstants.tachesEndpoint,
      body: {
        'titre': _titreCtrl.text.trim(),
        'description': _descCtrl.text.trim(),
        'typeTacheId': _typeId,
        'priorite': _priorite,
        'dateEcheance': _echeance.toIso8601String(),
        'recurrence': _recurrence,
        'joursRecurrence': null,
        'batiment': null,
        'box': null,
        'notes': null,
        'assigneeIds': _assigneeIds,
      },
    );
    setState(() => _saving = false);
    if (!mounted) return;
    if (r.isSuccess) {
      // Upload audio d'instruction si enregistré
      if (_audioInstruction != null && r.data is Map) {
        final tacheId = (r.data as Map)['id'];
        if (tacheId != null) {
          await widget.api.uploadFile(
            '/api/taches/$tacheId/audio',
            file: _audioInstruction!,
            fieldName: 'file',
          );
        }
      }
      if (mounted) Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(r.error ?? 'Erreur'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Nouvelle tâche',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),

            // Titre
            TextField(
              controller: _titreCtrl,
              decoration: InputDecoration(
                labelText: 'Titre *',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Description
            TextField(
              controller: _descCtrl,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Priorité + Récurrence
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _priorite,
                    decoration: InputDecoration(
                      labelText: 'Priorité',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    items: _priorites
                        .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                        .toList(),
                    onChanged: (v) => setState(() => _priorite = v!),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _recurrence,
                    decoration: InputDecoration(
                      labelText: 'Récurrence',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    items: _recurrences
                        .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                        .toList(),
                    onChanged: (v) => setState(() => _recurrence = v!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Date échéance
            InkWell(
              onTap: _choisirDate,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 13,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 18,
                      color: FarmColors.primaryGreen,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Échéance : ${_echeance.day.toString().padLeft(2, '0')}/${_echeance.month.toString().padLeft(2, '0')}/${_echeance.year} ${_echeance.hour.toString().padLeft(2, '0')}h${_echeance.minute.toString().padLeft(2, '0')}',
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Audio instruction optionnel (langue locale)
            AudioRecorderWidget(
              hint: 'Message vocal optionnel pour l\'ouvrier',
              onRecorded: (f) => setState(() => _audioInstruction = f),
              onCleared: () => setState(() => _audioInstruction = null),
            ),
            const SizedBox(height: 12),

            // Assignés — sélecteur avec recherche
            AssigneePickerField(
              assignables: widget.assignables,
              selectedIds: _assigneeIds,
              onChanged: (ids) => setState(() => _assigneeIds = ids),
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saving ? null : _sauvegarder,
                style: ElevatedButton.styleFrom(
                  backgroundColor: FarmColors.primaryGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Créer la tâche'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
