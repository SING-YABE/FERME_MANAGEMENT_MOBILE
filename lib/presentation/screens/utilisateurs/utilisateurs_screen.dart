import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/services/api_service.dart';

/// Écran gestion des utilisateurs — Responsable / Admin uniquement
class UtilisateursScreen extends StatefulWidget {
  const UtilisateursScreen({super.key});

  @override
  State<UtilisateursScreen> createState() => _UtilisateursScreenState();
}

class _UtilisateursScreenState extends State<UtilisateursScreen> {
  final _api = ApiService();
  bool _loading = true;
  List<Map<String, dynamic>> _users = [];
  List<Map<String, dynamic>> _roles = [];

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    setState(() => _loading = true);
    final r1 = await _api.get('/api/admin/utilisateurs');
    final r2 = await _api.get('/api/admin/roles');
    setState(() {
      _loading = false;
      if (r1.isSuccess && r1.data is List)
        _users = List<Map<String, dynamic>>.from(r1.data as List);
      if (r2.isSuccess && r2.data is List)
        _roles = List<Map<String, dynamic>>.from(r2.data as List);
    });
  }

  // ── Créer / Modifier utilisateur ──────────────────────────────────────────

  Future<void> _ouvrirFormulaire([Map<String, dynamic>? user]) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _UserFormSheet(api: _api, user: user, roles: _roles),
    );
    if (result == true) _charger();
  }

  // ── Supprimer ─────────────────────────────────────────────────────────────

  Future<void> _supprimer(Map<String, dynamic> user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text('Supprimer ${user['prenom']} ${user['nom']} ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final r = await _api.delete('/api/utilisateurs/${user['idUtilisateur']}');
    if (!mounted) return;
    _snack(r.isSuccess ? 'Utilisateur supprimé' : (r.error ?? 'Erreur'), r.isSuccess);
    if (r.isSuccess) _charger();
  }

  void _snack(String msg, bool ok) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: ok ? FarmColors.success : FarmColors.error,
      behavior: SnackBarBehavior.floating,
    ));
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FarmColors.background,
      appBar: AppBar(
        title: const Text('Utilisateurs'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _charger),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _ouvrirFormulaire(),
        backgroundColor: FarmColors.primaryGreen,
        icon: const Icon(Icons.person_add_outlined, color: Colors.white),
        label: const Text('Nouvel utilisateur', style: TextStyle(color: Colors.white)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _users.isEmpty
              ? const Center(
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.people_outline, size: 56, color: Colors.grey),
                    SizedBox(height: 12),
                    Text('Aucun utilisateur', style: TextStyle(color: Colors.grey)),
                  ]),
                )
              : RefreshIndicator(
                  onRefresh: _charger,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                    itemCount: _users.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => _UserCard(
                      user: _users[i],
                      onEdit:   () => _ouvrirFormulaire(_users[i]),
                      onDelete: () => _supprimer(_users[i]),
                    ),
                  ),
                ),
    );
  }
}

// ── Card utilisateur ──────────────────────────────────────────────────────────

class _UserCard extends StatelessWidget {
  final Map<String, dynamic> user;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _UserCard({required this.user, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final nom     = '${user['prenom'] ?? ''} ${user['nom'] ?? ''}'.trim();
    final email   = user['email'] ?? '';
    final role    = user['role']?['nom'] ?? 'Aucun rôle';
    final poste   = user['poste'] ?? '';
    final initials = nom.isNotEmpty
        ? nom.trim().split(' ').take(2).map((s) => s[0].toUpperCase()).join()
        : '?';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(.04), blurRadius: 8)],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: FarmColors.primaryGreen,
          child: Text(initials, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
        title: Text(nom, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(email, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 4),
            Row(children: [
              Flexible(fit: FlexFit.loose, child: _RoleBadge(role)),
              if (poste.isNotEmpty) ...[
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    poste,
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ]),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (v) { if (v == 'edit') onEdit(); else onDelete(); },
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'edit', child: Row(children: [
              Icon(Icons.edit_outlined, size: 18), SizedBox(width: 8), Text('Modifier'),
            ])),
            const PopupMenuItem(value: 'delete', child: Row(children: [
              Icon(Icons.delete_outline, size: 18, color: Colors.red), SizedBox(width: 8),
              Text('Supprimer', style: TextStyle(color: Colors.red)),
            ])),
          ],
        ),
      ),
    );
  }
}

class _RoleBadge extends StatelessWidget {
  final String role;
  const _RoleBadge(this.role);

