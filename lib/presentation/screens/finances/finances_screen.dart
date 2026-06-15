import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/finance_provider.dart';
import '../../../data/models/finance_models.dart';

class FinancesScreen extends StatefulWidget {
  const FinancesScreen({super.key});

  @override
  State<FinancesScreen> createState() => _FinancesScreenState();
}

class _FinancesScreenState extends State<FinancesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FinanceProvider>().loadAll();
    });
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FarmColors.background,
      appBar: AppBar(
        title: const Text('Finances'),
        bottom: TabBar(
          controller: _tab,
          tabs: const [
            Tab(text: 'Synthèse', icon: Icon(Icons.pie_chart)),
            Tab(text: 'Dépenses', icon: Icon(Icons.receipt_long)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: const [
          _SyntheseTab(),
          _DepensesTab(),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Onglet synthèse
// ─────────────────────────────────────────────────────────────────────────────

class _SyntheseTab extends StatelessWidget {
  const _SyntheseTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<FinanceProvider>(builder: (_, provider, __) {
      if (provider.isLoadingSynthese) {
        return const Center(child: CircularProgressIndicator());
      }

      final fmt = NumberFormat('#,###', 'fr_FR');
      final s = provider.synthese;
      final summary = provider.depenseSummary;

      return RefreshIndicator(
        onRefresh: () => provider.loadAll(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (s != null) ...[
              const Text('Vue financière globale',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 12),
              _FinanceCard(
                title: 'Total ventes',
                value: '${fmt.format(s.totalVentes)} FCFA',
                icon: Icons.trending_up,
                color: FarmColors.success,
              ),
              _FinanceCard(
                title: 'Total charges',
                value: '${fmt.format(s.totalCharges)} FCFA',
                icon: Icons.trending_down,
                color: FarmColors.error,
              ),
              _FinanceCard(
                title: 'Bénéfice net',
                value: '${fmt.format(s.beneficeNet)} FCFA',
                icon: s.estBeneficiaire
                    ? Icons.check_circle
                    : Icons.warning,
                color: s.estBeneficiaire
                    ? FarmColors.primaryGreen
                    : FarmColors.warning,
                isHighlighted: true,
              ),
              const SizedBox(height: 24),
            ],

            if (summary != null) ...[
              const Text('Dépenses par type',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 12),
              ...summary.parType.entries.map((e) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(children: [
                      Expanded(
                          child: Text(e.key,
                              style:
                                  const TextStyle(fontSize: 13))),
                      Text(
                        '${fmt.format(e.value)} FCFA',
                        style: const TextStyle(
                            fontWeight: FontWeight.w600),
                      ),
                    ]),
                  )),
            ],
          ]),
        ),
      );
    });
  }
}

class _FinanceCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final bool isHighlighted;

  const _FinanceCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isHighlighted ? color.withOpacity(0.1) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isHighlighted
            ? Border.all(color: color.withOpacity(0.4))
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(children: [
        CircleAvatar(
          backgroundColor: color.withOpacity(0.15),
          child: Icon(icon, color: color),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(color: Colors.grey)),
            Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: isHighlighted ? color : null,
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Onglet dépenses
// ─────────────────────────────────────────────────────────────────────────────

class _DepensesTab extends StatelessWidget {
  const _DepensesTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<FinanceProvider>(builder: (_, provider, __) {
      if (provider.isLoadingDepenses) {
        return const Center(child: CircularProgressIndicator());
      }

      final fmt = NumberFormat('#,###', 'fr_FR');

      return RefreshIndicator(
        onRefresh: () => provider.loadDepenses(),
        child: Column(children: [
          // Total
          if (provider.depenseSummary != null)
            Container(
              margin: const EdgeInsets.all(16),
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: FarmColors.warning.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(children: [
                const Icon(Icons.account_balance_wallet,
                    color: FarmColors.warning),
                const SizedBox(width: 12),
                Text(
                  'Total : ${fmt.format(provider.depenseSummary!.totalMontant)} FCFA',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const Spacer(),
                Text('${provider.depenseSummary!.nombreDepenses} opérations',
                    style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ]),
            ),

          if (provider.depenses.isEmpty)
            const Expanded(
              child: Center(
                  child: Text('Aucune dépense enregistrée',
                      style: TextStyle(color: Colors.grey))),
            )
          else
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: provider.depenses.length,
                itemBuilder: (_, i) =>
                    _DepenseCard(depense: provider.depenses[i]),
              ),
            ),
        ]),
      );
    });
  }
}

class _DepenseCard extends StatelessWidget {
  final Depense depense;
  const _DepenseCard({required this.depense});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,###', 'fr_FR');
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: FarmColors.warning.withOpacity(0.15),
          child:
              const Icon(Icons.receipt_long, color: FarmColors.warning),
        ),
        title: Text(depense.description,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('${depense.date} · ${depense.modePaiement}'),
        trailing: Text(
          '${fmt.format(depense.montant)} FCFA',
          style: const TextStyle(
              fontWeight: FontWeight.bold, color: FarmColors.error),
        ),
      ),
    );
  }
}
