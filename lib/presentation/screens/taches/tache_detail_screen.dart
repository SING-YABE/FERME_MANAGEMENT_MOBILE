import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../providers/taches_provider.dart';
import '../../../data/models/tache_models.dart';
import '../../../core/theme/app_theme.dart';
import '../../widgets/audio_player_widget.dart';
import '../../widgets/audio_recorder_widget.dart';

const String _baseUrl = 'http://10.0.2.2:8080';

class TacheDetailScreen extends StatefulWidget {
  final Tache tache;
  final String userEmail;

  const TacheDetailScreen({
    super.key,
    required this.tache,
    required this.userEmail,
  });

  @override
  State<TacheDetailScreen> createState() => _TacheDetailScreenState();
}

class _TacheDetailScreenState extends State<TacheDetailScreen> {
  final _picker = ImagePicker();
  final _commentCtrl = TextEditingController();
  final List<File> _photosLocales = [];
  bool _uploading = false;
  File? _audioProof; // audio optionnel de l'ouvrier en soumettant

  AssignationTache? get _monAssig =>
      widget.tache.monAssignation(widget.userEmail);

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  // ── Actions ──────────────────────────────────────────────────────────────────

  Future<void> _demarrer() async {
    if (_monAssig == null) return;
    final provider = context.read<TachesProvider>();
    final ok = await provider.demarrer(_monAssig!.id);
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
      _showSnack('Tâche démarrée ✓', Colors.blue);
    } else {
      _showSnack(
        provider.errorMsg ?? 'Erreur lors du démarrage de la tâche',
        Colors.red,
      );
    }
  }

  Future<void> _ajouterPhoto() async {
    final src = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.camera_alt),
            title: const Text('Prendre une photo'),
            onTap: () => Navigator.pop(context, ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library),
            title: const Text('Choisir dans la galerie'),
            onTap: () => Navigator.pop(context, ImageSource.gallery),
          ),
        ],
      ),
    );
    if (src == null) return;
    final xfile = await _picker.pickImage(source: src, imageQuality: 70);
    if (xfile == null) return;

    setState(() {
      _uploading = true;
    });
    final ok = await context.read<TachesProvider>().uploadPreuve(
      _monAssig!.id,
      File(xfile.path),
    );
    setState(() {
      _uploading = false;
      if (ok) _photosLocales.add(File(xfile.path));
    });
    if (ok) _showSnack('Photo ajoutée', Colors.green);
  }

  Future<void> _soumettre() async {
    if (_monAssig == null) return;
    if ((_monAssig!.preuves.isEmpty) && _photosLocales.isEmpty) {
      _showSnack('Ajoutez au moins une photo comme preuve', Colors.orange);
      return;
    }
    final provider = context.read<TachesProvider>();

    // Upload de l'audio optionnel de l'ouvrier avant soumission
    if (_audioProof != null) {
      await provider.uploadPreuve(_monAssig!.id, _audioProof!);
    }

    final ok = await provider.soumettre(
      _monAssig!.id,
      _commentCtrl.text.trim().isEmpty ? null : _commentCtrl.text.trim(),
    );
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
      _showSnack('Soumission envoyée ✓', Colors.green);
    } else {
      _showSnack(
        provider.errorMsg ?? 'Erreur lors de la soumission',
        Colors.red,
      );
    }
  }

  void _showSnack(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final t = widget.tache;
    final assig = _monAssig;
    final statut = assig?.statut ?? t.statutGlobal;

    return Scaffold(
      backgroundColor: FarmColors.background,
      appBar: AppBar(
        title: Text(t.titre, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Statut + priorité ──
            Row(
              children: [
                _chip(statut.label, statut.color),
                const SizedBox(width: 8),
                _chip(t.priorite.label, t.priorite.color),
                if (t.typeTache != null) ...[
                  const SizedBox(width: 8),
                  _chip(t.typeTache!.nom, t.typeTache!.flutterColor),
                ],
              ],
            ),
            const SizedBox(height: 16),

            // ── Infos ──
            _infoCard([
              _infoRow(Icons.access_time, 'Échéance', _fmtDate(t.dateEcheance)),
              if (t.batiment != null)
                _infoRow(Icons.home_outlined, 'Bâtiment', t.batiment!),
              if (t.box != null) _infoRow(Icons.grid_view, 'Box', t.box!),
              if (t.recurrence != 'UNIQUE')
                _infoRow(Icons.refresh, 'Récurrence', t.recurrence),
            ]),

            // ── Audio instructions (optionnel — langue locale) ──
            if (t.audioInstructionUrl != null) ...[
              const SizedBox(height: 12),
              AudioPlayerWidget(
                audioUrl: '$_baseUrl${t.audioInstructionUrl}',
                label: 'Écouter les instructions',
                color: FarmColors.primaryGreen,
              ),
            ],

            // ── Description ──
            if (t.description.isNotEmpty) ...[
              const SizedBox(height: 12),
              _section('Description'),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  t.description,
                  style: const TextStyle(fontSize: 14),
                ),
              ),
            ],

            // ── Tous les assignés ──
            const SizedBox(height: 16),
            _section('Assignés (${t.assignations.length})'),
            ...t.assignations.map(
              (a) => _AssigneeRow(
                assignation: a,
                isMe: a.assignee.email == widget.userEmail,
              ),
            ),

            // ── Notes ──
            if (t.notes != null && t.notes!.isNotEmpty) ...[
              const SizedBox(height: 12),
              _section('Notes'),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.amber.shade200),
                ),
                child: Text(t.notes!, style: const TextStyle(fontSize: 13)),
              ),
            ],

            // ── Commentaire invalidation ──
            if (assig?.statut == StatutTache.invalidee &&
                assig?.commentaireValidateur != null) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.shade300),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.warning_amber, color: Colors.red, size: 18),
                        SizedBox(width: 6),
                        Text(
                          'Tâche refusée',
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      assig!.commentaireValidateur!,
                      style: TextStyle(
                        color: Colors.red.shade700,
                        fontSize: 13,
                      ),
                    ),
                    if (assig.validateur != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        '— ${assig.validateur!.nomComplet}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],

            // ── Section action ouvrier ──
            if (assig != null) ...[
              const SizedBox(height: 24),
              _section('Mes actions'),
              _buildActionsSection(assig),
            ],

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildActionsSection(AssignationTache assig) {
    switch (assig.statut) {
      case StatutTache.aFaire:
      case StatutTache.invalidee:
        return _ActionCard(
          icon: Icons.play_arrow,
          color: Colors.blue,
          title: 'Démarrer la tâche',
          subtitle: assig.statut == StatutTache.invalidee
              ? 'Tâche à refaire suite au refus du gérant'
              : 'Appuyez pour commencer',
          action: ElevatedButton.icon(
            onPressed: _demarrer,
            icon: const Icon(Icons.play_arrow),
            label: const Text('Démarrer'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
          ),
        );

      case StatutTache.enCours:
        return Column(
          children: [
            // Photos
            _section('Preuves photo'),
            if (assig.preuves.isNotEmpty)
              SizedBox(
                height: 100,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: assig.preuves.length,
                  itemBuilder: (_, i) => _PreuveThumb(
                    url: '$_baseUrl${assig.preuves[i].urlFichier}',
                  ),
                ),
              ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _uploading ? null : _ajouterPhoto,
                icon: _uploading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.add_a_photo),
                label: Text(
                  _uploading ? 'Upload en cours…' : 'Ajouter une photo',
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Audio optionnel de l'ouvrier
            AudioRecorderWidget(
              hint: 'Message vocal optionnel (langue locale)',
              onRecorded: (f) => setState(() => _audioProof = f),
              onCleared:  ()  => setState(() => _audioProof = null),
            ),
            const SizedBox(height: 12),
            // Commentaire
            TextField(
              controller: _commentCtrl,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Commentaire (optionnel)',
                hintText: 'Décrivez brièvement ce que vous avez fait…',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _soumettre,
                icon: const Icon(Icons.send),
                label: const Text('Soumettre pour validation'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: FarmColors.primaryGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        );

      case StatutTache.enAttenteValidation:
        return _ActionCard(
          icon: Icons.hourglass_top,
          color: Colors.orange,
          title: 'En attente de validation',
          subtitle: 'Votre soumission est en cours de révision par le gérant.',
          action: null,
        );

      case StatutTache.validee:
        return _ActionCard(
          icon: Icons.check_circle,
          color: Colors.green,
          title: 'Tâche validée ✓',
          subtitle: assig.commentaireValidateur ?? 'Excellent travail !',
          action: null,
        );

      case StatutTache.expiree:
        return _ActionCard(
          icon: Icons.timer_off,
          color: Colors.red,
          title: 'Tâche expirée',
          subtitle: 'La date limite est dépassée.',
          action: null,
        );
    }
  }

  // ── Helpers visuels ───────────────────────────────────────────────────────────

  Widget _chip(String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: color.withOpacity(.15),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
    ),
  );

  Widget _section(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      title,
      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
    ),
  );

  Widget _infoCard(List<Widget> rows) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
    ),
    padding: const EdgeInsets.all(14),
    child: Column(children: rows),
  );

  Widget _infoRow(IconData icon, String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Icon(icon, size: 16, color: FarmColors.primaryGreen),
        const SizedBox(width: 10),
        Text(
          '$label : ',
          style: const TextStyle(color: Colors.grey, fontSize: 13),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    ),
  );

  String _fmtDate(DateTime dt) =>
      '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}h${dt.minute.toString().padLeft(2, '0')}';
}

