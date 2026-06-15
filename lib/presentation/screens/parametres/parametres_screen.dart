import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/services/api_service.dart';
import '../../../data/services/api_result.dart';
import '../../../core/constants/app_constants.dart';

/// Écran de configuration de la ferme — réservé Responsable/Admin
class ParametresScreen extends StatefulWidget {
  const ParametresScreen({super.key});

  @override
  State<ParametresScreen> createState() => _ParametresScreenState();
}

class _ParametresScreenState extends State<ParametresScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  final _api = ApiService();
  bool _loading = true;
  bool _saving = false;
  String? _error;

  // ── Ferme ──────────────────────────────────────────────────────────────────
  final _nomCtrl     = TextEditingController();
  final _emailCtrl   = TextEditingController();
  final _telCtrl     = TextEditingController();
  final _sloganCtrl  = TextEditingController();

  // ── Advisor ────────────────────────────────────────────────────────────────
  int    _seuilNes          = 7;
  int    _nbMisesBasMax     = 3;
  double _seuilWarning      = 0.85;
  double _seuilCritique     = 0.95;
  bool   _advisorSaved      = false;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    _charger();
  }

  @override
  void dispose() {
    _tab.dispose();
    _nomCtrl.dispose();
    _emailCtrl.dispose();
    _telCtrl.dispose();
    _sloganCtrl.dispose();
    super.dispose();
  }

  // ── Chargement ─────────────────────────────────────────────────────────────

  Future<void> _charger() async {
    setState(() { _loading = true; _error = null; });
    await Future.wait([_chargerSettings(), _chargerAdvisor()]);
    setState(() => _loading = false);
  }

  Future<void> _chargerSettings() async {
    final r = await _api.get('/api/settings');
    if (r.isSuccess && r.data is Map) {
      final d = r.data as Map;
      _nomCtrl.text    = d['farmName']     ?? '';
      _emailCtrl.text  = d['contactEmail'] ?? '';
      _telCtrl.text    = d['contactTel']   ?? '';
      _sloganCtrl.text = d['slogan']       ?? '';
    }
  }

  Future<void> _chargerAdvisor() async {
    final r = await _api.get(AppConstants.parametresEleveurEndpoint);
    if (r.isSuccess && r.data is Map) {
      final d = r.data as Map;
      setState(() {
        _seuilNes      = (d['seuilNesVivants']            ?? 7).toInt();
        _nbMisesBasMax = (d['nbMisesBasMax']              ?? 3).toInt();
        _seuilWarning  = (d['seuilOccupationBoxWarning']  ?? 0.85).toDouble();
        _seuilCritique = (d['seuilOccupationBoxCritique'] ?? 0.95).toDouble();
      });
    }
  }

  // ── Sauvegarde ferme ───────────────────────────────────────────────────────

  Future<void> _sauvegarderFerme() async {
    setState(() => _saving = true);
    final r = await _api.post('/api/settings', body: {
      'farmName'    : _nomCtrl.text.trim(),
      'contactEmail': _emailCtrl.text.trim(),
      'contactTel'  : _telCtrl.text.trim(),
      'slogan'      : _sloganCtrl.text.trim(),
    });
    setState(() => _saving = false);
    if (!mounted) return;
    _snack(r.isSuccess ? 'Paramètres enregistrés' : (r.error ?? 'Erreur'), r.isSuccess);
  }

  // ── Sauvegarde advisor ─────────────────────────────────────────────────────

  Future<void> _sauvegarderAdvisor() async {
    setState(() { _saving = true; _advisorSaved = false; });
    final r = await _api.post(AppConstants.parametresEleveurEndpoint, body: {
      'seuilNesVivants'           : _seuilNes,
      'nbMisesBasMax'             : _nbMisesBasMax,
      'seuilOccupationBoxWarning' : _seuilWarning,
      'seuilOccupationBoxCritique': _seuilCritique,
    });
    setState(() { _saving = false; if (r.isSuccess) _advisorSaved = true; });
    if (!mounted) return;
    if (!r.isSuccess) _snack(r.error ?? 'Erreur', false);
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
        title: const Text('Paramètres'),
        bottom: TabBar(
          controller: _tab,
          tabs: const [
            Tab(icon: Icon(Icons.home_work_outlined), text: 'Ferme'),
            Tab(icon: Icon(Icons.auto_awesome_outlined), text: 'Aide à la décision'),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tab,
              children: [_tabFerme(), _tabAdvisor()],
            ),
    );
  }

  // ── Tab Ferme ──────────────────────────────────────────────────────────────

  Widget _tabFerme() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _card(
            title: 'Informations générales',
            icon: Icons.info_outline,
            children: [
              _field('Nom de la ferme', _nomCtrl, Icons.storefront_outlined),
              _field('Email de contact', _emailCtrl, Icons.email_outlined, type: TextInputType.emailAddress),
              _field('Téléphone', _telCtrl, Icons.phone_outlined, type: TextInputType.phone),
              _field('Slogan', _sloganCtrl, Icons.format_quote_outlined),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _saving ? null : _sauvegarderFerme,
              icon: _saving
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.save_outlined),
              label: Text(_saving ? 'Enregistrement...' : 'Enregistrer'),
              style: ElevatedButton.styleFrom(
                backgroundColor: FarmColors.primaryGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Tab Advisor ────────────────────────────────────────────────────────────

  Widget _tabAdvisor() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // Reproduction
          _card(
            title: 'Reproduction',
            icon: Icons.cyclone_outlined,
            children: [
              _paramCounter(
                label: 'Seuil porcelets nés vivants',
                hint: 'Mise bas en dessous de ce nombre = mauvaise performance',
                value: _seuilNes,
                min: 1, max: 15,
                onDecrement: () => setState(() => _seuilNes--),
                onIncrement: () => setState(() => _seuilNes++),
              ),
              const Divider(height: 24),
              _paramCounter(
                label: 'Mauvaises mises bas avant alerte réforme',
                hint: 'L\'advisor recommande la réforme après ce nombre',
                value: _nbMisesBasMax,
                min: 1, max: 10,
                onDecrement: () => setState(() => _nbMisesBasMax--),
                onIncrement: () => setState(() => _nbMisesBasMax++),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Occupation
          _card(
            title: 'Occupation des boxes',
            icon: Icons.grid_view_outlined,
            children: [
              _paramSlider(
                label: 'Seuil alerte jaune',
                hint: 'Au-dessus → avertissement',
                color: Colors.orange,
                value: _seuilWarning,
                min: 0.5, max: 0.95,
                onChanged: (v) => setState(() => _seuilWarning = v),
              ),
              const Divider(height: 24),
              _paramSlider(
                label: 'Seuil alerte rouge',
                hint: 'Au-dessus → critique',
                color: Colors.red,
                value: _seuilCritique,
                min: 0.6, max: 1.0,
                onChanged: (v) => setState(() => _seuilCritique = v),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (_advisorSaved)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFf0fdf4),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFbbf7d0)),
              ),
              child: const Row(children: [
                Icon(Icons.check_circle_outline, color: Color(0xFF16a34a), size: 18),
                SizedBox(width: 8),
                Text('Seuils enregistrés avec succès', style: TextStyle(color: Color(0xFF166534), fontWeight: FontWeight.w500)),
              ]),
            ),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _saving ? null : _sauvegarderAdvisor,
              icon: _saving
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.save_outlined),
              label: Text(_saving ? 'Enregistrement...' : 'Enregistrer les seuils'),
              style: ElevatedButton.styleFrom(
                backgroundColor: FarmColors.primaryGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Helpers visuels ────────────────────────────────────────────────────────

  Widget _card({required String title, required IconData icon, required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(.05), blurRadius: 8, offset: const Offset(0,2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Row(children: [
              Icon(icon, size: 18, color: FarmColors.primaryGreen),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            ]),
          ),
          const SizedBox(height: 12),
          ...children.map((w) => Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 0), child: w)),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, IconData icon, {TextInputType? type}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: ctrl,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 20, color: FarmColors.primaryGreen),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        ),
      ),
    );
  }

  Widget _paramCounter({
    required String label,
    required String hint,
    required int value,
    required int min,
    required int max,
    required VoidCallback onDecrement,
    required VoidCallback onIncrement,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 3),
            Text(hint, style: const TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        )),
        const SizedBox(width: 12),
        Row(children: [
          _counterBtn(Icons.remove, value <= min ? null : onDecrement),
          Container(
            width: 44,
            alignment: Alignment.center,
            child: Text('$value', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          _counterBtn(Icons.add, value >= max ? null : onIncrement),
        ]),
      ],
    );
  }

  Widget _counterBtn(IconData icon, VoidCallback? onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 34, height: 34,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
          color: onTap == null ? Colors.grey.shade100 : Colors.white,
        ),
        child: Icon(icon, size: 18, color: onTap == null ? Colors.grey.shade400 : FarmColors.primaryGreen),
      ),
    );
  }

  Widget _paramSlider({
    required String label,
    required String hint,
    required Color color,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
          Text('${(value * 100).toStringAsFixed(0)}%',
              style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 15)),
        ]),
        const SizedBox(height: 4),
        Text(hint, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        Slider(
          value: value, min: min, max: max, divisions: ((max - min) / 0.05).round(),
          activeColor: color,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
