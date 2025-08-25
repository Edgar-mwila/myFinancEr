import 'package:flutter/material.dart';
import '../../app/app.dart';
import '../../app/widgets/education_card.dart';

class SavingsGrowthScreen extends StatefulWidget {
  const SavingsGrowthScreen({super.key});

  @override
  State<SavingsGrowthScreen> createState() => _SavingsGrowthScreenState();
}

class _SavingsGrowthScreenState extends State<SavingsGrowthScreen> {
  final List<_SavingsRule> _rules = [
    _SavingsRule.roundUp(name: 'Round-up purchases', toNearest: 5, target: 'Emergency Fund', active: true),
    _SavingsRule.percentIncome(name: 'Pay yourself first', percent: 10, dayOfMonth: 25, target: 'Savings', active: true),
  ];

  // Assumptions for simulation
  num monthlyIncome = 5200;
  int monthlyTransactions = 40; // count of purchases per month
  num avgPurchase = 60; // ZMW average purchase value

  @override
  Widget build(BuildContext context) {
    final est = _estimateMonthly();
    return AppScaffold(
      title: 'Savings & Growth',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _summaryCard(est),
          const SizedBox(height: 12),
          _rulesList(),
          const SizedBox(height: 12),
          _assumptionsCard(),
          const SizedBox(height: 12),
          const EducationCard(
            title: 'How to grow savings',
            body: 'Use round-ups and percentage-of-income rules. Start with 10% and review monthly.',
          ),
        ],
      ),
      fab: FloatingActionButton.extended(
        onPressed: _addRuleDialog,
        icon: const Icon(Icons.rule),
        label: const Text('Add rule'),
      ),
    );
  }

  // Summary / simulation
  Widget _summaryCard(_Estimate est) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Estimated monthly savings', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: _kv('Total', 'ZMW ${est.total.toStringAsFixed(0)}')),
            Expanded(child: _kv('Round-ups', 'ZMW ${est.roundUps.toStringAsFixed(0)}')),
            Expanded(child: _kv('% of income', 'ZMW ${est.percentIncome.toStringAsFixed(0)}')),
            Expanded(child: _kv('Fixed transfers', 'ZMW ${est.fixedTransfers.toStringAsFixed(0)}')),
          ]),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: est.total == 0 ? 0 : (est.roundUps / est.total).clamp(0, 1).toDouble(), minHeight: 6),
          const SizedBox(height: 4),
          LinearProgressIndicator(value: est.total == 0 ? 0 : (est.percentIncome / est.total).clamp(0, 1).toDouble(), minHeight: 6),
          const SizedBox(height: 4),
          LinearProgressIndicator(value: est.total == 0 ? 0 : (est.fixedTransfers / est.total).clamp(0, 1).toDouble(), minHeight: 6),
        ]),
      ),
    );
  }

  Widget _rulesList() {
    return Card(
      child: Column(children: [
        const ListTile(title: Text('Savings rules')),
        for (int i = 0; i < _rules.length; i++) _ruleTile(_rules[i], i),
        Padding(
          padding: const EdgeInsets.only(left: 16, right: 16, bottom: 12),
          child: Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _addRuleDialog,
                icon: const Icon(Icons.add),
                label: const Text('Add rule'),
              ),
            ),
          ]),
        )
      ]),
    );
  }

  Widget _ruleTile(_SavingsRule r, int index) {
    return ListTile(
      leading: Icon(_iconFor(r.type)),
      title: Text(r.name),
      subtitle: Text(r.describe()),
      trailing: Wrap(spacing: 0, children: [
        Switch(value: r.active, onChanged: (v) => setState(() => r.active = v)),
        PopupMenuButton<String>(
          onSelected: (v) {
            switch (v) {
              case 'edit':
                _editRuleDialog(r);
                break;
              case 'delete':
                setState(() => _rules.removeAt(index));
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Rule deleted')));
                break;
            }
          },
          itemBuilder: (c) => const [
            PopupMenuItem(value: 'edit', child: Text('Edit')),
            PopupMenuItem(value: 'delete', child: Text('Delete')),
          ],
        )
      ]),
      onTap: () => _editRuleDialog(r),
    );
  }

  Widget _assumptionsCard() {
    final incCtrl = TextEditingController(text: monthlyIncome.toStringAsFixed(0));
    final txnCtrl = TextEditingController(text: monthlyTransactions.toString());
    final avgCtrl = TextEditingController(text: avgPurchase.toStringAsFixed(0));
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Assumptions (for estimates)', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: TextField(controller: incCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Monthly income (ZMW)'))),
            const SizedBox(width: 8),
            Expanded(child: TextField(controller: txnCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Monthly transactions'))),
            const SizedBox(width: 8),
            Expanded(child: TextField(controller: avgCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Avg purchase (ZMW)'))),
          ]),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  monthlyIncome = num.tryParse(incCtrl.text) ?? monthlyIncome;
                  monthlyTransactions = int.tryParse(txnCtrl.text) ?? monthlyTransactions;
                  avgPurchase = num.tryParse(avgCtrl.text) ?? avgPurchase;
                });
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Assumptions updated')));
              },
              icon: const Icon(Icons.save_outlined),
              label: const Text('Apply'),
            ),
          )
        ]),
      ),
    );
  }

  _Estimate _estimateMonthly() {
    num roundUps = 0;
    num perc = 0;
    num fixed = 0;

    for (final r in _rules.where((e) => e.active)) {
      switch (r.type) {
        case RuleType.roundUp:
          final toNearest = r.toNearest ?? 5;
          // Expected roundup per txn ~ toNearest/2
          roundUps += monthlyTransactions * (toNearest / 2);
          break;
        case RuleType.percentIncome:
          final p = r.percent ?? 0;
          perc += monthlyIncome * (p / 100);
          break;
        case RuleType.fixedTransfer:
          final amt = r.amount ?? 0;
          final freq = r.frequency ?? TransferFrequency.monthly;
          fixed += amt * (freq == TransferFrequency.monthly ? 1 : 4);
          break;
      }
    }
    final total = roundUps + perc + fixed;
    return _Estimate(total: total, roundUps: roundUps, percentIncome: perc, fixedTransfers: fixed);
  }

  // Dialogs
  void _addRuleDialog() => _showRuleDialog();
  void _editRuleDialog(_SavingsRule r) => _showRuleDialog(existing: r);

  void _showRuleDialog({
    _SavingsRule? existing,
  }) {
    RuleType type = existing?.type ?? RuleType.roundUp;
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final targetCtrl = TextEditingController(text: existing?.target ?? 'Savings');
    final toNearestCtrl = TextEditingController(text: (existing?.toNearest ?? 5).toString());
    final percentCtrl = TextEditingController(text: (existing?.percent ?? 10).toString());
    final amountCtrl = TextEditingController(text: (existing?.amount ?? 100).toString());
    TransferFrequency freq = existing?.frequency ?? TransferFrequency.monthly;
    int dayOfMonth = existing?.dayOfMonth ?? 25;
    bool active = existing?.active ?? true;

    showDialog(
      context: context,
      builder: (c) => StatefulBuilder(builder: (c, setLocal) {
        return AlertDialog(
          title: Text(existing == null ? 'Add savings rule' : 'Edit savings rule'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<RuleType>(
                  value: type,
                  items: RuleType.values
                      .map((e) => DropdownMenuItem(value: e, child: Text(e.label)))
                      .toList(),
                  onChanged: (v) => setLocal(() => type = v ?? type),
                  decoration: const InputDecoration(labelText: 'Type'),
                ),
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
                TextField(controller: targetCtrl, decoration: const InputDecoration(labelText: 'Target (account/goal)')),
                const SizedBox(height: 8),
                if (type == RuleType.roundUp) ...[
                  TextField(controller: toNearestCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Round to nearest (ZMW)')),
                ] else if (type == RuleType.percentIncome) ...[
                  TextField(controller: percentCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Percent of income (%)')),
                  const SizedBox(height: 8),
                  Row(children: [
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        value: dayOfMonth,
                        items: [5, 10, 15, 20, 25, 30].map((d) => DropdownMenuItem(value: d, child: Text('Day $d'))).toList(),
                        onChanged: (v) => setLocal(() => dayOfMonth = v ?? dayOfMonth),
                        decoration: const InputDecoration(labelText: 'Payday'),
                      ),
                    ),
                  ])
                ] else if (type == RuleType.fixedTransfer) ...[
                  TextField(controller: amountCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Amount (ZMW)')),
                  const SizedBox(height: 8),
                  Row(children: [
                    Expanded(
                      child: DropdownButtonFormField<TransferFrequency>(
                        value: freq,
                        items: TransferFrequency.values
                            .map((e) => DropdownMenuItem(value: e, child: Text(e.label)))
                            .toList(),
                        onChanged: (v) => setLocal(() => freq = v ?? freq),
                        decoration: const InputDecoration(labelText: 'Frequency'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        value: dayOfMonth,
                        items: [1, 5, 10, 15, 20, 25, 30].map((d) => DropdownMenuItem(value: d, child: Text('Day $d'))).toList(),
                        onChanged: (v) => setLocal(() => dayOfMonth = v ?? dayOfMonth),
                        decoration: const InputDecoration(labelText: 'Day of month'),
                      ),
                    ),
                  ])
                ],
                CheckboxListTile(
                  value: active,
                  onChanged: (v) => setLocal(() => active = v ?? true),
                  title: const Text('Active'),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                final rule = switch (type) {
                  RuleType.roundUp => _SavingsRule.roundUp(
                      name: nameCtrl.text.trim().isEmpty ? 'Round-up' : nameCtrl.text.trim(),
                      toNearest: num.tryParse(toNearestCtrl.text) ?? 5,
                      target: targetCtrl.text.trim(),
                      active: active,
                    ),
                  RuleType.percentIncome => _SavingsRule.percentIncome(
                      name: nameCtrl.text.trim().isEmpty ? 'Pay yourself' : nameCtrl.text.trim(),
                      percent: num.tryParse(percentCtrl.text) ?? 10,
                      dayOfMonth: dayOfMonth,
                      target: targetCtrl.text.trim(),
                      active: active,
                    ),
                  RuleType.fixedTransfer => _SavingsRule.fixedTransfer(
                      name: nameCtrl.text.trim().isEmpty ? 'Fixed transfer' : nameCtrl.text.trim(),
                      amount: num.tryParse(amountCtrl.text) ?? 100,
                      frequency: freq,
                      dayOfMonth: dayOfMonth,
                      target: targetCtrl.text.trim(),
                      active: active,
                    ),
                };
                setState(() {
                  if (existing == null) {
                    _rules.add(rule);
                  } else {
                    final i = _rules.indexOf(existing);
                    _rules[i] = rule;
                  }
                });
                Navigator.pop(c);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Rule saved')));
              },
              child: Text(existing == null ? 'Add' : 'Save'),
            )
          ],
        );
      }),
    );
  }

  // Helpers
  IconData _iconFor(RuleType t) => switch (t) {
        RuleType.roundUp => Icons.auto_mode,
        RuleType.percentIncome => Icons.percent,
        RuleType.fixedTransfer => Icons.sync_alt,
      };

  Widget _kv(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [Expanded(child: Text(k)), Text(v)]),
      );
}

