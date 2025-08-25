import 'package:flutter/material.dart';
import '../../app/app.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final List<_Txn> _txns = [
    _Txn('Salary', 5500, TxnType.income, 'Salary', DateTime.now().subtract(const Duration(days: 3))),
    _Txn('Groceries', -320, TxnType.expense, 'Groceries', DateTime.now().subtract(const Duration(days: 2))),
    _Txn('Transport', -60, TxnType.expense, 'Transport', DateTime.now().subtract(const Duration(days: 1))),
    _Txn('Dining', -120, TxnType.expense, 'Dining', DateTime.now().subtract(const Duration(days: 8))),
    _Txn('Freelance', 900, TxnType.income, 'Other', DateTime.now().subtract(const Duration(days: 10))),
    _Txn('Utilities', -450, TxnType.expense, 'Utilities', DateTime.now().subtract(const Duration(days: 12))),
    _Txn('Rent', -2000, TxnType.expense, 'Housing', DateTime.now().subtract(const Duration(days: 20))),
  ];

  // Filters & controls
  PeriodPreset _preset = PeriodPreset.thisMonth;
  DateTimeRange? _customRange;
  TxnTypeFilter _typeFilter = TxnTypeFilter.all;
  String? _categoryFilter; // null = all
  String _search = '';
  bool _sortDesc = true;

  final List<String> _categories = const [
    'Salary', 'Groceries', 'Transport', 'Dining', 'Utilities', 'Housing', 'Health', 'Other'
  ];

  @override
  Widget build(BuildContext context) {
    final list = _applyFilters();
    final tot = _totals(list);
    return AppScaffold(
      title: 'Transactions',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _filtersBar(),
          const SizedBox(height: 12),
          _summaryCard(tot),
          const SizedBox(height: 12),
          _actionsBar(list.length),
          const SizedBox(height: 8),
          Card(
            child: Column(children: [
              const ListTile(title: Text('All transactions')),
              for (int i = 0; i < list.length; i++) _txnTile(list[i], i),
            ]),
          ),
        ],
      ),
      fab: FloatingActionButton.extended(
        onPressed: _addTxnDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
    );
  }

  // UI pieces
  Widget _filtersBar() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Wrap(runSpacing: 8, spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
          DropdownButton<PeriodPreset>(
            value: _preset,
            onChanged: (v) async {
              if (v == null) return;
              if (v == PeriodPreset.custom) {
                final now = DateTime.now();
                final initial = _customRange ?? DateTimeRange(
                  start: DateTime(now.year, now.month, 1),
                  end: DateTime(now.year, now.month + 1, 0),
                );
                final picked = await showDateRangePicker(
                  context: context,
                  firstDate: DateTime(now.year - 3),
                  lastDate: DateTime(now.year + 1),
                  initialDateRange: initial,
                );
                if (picked != null) {
                  setState(() {
                    _preset = v;
                    _customRange = picked;
                  });
                }
              } else {
                setState(() => _preset = v);
              }
            },
            items: PeriodPreset.values
                .map((e) => DropdownMenuItem(value: e, child: Text(e.label)))
                .toList(),
          ),
          DropdownButton<TxnTypeFilter>(
            value: _typeFilter,
            onChanged: (v) => setState(() => _typeFilter = v ?? _typeFilter),
            items: TxnTypeFilter.values
                .map((e) => DropdownMenuItem(value: e, child: Text(e.label)))
                .toList(),
          ),
          DropdownButton<String?>(
            value: _categoryFilter,
            onChanged: (v) => setState(() => _categoryFilter = v),
            items: [
              const DropdownMenuItem(value: null, child: Text('All categories')),
              ..._categories.map((c) => DropdownMenuItem(value: c, child: Text(c)))
            ],
          ),
          SizedBox(
            width: 240,
            child: TextField(
              decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search note or category'),
              onChanged: (v) => setState(() => _search = v.trim()),
            ),
          ),
          const SizedBox(width: 8),
          Row(mainAxisSize: MainAxisSize.min, children: [
            const Text('Newest first'),
            Switch(value: _sortDesc, onChanged: (v) => setState(() => _sortDesc = v)),
          ]),
        ]),
      ),
    );
  }

  Widget _summaryCard(_Totals tot) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          Expanded(child: _kv('Income', 'ZMW ${tot.income.toStringAsFixed(0)}')),
          Expanded(child: _kv('Expenses', 'ZMW ${tot.expenses.abs().toStringAsFixed(0)}')),
          Expanded(child: _kv('Net', 'ZMW ${tot.net.toStringAsFixed(0)}')),
        ]),
      ),
    );
  }

  Widget _actionsBar(int count) {
    return Row(children: [
      Expanded(
        child: Wrap(spacing: 8, runSpacing: 8, children: [
          OutlinedButton.icon(onPressed: () => _mockExport('CSV'), icon: const Icon(Icons.table_view), label: const Text('Export CSV')),
          OutlinedButton.icon(onPressed: () => _mockExport('PDF'), icon: const Icon(Icons.picture_as_pdf), label: const Text('Export PDF')),
        ]),
      ),
      Text('$count items')
    ]);
  }

  Widget _txnTile(_Txn t, int index) {
    return ListTile(
      leading: Icon(t.amount >= 0 ? Icons.south_west : Icons.north_east, color: t.amount >= 0 ? Colors.green : Colors.red),
      title: Text(t.note),
      subtitle: Text('${t.category} • ${_fmt(t.date)}'),
      trailing: Text('ZMW ${t.amount.toStringAsFixed(0)}', style: TextStyle(color: t.amount >= 0 ? Colors.green : Colors.red)),
      onTap: () => _editTxnDialog(t),
      onLongPress: () => _deleteTxn(index),
    );
  }

  // Data ops
  List<_Txn> _applyFilters() {
    final now = DateTime.now();
    DateTime start;
    DateTime end;
    switch (_preset) {
      case PeriodPreset.thisMonth:
        start = DateTime(now.year, now.month, 1);
        end = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
        break;
      case PeriodPreset.lastMonth:
        final m = DateTime(now.year, now.month - 1, 1);
        start = m;
        end = DateTime(m.year, m.month + 1, 0, 23, 59, 59);
        break;
      case PeriodPreset.last3M:
        start = DateTime(now.year, now.month - 2, 1);
        end = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
        break;
      case PeriodPreset.ytd:
        start = DateTime(now.year, 1, 1);
        end = DateTime(now.year + 1, 1, 0, 23, 59, 59);
        break;
      case PeriodPreset.custom:
        final r = _customRange ?? DateTimeRange(start: DateTime(now.year, now.month, 1), end: DateTime(now.year, now.month + 1, 0));
        start = DateTime(r.start.year, r.start.month, r.start.day);
        end = DateTime(r.end.year, r.end.month, r.end.day, 23, 59, 59);
        break;
    }

    var out = _txns.where((t) => !t.date.isBefore(start) && !t.date.isAfter(end));
    if (_typeFilter != TxnTypeFilter.all) {
      out = out.where((t) => _typeFilter == TxnTypeFilter.income ? t.type == TxnType.income : t.type == TxnType.expense);
    }
    if (_categoryFilter != null) {
      out = out.where((t) => t.category == _categoryFilter);
    }
    if (_search.isNotEmpty) {
      out = out.where((t) => t.note.toLowerCase().contains(_search.toLowerCase()) || t.category.toLowerCase().contains(_search.toLowerCase()));
    }

    final list = out.toList();
    list.sort((a, b) => _sortDesc ? b.date.compareTo(a.date) : a.date.compareTo(b.date));
    return list;
  }

  _Totals _totals(List<_Txn> list) {
    num inc = 0, exp = 0;
    for (final t in list) {
      if (t.amount >= 0) inc += t.amount; else exp += t.amount; // exp is negative
    }
    return _Totals(inc, exp, inc + exp);
  }

  void _deleteTxn(int index) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete transaction?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              setState(() => _txns.removeAt(index));
              Navigator.pop(c);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Transaction deleted')));
            },
            child: const Text('Delete'),
          )
        ],
      ),
    );
  }

  // Dialogs
  void _addTxnDialog() => _showTxnDialog();
  void _editTxnDialog(_Txn t) => _showTxnDialog(existing: t);

  void _showTxnDialog({_Txn? existing}) {
    TxnType type = existing?.type ?? TxnType.expense;
    final amountCtrl = TextEditingController(text: existing?.amount.toStringAsFixed(0) ?? '');
    final noteCtrl = TextEditingController(text: existing?.note ?? '');
    String category = existing?.category ?? (_categories.first);
    DateTime date = existing?.date ?? DateTime.now();

    showDialog(
      context: context,
      builder: (c) => StatefulBuilder(builder: (c, setLocal) {
        return AlertDialog(
          title: Text(existing == null ? 'Add transaction' : 'Edit transaction'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<TxnType>(
                  value: type,
                  items: TxnType.values.map((e) => DropdownMenuItem(value: e, child: Text(e.label))).toList(),
                  onChanged: (v) => setLocal(() => type = v ?? type),
                  decoration: const InputDecoration(labelText: 'Type'),
                ),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Amount (ZMW)'),
                ),
                DropdownButtonFormField<String>(
                  value: category,
                  items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => setLocal(() => category = v ?? category),
                  decoration: const InputDecoration(labelText: 'Category'),
                ),
                TextField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(labelText: 'Note'),
                ),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(child: Text('Date: ${_fmt(date)}')),
                  TextButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: date,
                        firstDate: DateTime(DateTime.now().year - 3),
                        lastDate: DateTime(DateTime.now().year + 1),
                      );
                      if (picked != null) setLocal(() => date = picked);
                    },
                    icon: const Icon(Icons.event),
                    label: const Text('Pick date'),
                  )
                ]),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                final amt = num.tryParse(amountCtrl.text) ?? 0;
                final normalized = type == TxnType.expense ? -amt.abs() : amt.abs();
                final built = _Txn(noteCtrl.text.trim().isEmpty ? category : noteCtrl.text.trim(), normalized, type, category, date);
                setState(() {
                  if (existing == null) {
                    _txns.add(built);
                  } else {
                    final i = _txns.indexOf(existing);
                    _txns[i] = built;
                  }
                });
                Navigator.pop(c);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Transaction saved')));
              },
              child: Text(existing == null ? 'Add' : 'Save'),
            )
          ],
        );
      }),
    );
  }

  void _mockExport(String type) {
    final count = _applyFilters().length;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Exported $count rows to $type (mock)')));
  }

  // Helpers
  static String _fmt(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  Widget _kv(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [Expanded(child: Text(k)), Text(v)]),
      );
}

// Models & enums
class _Txn {
  _Txn(this.note, this.amount, this.type, this.category, this.date);
  String note;
  num amount; // negative for expenses, positive for income
  TxnType type;
  String category;
  DateTime date;
}

enum TxnType { income, expense }
extension on TxnType {
  String get label => this == TxnType.income ? 'Income' : 'Expense';
}

enum TxnTypeFilter { all, income, expense }
extension on TxnTypeFilter {
  String get label => switch (this) {
        TxnTypeFilter.all => 'All types',
        TxnTypeFilter.income => 'Income',
        TxnTypeFilter.expense => 'Expense',
      };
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

class _Totals {
  _Totals(this.income, this.expenses, this.net);
  final num income;
  final num expenses; // negative
  final num net;
}
