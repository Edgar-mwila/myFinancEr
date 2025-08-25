import 'package:flutter/material.dart';
import '../../app/app.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  PeriodPreset _preset = PeriodPreset.thisMonth;
  DateTime _from = _startOfMonth(DateTime.now());
  DateTime _to = _endOfMonth(DateTime.now());

  // Mock balances/assumptions for KPIs
  num emergencyFund = 7500; // ZMW
  num monthlyDebtPayments = 1800; // ZMW

  final List<_Txn> _txns = _mockTransactions();

  static DateTime _startOfMonth(DateTime d) => DateTime(d.year, d.month, 1);
  static DateTime _endOfMonth(DateTime d) => DateTime(d.year, d.month + 1, 0);

  List<_Txn> get _filteredTxns => _txns.where((t) => !t.date.isBefore(_from) && !t.date.isAfter(_to)).toList()
    ..sort((a, b) => b.date.compareTo(a.date));

  num get _income => _filteredTxns.where((t) => t.amount > 0).fold<num>(0, (a, t) => a + t.amount);
  num get _expenses => _filteredTxns.where((t) => t.amount < 0).fold<num>(0, (a, t) => a + t.amount.abs());

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Reports',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _periodFilterCard(),
          const SizedBox(height: 12),
          _kpiCards(),
          const SizedBox(height: 12),
          _summaryCard(),
          const SizedBox(height: 12),
          _categoryBreakdown(),
          const SizedBox(height: 12),
          _trendsCard(),
          const SizedBox(height: 12),
          _recentTransactions(),
          const SizedBox(height: 12),
          _exportCard(),
        ],
      ),
    );
  }

  // Widgets
  Widget _periodFilterCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Period', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            for (final p in PeriodPreset.values)
              ChoiceChip(
                label: Text(p.label),
                selected: _preset == p,
                onSelected: (_) => _applyPreset(p),
              ),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(context: context, initialDate: _from, firstDate: DateTime(2000), lastDate: DateTime(2100));
                  if (picked != null) setState(() { _from = picked; _preset = PeriodPreset.custom; });
                },
                icon: const Icon(Icons.calendar_today),
                label: Text('From ${_fmt(_from)}'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(context: context, initialDate: _to, firstDate: DateTime(2000), lastDate: DateTime(2100));
                  if (picked != null) setState(() { _to = picked; _preset = PeriodPreset.custom; });
                },
                icon: const Icon(Icons.event),
                label: Text('To ${_fmt(_to)}'),
              ),
            ),
          ])
        ]),
      ),
    );
  }

  Widget _kpiCards() {
    final income = _income;
    final expenses = _expenses;
    final savings = (income - expenses).clamp(0, double.infinity);
    final savingsRate = income == 0 ? 0 : (savings / income) * 100;
    final dsr = income == 0 ? 0 : (monthlyDebtPayments / income) * 100; // debt service ratio over the filtered period income
    final monthlyExpenses = _avgMonthlyExpenses();
    final emergencyMonths = monthlyExpenses == 0 ? 0 : emergencyFund / monthlyExpenses;

    final items = [
      ('Savings Rate', '${savingsRate.toStringAsFixed(0)}%'),
      ('Debt Service Ratio', '${dsr.toStringAsFixed(0)}%'),
      ('Emergency Months', emergencyMonths.toStringAsFixed(1)),
    ];
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final i in items)
          SizedBox(
            width: 300,
            child: Card(
              child: ListTile(
                title: Text(i.$1),
                trailing: Text(i.$2, style: Theme.of(context).textTheme.titleLarge),
              ),
            ),
          ),
      ],
    );
  }

  Widget _summaryCard() {
    final income = _income;
    final expenses = _expenses;
    final net = income - expenses;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Income vs Expenses', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: _kv('Income', 'ZMW ${income.toStringAsFixed(0)}')),
            Expanded(child: _kv('Expenses', 'ZMW ${expenses.toStringAsFixed(0)}')),
            Expanded(child: _kv('Net', 'ZMW ${net.toStringAsFixed(0)}')),
          ]),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: (income + expenses) == 0 ? 0.5 : income / (income + expenses),
            minHeight: 8,
          ),
        ]),
      ),
    );
  }

  Widget _categoryBreakdown() {
    // Expenses by category
    final expTxns = _filteredTxns.where((t) => t.amount < 0).toList();
    final totals = <String, num>{};
    for (final t in expTxns) {
      totals[t.category] = (totals[t.category] ?? 0) + t.amount.abs();
    }
    final totalExp = totals.values.fold<num>(0, (a, b) => a + b);
    final items = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Expense breakdown by category', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (items.isEmpty) const Text('No expenses in this period') else ...[
            for (final e in items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text(e.key)),
                    Text('ZMW ${e.value.toStringAsFixed(0)} • ${(totalExp == 0 ? 0 : (e.value / totalExp) * 100).toStringAsFixed(0)}%'),
                  ]),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(value: totalExp == 0 ? 0 : (e.value / totalExp).toDouble()),
                ]),
              ),
          ]
        ]),
      ),
    );
  }

  Widget _trendsCard() {
    // Simple last 6 months table
    final now = DateTime.now();
    final rows = <(_MonthKey, num income, num expense)>[];
    for (int i = 5; i >= 0; i--) {
      final m = DateTime(now.year, now.month - i, 1);
      final start = DateTime(m.year, m.month, 1);
      final end = DateTime(m.year, m.month + 1, 0);
      final monthTxns = _txns.where((t) => !t.date.isBefore(start) && !t.date.isAfter(end));
      final inc = monthTxns.where((t) => t.amount > 0).fold<num>(0, (a, t) => a + t.amount);
      final exp = monthTxns.where((t) => t.amount < 0).fold<num>(0, (a, t) => a + t.amount.abs());
      rows.add((_MonthKey(m.year, m.month), inc, exp));
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Trends (last 6 months)', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Column(children: [
            Row(children: const [
              Expanded(child: Text('Month', style: TextStyle(fontWeight: FontWeight.bold))),
              Expanded(child: Text('Income', style: TextStyle(fontWeight: FontWeight.bold))),
              Expanded(child: Text('Expenses', style: TextStyle(fontWeight: FontWeight.bold))),
              Expanded(child: Text('Net', style: TextStyle(fontWeight: FontWeight.bold))),
            ]),
            const Divider(),
            for (final r in rows)
              Row(children: [
                Expanded(child: Text(r.$1.label)),
                Expanded(child: Text('ZMW ${r.$2.toStringAsFixed(0)}')),
                Expanded(child: Text('ZMW ${r.$3.toStringAsFixed(0)}')),
                Expanded(child: Text('ZMW ${(r.$2 - r.$3).toStringAsFixed(0)}')),
              ])
          ])
        ]),
      ),
    );
  }

  Widget _recentTransactions() {
    final txns = _filteredTxns.take(8).toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Recent transactions', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (txns.isEmpty) const Text('No transactions in this period') else ...[
            for (final t in txns)
              ListTile(
                leading: Icon(t.amount >= 0 ? Icons.south_west : Icons.north_east, color: t.amount >= 0 ? Colors.green : Colors.red),
                title: Text('${t.amount >= 0 ? '+' : '-'}ZMW ${t.amount.abs().toStringAsFixed(0)}  •  ${t.category}'),
                subtitle: Text(_fmt(t.date)),
              )
          ]
        ]),
      ),
    );
  }

  Widget _exportCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          const Expanded(child: Text('Export statement (PDF) or CSV transactions')),
          FilledButton(
            onPressed: () => _mockExport('PDF'),
            child: const Text('Export PDF'),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: () => _mockExport('CSV'),
            child: const Text('Export CSV'),
          ),
        ]),
      ),
    );
  }

  // Helpers
  void _applyPreset(PeriodPreset p) {
    setState(() {
      _preset = p;
      final now = DateTime.now();
      switch (p) {
        case PeriodPreset.thisMonth:
          _from = _startOfMonth(now);
          _to = _endOfMonth(now);
          break;
        case PeriodPreset.lastMonth:
          final last = DateTime(now.year, now.month - 1, 1);
          _from = _startOfMonth(last);
          _to = _endOfMonth(last);
          break;
        case PeriodPreset.last3M:
          _to = _endOfMonth(now);
          _from = DateTime(now.year, now.month - 2, 1);
          break;
        case PeriodPreset.ytd:
          _from = DateTime(now.year, 1, 1);
          _to = _endOfMonth(now);
          break;
        case PeriodPreset.custom:
          // Keep current custom range
          break;
      }
    });
  }

  num _avgMonthlyExpenses() {
    // Average monthly expenses over last 3 months from mock data
    final now = DateTime.now();
    num total = 0;
    for (int i = 0; i < 3; i++) {
      final m = DateTime(now.year, now.month - i, 1);
      final start = DateTime(m.year, m.month, 1);
      final end = DateTime(m.year, m.month + 1, 0);
      final exp = _txns.where((t) => !t.date.isBefore(start) && !t.date.isAfter(end) && t.amount < 0)
          .fold<num>(0, (a, t) => a + t.amount.abs());
      total += exp;
    }
    return total / 3;
  }

  static String _fmt(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

// Small UI helpers within the state
extension _ReportsHelpers on _ReportsScreenState {
  Widget _kv(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(children: [Expanded(child: Text(k)), Text(v)]),
      );

  void _mockExport(String type) {
    final count = _filteredTxns.length;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Exported $count records to $type (mock)')),
    );
  }
}