  Color get _color {
    if (role.contains('ADMIN')) return Colors.purple;
    if (role.contains('RESPONSABLE')) return FarmColors.primaryGreen;
    return Colors.blueGrey;
  }

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: _color.withOpacity(.1),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: _color.withOpacity(.3)),
    ),
    child: Text(role, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: _color)),
  );
}

// ── Formulaire (bottom sheet) ─────────────────────────────────────────────────

class _UserFormSheet extends StatefulWidget {
  final ApiService api;
  final Map<String, dynamic>? user;
  final List<Map<String, dynamic>> roles;

  const _UserFormSheet({required this.api, this.user, required this.roles});

  @override
  State<_UserFormSheet> createState() => _UserFormSheetState();
}

class _UserFormSheetState extends State<_UserFormSheet> {
  final _nomCtrl    = TextEditingController();
  final _prenomCtrl = TextEditingController();
  final _emailCtrl  = TextEditingController();
  final _telCtrl    = TextEditingController();
  final _posteCtrl  = TextEditingController();
  final _pwdCtrl    = TextEditingController();
  int? _selectedRoleId;
  bool _saving = false;

  bool get _isEdit => widget.user != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      final u = widget.user!;
      _nomCtrl.text    = u['nom']       ?? '';
      _prenomCtrl.text = u['prenom']    ?? '';
      _emailCtrl.text  = u['email']     ?? '';
      _telCtrl.text    = u['telephone'] ?? '';
      _posteCtrl.text  = u['poste']     ?? '';
      _selectedRoleId  = u['role']?['idRole'];
    }
  }

  @override
  void dispose() {
    _nomCtrl.dispose(); _prenomCtrl.dispose(); _emailCtrl.dispose();
    _telCtrl.dispose(); _posteCtrl.dispose(); _pwdCtrl.dispose();
    super.dispose();
  }

  Future<void> _sauvegarder() async {
    if (_nomCtrl.text.isEmpty || _emailCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nom et email obligatoires'), backgroundColor: Colors.orange),
      );
      return;
    }
    if (!_isEdit && _pwdCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mot de passe obligatoire'), backgroundColor: Colors.orange),
      );
      return;
    }

    setState(() => _saving = true);
    final body = {
      'nom':       _nomCtrl.text.trim(),
      'prenom':    _prenomCtrl.text.trim(),
      'email':     _emailCtrl.text.trim(),
      'telephone': _telCtrl.text.trim(),
      'poste':     _posteCtrl.text.trim(),
      if (!_isEdit) 'password': _pwdCtrl.text,
      if (_selectedRoleId != null) 'roleId': _selectedRoleId,
    };

    final r = _isEdit
        ? await widget.api.put('/api/utilisateurs/${widget.user!['idUtilisateur']}', body: body)
        : await widget.api.post('/api/utilisateurs', body: body);

    setState(() => _saving = false);
    if (!mounted) return;
    if (r.isSuccess) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(r.error ?? 'Erreur'), backgroundColor: Colors.red),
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
      padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 16),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(child: Container(width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 16),
            Text(_isEdit ? 'Modifier l\'utilisateur' : 'Nouvel utilisateur',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),

            Row(children: [
              Expanded(child: _tf('Prénom', _prenomCtrl)),
              const SizedBox(width: 10),
              Expanded(child: _tf('Nom *', _nomCtrl)),
            ]),
            const SizedBox(height: 12),
            _tf('Email *', _emailCtrl, type: TextInputType.emailAddress),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: _tf('Téléphone', _telCtrl, type: TextInputType.phone)),
              const SizedBox(width: 10),
              Expanded(child: _tf('Poste', _posteCtrl)),
            ]),
            const SizedBox(height: 12),
            if (!_isEdit) ...[
              _tf('Mot de passe *', _pwdCtrl, obscure: true),
              const SizedBox(height: 12),
            ],

            // Rôle
            DropdownButtonFormField<int>(
              value: _selectedRoleId,
              decoration: InputDecoration(
                labelText: 'Rôle',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
              items: widget.roles.map((r) => DropdownMenuItem<int>(
                value: r['idRole'] as int?,
                child: Text(r['nom'] ?? ''),
              )).toList(),
              onChanged: (v) => setState(() => _selectedRoleId = v),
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
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: _saving
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text(_isEdit ? 'Enregistrer les modifications' : 'Créer l\'utilisateur'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tf(String label, TextEditingController ctrl, {TextInputType? type, bool obscure = false}) {
    return TextField(
      controller: ctrl,
      keyboardType: type,
      obscureText: obscure,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
    );
  }
}
