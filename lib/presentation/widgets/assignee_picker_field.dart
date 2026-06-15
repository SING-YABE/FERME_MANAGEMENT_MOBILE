import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// Champ de sélection des assignés avec bottom sheet de recherche.
///
/// Affiche un résumé compact ("Seydou +2") dans le formulaire.
/// Ouvre une bottom sheet avec champ de recherche temps réel + cases à cocher.
class AssigneePickerField extends StatefulWidget {
  final List<Map<String, dynamic>> assignables;
  final List<int> selectedIds;
  final ValueChanged<List<int>> onChanged;

  const AssigneePickerField({
    super.key,
    required this.assignables,
    required this.selectedIds,
    required this.onChanged,
  });

  @override
  State<AssigneePickerField> createState() => _AssigneePickerFieldState();
}

class _AssigneePickerFieldState extends State<AssigneePickerField> {
  String _label() {
    if (widget.selectedIds.isEmpty) return 'Sélectionner les assignés *';
    final selected = widget.assignables
        .where((u) => widget.selectedIds.contains((u['id'] as num).toInt()))
        .toList();
    if (selected.isEmpty) return 'Sélectionner les assignés *';
    final first = '${selected[0]['prenom'] ?? ''} ${selected[0]['nom'] ?? ''}'.trim();
    final extra = selected.length - 1;
    return extra > 0 ? '$first +$extra' : first;
  }

  Future<void> _ouvrir() async {
    final result = await showModalBottomSheet<List<int>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AssigneePickerSheet(
        assignables: widget.assignables,
        initialIds: List.from(widget.selectedIds),
      ),
    );
    if (result != null) widget.onChanged(result);
  }

  @override
  Widget build(BuildContext context) {
    final hasSelection = widget.selectedIds.isNotEmpty;
    return InkWell(
      onTap: _ouvrir,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
        decoration: BoxDecoration(
          border: Border.all(
            color: hasSelection ? FarmColors.primaryGreen : Colors.grey.shade400,
            width: hasSelection ? 1.5 : 1,
          ),
          borderRadius: BorderRadius.circular(10),
          color: hasSelection ? FarmColors.primaryGreen.withOpacity(.04) : Colors.white,
        ),
        child: Row(children: [
          Icon(
            Icons.people_outline,
            size: 20,
            color: hasSelection ? FarmColors.primaryGreen : Colors.grey.shade500,
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(
            _label(),
            style: TextStyle(
              fontSize: 14,
              color: hasSelection ? FarmColors.primaryGreen : Colors.grey.shade600,
              fontWeight: hasSelection ? FontWeight.w600 : FontWeight.normal,
            ),
          )),
          Icon(Icons.arrow_drop_down, color: Colors.grey.shade500),
        ]),
      ),
    );
  }
}

// ── Bottom Sheet ──────────────────────────────────────────────────────────────

class _AssigneePickerSheet extends StatefulWidget {
  final List<Map<String, dynamic>> assignables;
  final List<int> initialIds;

  const _AssigneePickerSheet({required this.assignables, required this.initialIds});

  @override
  State<_AssigneePickerSheet> createState() => _AssigneePickerSheetState();
}

class _AssigneePickerSheetState extends State<_AssigneePickerSheet> {
  final _searchCtrl = TextEditingController();
  late List<int> _selected;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _selected = List.from(widget.initialIds);
    _searchCtrl.addListener(() => setState(() => _query = _searchCtrl.text.toLowerCase()));
  }

  @override
  void dispose() { _searchCtrl.dispose(); super.dispose(); }

  List<Map<String, dynamic>> get _filtered => widget.assignables.where((u) {
    final nom = '${u['prenom'] ?? ''} ${u['nom'] ?? ''} ${u['poste'] ?? ''}'.toLowerCase();
    return _query.isEmpty || nom.contains(_query);
  }).toList();

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    return Container(
      height: MediaQuery.of(context).size.height * .75,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(children: [
        // Handle
        Center(child: Container(
          width: 40, height: 4, margin: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
        )),

        // Titre + compteur
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Row(children: [
            const Text('Assigner à', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const Spacer(),
            if (_selected.isNotEmpty) Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: FarmColors.primaryGreen.withOpacity(.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text('${_selected.length} sélectionné(s)',
                style: const TextStyle(fontSize: 12, color: FarmColors.primaryGreen, fontWeight: FontWeight.w600)),
            ),
          ]),
        ),

        // Champ recherche
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: TextField(
            controller: _searchCtrl,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Rechercher un ouvrier…',
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(icon: const Icon(Icons.clear, size: 18), onPressed: () { _searchCtrl.clear(); })
                  : null,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
          ),
        ),

        // Liste
        Expanded(
          child: filtered.isEmpty
              ? Center(child: Text('Aucun résultat pour "$_query"',
                  style: const TextStyle(color: Colors.grey)))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: filtered.length,
                  itemBuilder: (_, i) {
                    final u = filtered[i];
                    final id = (u['id'] as num).toInt();
                    final nom = '${u['prenom'] ?? ''} ${u['nom'] ?? ''}'.trim();
                    final poste = u['poste'] ?? '';
                    final checked = _selected.contains(id);
                    final initials = nom.isNotEmpty
                        ? nom.trim().split(' ').take(2).map((s) => s[0].toUpperCase()).join()
                        : '?';

                    return InkWell(
                      onTap: () => setState(() {
                        if (checked) _selected.remove(id); else _selected.add(id);
                      }),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: checked ? FarmColors.primaryGreen.withOpacity(.07) : Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: checked ? FarmColors.primaryGreen.withOpacity(.3) : Colors.grey.shade200,
                          ),
                        ),
                        child: Row(children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: checked ? FarmColors.primaryGreen : Colors.grey.shade300,
                            child: Text(initials, style: TextStyle(
                              fontSize: 11, fontWeight: FontWeight.bold,
                              color: checked ? Colors.white : Colors.grey.shade700,
                            )),
                          ),
                          const SizedBox(width: 12),
                          Expanded(child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(nom, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                              if (poste.isNotEmpty)
                                Text(poste, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                            ],
                          )),
                          Checkbox(
                            value: checked,
                            activeColor: FarmColors.primaryGreen,
                            onChanged: (_) => setState(() {
                              if (checked) _selected.remove(id); else _selected.add(id);
                            }),
                          ),
                        ]),
                      ),
                    );
                  },
                ),
        ),

        // Footer
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(children: [
              OutlinedButton(
                onPressed: () => setState(() => _selected.clear()),
                child: const Text('Tout décocher'),
              ),
              const SizedBox(width: 12),
              Expanded(child: ElevatedButton(
                onPressed: _selected.isEmpty ? null : () => Navigator.pop(context, _selected),
                style: ElevatedButton.styleFrom(
                  backgroundColor: FarmColors.primaryGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: Text(_selected.isEmpty ? 'Aucun sélectionné' : 'Confirmer (${_selected.length})'),
              )),
            ]),
          ),
        ),
      ]),
    );
  }
}
