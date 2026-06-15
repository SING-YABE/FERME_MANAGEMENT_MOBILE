import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/taches_provider.dart';
import '../../providers/auth_provider.dart';
import '../../../data/models/tache_models.dart';
import '../../../core/theme/app_theme.dart';
import 'tache_detail_screen.dart';

class TachesScreen extends StatefulWidget {
  const TachesScreen({super.key});
  @override
  State<TachesScreen> createState() => _TachesScreenState();
}

class _TachesScreenState extends State<TachesScreen> with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TachesProvider>().chargerTout();
    });
  }

  @override
  void dispose() { _tabs.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FarmColors.background,
      appBar: AppBar(
        title: const Text('Mes tâches'),
        bottom: TabBar(
          controller: _tabs,
          tabs: [
            _buildTab('Aujourd\'hui', Icons.today),
            _buildTab('À venir',     Icons.calendar_month),
            _buildTab('Historique',  Icons.history),
          ],
        ),
      ),
      body: Consumer<TachesProvider>(
        builder: (ctx, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          return TabBarView(
            controller: _tabs,
            children: [
              _TachesListe(taches: provider.tachesJour,   vide: 'Aucune tâche pour aujourd\'hui 🎉'),
              _TachesListe(taches: provider.tachesAVenir, vide: 'Aucune tâche planifiée'),
              _TachesListe(taches: provider.historique,   vide: 'Aucun historique'),
            ],
          );
        },
      ),
    );
  }

  Tab _buildTab(String label, IconData icon) =>
      Tab(child: Row(mainAxisSize: MainAxisSize.min,
        children: [Icon(icon, size: 16), const SizedBox(width: 6), Text(label)]));
}

// ── Liste de tâches ────────────────────────────────────────────────────────────

class _TachesListe extends StatelessWidget {
  final List<Tache> taches;
  final String vide;
  const _TachesListe({required this.taches, required this.vide});

  @override
  Widget build(BuildContext context) {
    if (taches.isEmpty) {
      return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.inbox_outlined, size: 56, color: Colors.grey),
        const SizedBox(height: 12),
        Text(vide, style: const TextStyle(color: Colors.grey)),
      ]));
    }
    return RefreshIndicator(
      onRefresh: () => context.read<TachesProvider>().chargerTout(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: taches.length,
        itemBuilder: (ctx, i) => _TacheCard(tache: taches[i]),
      ),
    );
  }
}

// ── Carte tâche ─────────────────────────────────────────────────────────────────

class _TacheCard extends StatelessWidget {
  final Tache tache;
  const _TacheCard({required this.tache});

  @override
  Widget build(BuildContext context) {
    final auth    = context.read<AuthProvider>();
    final userEmail = auth.profile?.email ?? '';
    final monAssig  = tache.monAssignation(userEmail);
    final statut    = monAssig?.statut ?? tache.statutGlobal;

    return GestureDetector(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => TacheDetailScreen(tache: tache, userEmail: userEmail))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: const Offset(0,4))],
          border: Border(left: BorderSide(color: statut.color, width: 4)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            // En-tête
            Row(children: [
              Expanded(child: Text(tache.titre,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15))),
              _StatutChip(statut: statut),
            ]),
            const SizedBox(height: 6),

            // Type + priorité
            Row(children: [
              if (tache.typeTache != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: tache.typeTache!.flutterColor.withOpacity(.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(tache.typeTache!.nom,
                    style: TextStyle(color: tache.typeTache!.flutterColor, fontSize: 11, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(width: 8),
              ],
              Text(tache.priorite.label, style: TextStyle(fontSize: 12, color: tache.priorite.color, fontWeight: FontWeight.w500)),
            ]),
            const SizedBox(height: 8),

            // Infos
            Row(children: [
              const Icon(Icons.access_time, size: 14, color: Colors.grey),
              const SizedBox(width: 4),
              Text(_formatDate(tache.dateEcheance), style: const TextStyle(fontSize: 12, color: Colors.grey)),
              if (tache.batiment != null) ...[
                const SizedBox(width: 12),
                const Icon(Icons.home_outlined, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Text(tache.batiment!, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ]),

            // Alerte si invalidée
            if (monAssig?.statut == StatutTache.invalidee && monAssig?.commentaireValidateur != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red.shade50, borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Icon(Icons.warning_amber, color: Colors.red, size: 16),
                  const SizedBox(width: 6),
                  Expanded(child: Text(monAssig!.commentaireValidateur!,
                    style: const TextStyle(color: Colors.red, fontSize: 12))),
                ]),
              ),
            ],
          ]),
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) =>
      '${dt.day.toString().padLeft(2,'0')}/${dt.month.toString().padLeft(2,'0')} ${dt.hour.toString().padLeft(2,'0')}h${dt.minute.toString().padLeft(2,'0')}';
}

class _StatutChip extends StatelessWidget {
  final StatutTache statut;
  const _StatutChip({required this.statut});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: statut.color.withOpacity(.15), borderRadius: BorderRadius.circular(12)),
    child: Text(statut.label, style: TextStyle(color: statut.color, fontSize: 11, fontWeight: FontWeight.w600)),
  );
}