enum PeriodPreset { thisMonth, lastMonth, last3M, ytd, custom }
extension on PeriodPreset {
  String get label => switch (this) {
        PeriodPreset.thisMonth => 'This month',
        PeriodPreset.lastMonth => 'Last month',
        PeriodPreset.last3M => 'Last 3 months',
        PeriodPreset.ytd => 'YTD',
        PeriodPreset.custom => 'Custom',
      };
}

class _Txn {
  _Txn(this.date, this.amount, this.category);
  DateTime date;
  num amount; // + income, - expense
  String category;
}

class _MonthKey {
  final int year;
  final int month;
  const _MonthKey(this.year, this.month);
  String get label {
    const months = [
      'Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'
    ];
    return '${months[month - 1]} $year';
  }
}

List<_Txn> _mockTransactions() {
  final now = DateTime.now();
  final List<_Txn> txns = [];
  void add(int daysAgo, num amount, String category) {
    txns.add(_Txn(now.subtract(Duration(days: daysAgo)), amount, category));
  }
  // Income
  add(3, 5200, 'Salary');
  add(33, 5200, 'Salary');
  add(63, 5200, 'Salary');
  add(10, 600, 'Freelance');
  // Expenses current month
  add(1, -120, 'Food');
  add(2, -60, 'Transport');
  add(4, -300, 'Rent');
  add(6, -80, 'Utilities');
  add(8, -50, 'Personal');
  add(12, -200, 'Health');
  // Expenses previous months
  add(34, -110, 'Food');
  add(36, -60, 'Transport');
  add(40, -300, 'Rent');
  add(60, -100, 'Food');
  add(65, -60, 'Transport');
  add(70, -300, 'Rent');
  return txns;
}
