import 'package:flutter/material.dart';
import '../../app/app.dart';
import '../../app/widgets/education_card.dart';

class DebtsScreen extends StatefulWidget {
  const DebtsScreen({super.key});

  @override
  State<DebtsScreen> createState() => _DebtsScreenState();
}

class _DebtsScreenState extends State<DebtsScreen> {
  DebtFilter _filter = DebtFilter.all;
  final List<_Debt> _debts = [
    _Debt(
      title: 'Car Loan',
      party: 'AB Bank',
      kind: DebtKind.creditor, // you owe bank
      principal: 20000,
      rateApr: 18,
      interest: InterestType.simple,
      frequency: PaymentFrequency.monthly,
      startDate: DateTime.now().subtract(const Duration(days: 60)),
      dueDate: DateTime.now().add(const Duration(days: 300)),
      balance: 18200,
    ),
    _Debt(
      title: 'School Fees',
      party: 'Niece',
      kind: DebtKind.debtor, // someone owes you
      principal: 3000,
      rateApr: 0,
      interest: InterestType.none,
      frequency: PaymentFrequency.once,
      startDate: DateTime.now().subtract(const Duration(days: 10)),
      dueDate: DateTime.now().add(const Duration(days: 20)),
      balance: 3000,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final items = _filtered();
    return AppScaffold(
      title: 'Debts & Credit',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _filterChips(),
          const SizedBox(height: 8),
          ...items.map(_debtTile),
          const SizedBox(height: 8),
          _strategyCard(),
          const EducationCard(
            title: 'Snowball vs Avalanche',
            body: 'Snowball: pay smallest balances first. Avalanche: target highest interest rate. Choose what keeps you consistent.',
          ),
        ],
      ),
      fab: FloatingActionButton.extended(
        onPressed: _addDebtDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add debt'),
      ),
    );
  }

  // Filters
  List<_Debt> _filtered() => switch (_filter) {
        DebtFilter.all => _debts,
        DebtFilter.creditors => _debts.where((d) => d.kind == DebtKind.creditor).toList(),
        DebtFilter.debtors => _debts.where((d) => d.kind == DebtKind.debtor).toList(),
      };

  Widget _filterChips() {
    return Wrap(
      spacing: 8,
      children: [
        ChoiceChip(
          label: const Text('All'),
          selected: _filter == DebtFilter.all,
          onSelected: (_) => setState(() => _filter = DebtFilter.all),
        ),
        ChoiceChip(
          label: const Text('Creditors (I owe)'),
          selected: _filter == DebtFilter.creditors,
          onSelected: (_) => setState(() => _filter = DebtFilter.creditors),
        ),
        ChoiceChip(
          label: const Text('Debtors (owe me)'),
          selected: _filter == DebtFilter.debtors,
          onSelected: (_) => setState(() => _filter = DebtFilter.debtors),
        ),
      ],
    );
  }

  // Item tile
  Widget _debtTile(_Debt d) {
    final icon = d.kind == DebtKind.creditor ? Icons.call_received : Icons.call_made;
    final color = d.kind == DebtKind.creditor ? Colors.redAccent : Colors.green;
    final status = d.balance <= 0 ? 'Settled' : (DateTime.now().isAfter(d.dueDate) ? 'Overdue' : 'Active');
    return Card(
      child: ListTile(
        leading: CircleAvatar(backgroundColor: color.withOpacity(0.15), child: Icon(icon, color: color)),
        title: Text(d.title),
        subtitle: Text('${d.party} • ${d.rateApr}% APR • ${d.interest.label}'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('ZMW ${d.balance.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            _StatusChip(label: status),
          ],
        ),
        onTap: () => _openDebt(context: context, debt: d),
      ),
    );
  }

  // Detail bottom sheet
  void _openDebt({required BuildContext context, required _Debt debt}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (c) => DraggableScrollableSheet(
        expand: false,
        builder: (_, ctl) => ListView(
          controller: ctl,
          padding: const EdgeInsets.all(16),
          children: [
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(debt.title),
              subtitle: Text('${debt.party} • ${debt.kind.label}'),
            ),
            ListTile(
              leading: const Icon(Icons.percent),
              title: Text('${debt.rateApr}% APR • ${debt.interest.label} • ${debt.frequency.label}'),
              subtitle: Text('Principal ZMW ${debt.principal} • Balance ZMW ${debt.balance}'),
            ),
            ListTile(
              leading: const Icon(Icons.date_range),
              title: Text('Start ${_fmt(debt.startDate)} • Due ${_fmt(debt.dueDate)}'),
              subtitle: Text('Next due: ${_fmt(debt.nextDueDate())}'),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.pop(c);
                      _recordPaymentDialog(debt);
                    },
                    icon: const Icon(Icons.payments),
                    label: const Text('Record payment'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(c);
                      _editDebtDialog(debt);
                    },
                    icon: const Icon(Icons.edit),
                    label: const Text('Edit'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () {
                setState(() => debt.balance = 0);
                Navigator.pop(c);
              },
              icon: const Icon(Icons.check_circle_outline),
              label: const Text('Mark as settled'),
            ),
            const SizedBox(height: 8),
            const Divider(),
            Text('Payments', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (debt.payments.isEmpty)
              const Text('No payments yet')
            else
              ...debt.payments
                  .map((p) => ListTile(
                        leading: const Icon(Icons.receipt_long),
                        title: Text('ZMW ${p.amount.toStringAsFixed(0)}'),
                        subtitle: Text(_fmt(p.date)),
                      )),
          ],
        ),
      ),
    );
  }

  // Strategy helper
  Widget _strategyCard() {
    if (_debts.isEmpty) return const SizedBox.shrink();
    final smallest = _debts.where((d) => d.kind == DebtKind.creditor).toList()
      ..sort((a, b) => a.balance.compareTo(b.balance));
    final highestApr = _debts.where((d) => d.kind == DebtKind.creditor).toList()
      ..sort((a, b) => b.rateApr.compareTo(a.rateApr));
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Strategy suggestion', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (smallest.isNotEmpty)
              Text('Snowball: focus next on "${smallest.first.title}" (smallest balance ZMW ${smallest.first.balance.toStringAsFixed(0)}).'),
            if (highestApr.isNotEmpty)
              Text('Avalanche: focus next on "${highestApr.first.title}" (highest APR ${highestApr.first.rateApr}%).'),
          ],
        ),
      ),
    );
  }

  // Dialogs
  void _addDebtDialog() {
    _showDebtForm();
  }

  void _editDebtDialog(_Debt debt) {
    _showDebtForm(existing: debt);
  }

  void _showDebtForm({
    _Debt? existing,
  }) {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final partyCtrl = TextEditingController(text: existing?.party ?? '');
    final principalCtrl = TextEditingController(text: existing?.principal.toString() ?? '');
    final rateCtrl = TextEditingController(text: existing?.rateApr.toString() ?? '');
    final balanceCtrl = TextEditingController(text: existing?.balance.toString() ?? '');
    DebtKind kind = existing?.kind ?? DebtKind.creditor;
    InterestType interest = existing?.interest ?? InterestType.simple;
    PaymentFrequency frequency = existing?.frequency ?? PaymentFrequency.monthly;
    DateTime startDate = existing?.startDate ?? DateTime.now();
    DateTime dueDate = existing?.dueDate ?? DateTime.now().add(const Duration(days: 30));

    showDialog(
      context: context,
      builder: (c) => StatefulBuilder(builder: (c, setLocal) {
        return AlertDialog(
          title: Text(existing == null ? 'Add debt' : 'Edit debt'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<DebtKind>(
                  value: kind,
                  items: DebtKind.values
                      .map((k) => DropdownMenuItem(value: k, child: Text(k.label)))
                      .toList(),
                  onChanged: (v) => setLocal(() => kind = v ?? kind),
                  decoration: const InputDecoration(labelText: 'Type'),
                ),
                TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
                TextField(controller: partyCtrl, decoration: const InputDecoration(labelText: 'Counterparty')),
                TextField(controller: principalCtrl, decoration: const InputDecoration(labelText: 'Principal (ZMW)'), keyboardType: TextInputType.number),
                TextField(controller: balanceCtrl, decoration: const InputDecoration(labelText: 'Current balance (ZMW)'), keyboardType: TextInputType.number),
                TextField(controller: rateCtrl, decoration: const InputDecoration(labelText: 'APR (%)'), keyboardType: TextInputType.number),
                DropdownButtonFormField<InterestType>(
                  value: interest,
                  items: InterestType.values
                      .map((i) => DropdownMenuItem(value: i, child: Text(i.label)))
                      .toList(),
                  onChanged: (v) => setLocal(() => interest = v ?? interest),
                  decoration: const InputDecoration(labelText: 'Interest type'),
                ),
                DropdownButtonFormField<PaymentFrequency>(
                  value: frequency,
                  items: PaymentFrequency.values
                      .map((f) => DropdownMenuItem(value: f, child: Text(f.label)))
                      .toList(),
                  onChanged: (v) => setLocal(() => frequency = v ?? frequency),
                  decoration: const InputDecoration(labelText: 'Payment frequency'),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: startDate,
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) setLocal(() => startDate = picked);
                        },
                        icon: const Icon(Icons.date_range),
                        label: Text('Start ${_fmt(startDate)}'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: dueDate,
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) setLocal(() => dueDate = picked);
                        },
                        icon: const Icon(Icons.event),
                        label: Text('Due ${_fmt(dueDate)}'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            if (existing != null)
              TextButton(
                onPressed: () {
                  setState(() => _debts.remove(existing));
                  Navigator.pop(c);
                },
                child: const Text('Delete'),
              ),
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                final newDebt = _Debt(
                  title: titleCtrl.text.trim(),
                  party: partyCtrl.text.trim(),
                  kind: kind,
                  principal: num.tryParse(principalCtrl.text) ?? 0,
                  rateApr: num.tryParse(rateCtrl.text) ?? 0,
                  interest: interest,
                  frequency: frequency,
                  startDate: startDate,
                  dueDate: dueDate,
                  balance: num.tryParse(balanceCtrl.text) ?? (num.tryParse(principalCtrl.text) ?? 0),
                );
                setState(() {
                  if (existing == null) {
                    _debts.add(newDebt);
                  } else {
                    final i = _debts.indexOf(existing);
                    _debts[i] = newDebt..payments = existing.payments;
                  }
                });
                Navigator.pop(c);
              },
              child: Text(existing == null ? 'Add' : 'Save'),
            ),
          ],
        );
      }),
    );
  }

  void _recordPaymentDialog(_Debt debt) {
    final amountCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Record payment'),
        content: TextField(
          controller: amountCtrl,
          decoration: const InputDecoration(labelText: 'Amount (ZMW)'),
          keyboardType: TextInputType.number,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final amt = num.tryParse(amountCtrl.text) ?? 0;
              if (amt > 0) {
                setState(() {
                  debt.payments.add(_Payment(date: DateTime.now(), amount: amt));
                  if (debt.kind == DebtKind.creditor) {
                    debt.balance = (debt.balance - amt).clamp(0, double.infinity);
                  } else {
                    // debtor (they owe you) -> receiving a payment reduces their balance too
                    debt.balance = (debt.balance - amt).clamp(0, double.infinity);
                  }
                });
              }
              Navigator.pop(c);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  String _fmt(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

// Models & helpers (scaffold)
enum DebtFilter { all, creditors, debtors }

enum DebtKind { creditor, debtor }
extension on DebtKind {
  String get label => this == DebtKind.creditor ? 'I owe' : 'Owes me';
}

enum InterestType { none, simple, compound }
extension on InterestType {
  String get label => switch (this) {
        InterestType.none => 'No interest',
        InterestType.simple => 'Simple',
        InterestType.compound => 'Compound',
      };
}

enum PaymentFrequency { once, weekly, monthly, quarterly, annually }
extension on PaymentFrequency {
  String get label => switch (this) {
        PaymentFrequency.once => 'Once',
        PaymentFrequency.weekly => 'Weekly',
        PaymentFrequency.monthly => 'Monthly',
        PaymentFrequency.quarterly => 'Quarterly',
        PaymentFrequency.annually => 'Annually',
      };
}

class _Payment {
  _Payment({required this.date, required this.amount});
  final DateTime date;
  final num amount;
}

class _Debt {
  _Debt({
    required this.title,
    required this.party,
    required this.kind,
    required this.principal,
    required this.rateApr,
    required this.interest,
    required this.frequency,
    required this.startDate,
    required this.dueDate,
    required this.balance,
  });

  String title;
  String party; // bank if creditor, person if debtor
  DebtKind kind;
  num principal;
  num rateApr; // %
  InterestType interest;
  PaymentFrequency frequency;
  DateTime startDate;
  DateTime dueDate;
  num balance;
  List<_Payment> payments = [];

  DateTime nextDueDate() {
    final last = payments.isNotEmpty ? payments.last.date : startDate;
    return switch (frequency) {
      PaymentFrequency.once => dueDate,
      PaymentFrequency.weekly => last.add(const Duration(days: 7)),
      PaymentFrequency.monthly => DateTime(last.year, last.month + 1, last.day),
      PaymentFrequency.quarterly => DateTime(last.year, last.month + 3, last.day),
      PaymentFrequency.annually => DateTime(last.year + 1, last.month, last.day),
    };
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) {
    final Color color = switch (label) {
      'Settled' => Colors.green,
      'Overdue' => Colors.redAccent,
      _ => Colors.orange,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 12)),
    );
  }
}