// ── Ligne assigné ──────────────────────────────────────────────────────────────

class _AssigneeRow extends StatelessWidget {
  final AssignationTache assignation;
  final bool isMe;

  const _AssigneeRow({required this.assignation, required this.isMe});

  @override
  Widget build(BuildContext context) {
    final a = assignation;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isMe ? FarmColors.primaryGreen.withOpacity(.05) : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: isMe
            ? Border.all(color: FarmColors.primaryGreen.withOpacity(.3))
            : null,
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: isMe
                ? FarmColors.primaryGreen
                : Colors.grey.shade300,
            child: Text(
              a.assignee.initiales,
              style: TextStyle(
                color: isMe ? Colors.white : Colors.grey.shade700,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${a.assignee.nomComplet}${isMe ? ' (moi)' : ''}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                Text(
                  a.assignee.poste,
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: a.statut.color.withOpacity(.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              a.statut.label,
              style: TextStyle(
                color: a.statut.color,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Carte action ──────────────────────────────────────────────────────────────

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final Widget? action;

  const _ActionCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    this.action,
  });

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: color.withOpacity(.08),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: color.withOpacity(.25)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 13, color: Colors.grey),
        ),
        if (action != null) ...[const SizedBox(height: 12), action!],
      ],
    ),
  );
}

// ── Miniature preuve ──────────────────────────────────────────────────────────

class _PreuveThumb extends StatelessWidget {
  final String url;

  const _PreuveThumb({required this.url});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => showDialog(
      context: context,
      builder: (_) => Dialog(child: Image.network(url, fit: BoxFit.contain)),
    ),
    child: Container(
      width: 90,
      height: 90,
      margin: const EdgeInsets.only(right: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        image: DecorationImage(image: NetworkImage(url), fit: BoxFit.cover),
      ),
    ),
  );
}