// Models
enum RuleType { roundUp, percentIncome, fixedTransfer }
extension on RuleType {
  String get label => switch (this) {
        RuleType.roundUp => 'Round-up purchases',
        RuleType.percentIncome => '% of income',
        RuleType.fixedTransfer => 'Fixed transfer',
      };
}

enum TransferFrequency { monthly, weekly }
extension on TransferFrequency {
  String get label => switch (this) {
        TransferFrequency.monthly => 'Monthly',
        TransferFrequency.weekly => 'Weekly',
      };
}

class _SavingsRule {
  _SavingsRule._(this.type, {required this.name, required this.target, this.active = true, this.toNearest, this.percent, this.dayOfMonth, this.amount, this.frequency});
  factory _SavingsRule.roundUp({required String name, required num toNearest, required String target, bool active = true}) =>
      _SavingsRule._(RuleType.roundUp, name: name, target: target, active: active, toNearest: toNearest);
  factory _SavingsRule.percentIncome({required String name, required num percent, required int dayOfMonth, required String target, bool active = true}) =>
      _SavingsRule._(RuleType.percentIncome, name: name, target: target, active: active, percent: percent, dayOfMonth: dayOfMonth);
  factory _SavingsRule.fixedTransfer({required String name, required num amount, required TransferFrequency frequency, required int dayOfMonth, required String target, bool active = true}) =>
      _SavingsRule._(RuleType.fixedTransfer, name: name, target: target, active: active, amount: amount, frequency: frequency, dayOfMonth: dayOfMonth);

  RuleType type;
  String name;
  String target;
  bool active;
  // Params (nullable depending on type)
  num? toNearest;
  num? percent;
  int? dayOfMonth;
  num? amount;
  TransferFrequency? frequency;

  String describe() => switch (type) {
        RuleType.roundUp => 'Round to nearest ZMW ${toNearest?.toStringAsFixed(0)} into $target',
        RuleType.percentIncome => 'Auto-save ${percent?.toStringAsFixed(0)}% on day ${dayOfMonth ?? 25} to $target',
        RuleType.fixedTransfer => 'Transfer ZMW ${amount?.toStringAsFixed(0)} ${frequency!.label} on day ${dayOfMonth ?? 1} to $target',
      };
}

class _Estimate {
  _Estimate({required this.total, required this.roundUps, required this.percentIncome, required this.fixedTransfers});
  final num total;
  final num roundUps;
  final num percentIncome;
  final num fixedTransfers;
}
