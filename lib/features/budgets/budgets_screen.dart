import 'package:flutter/material.dart';
import '../../app/app.dart';

class BudgetsScreen extends StatefulWidget {
  const BudgetsScreen({super.key});

  @override
  State<BudgetsScreen> createState() => _BudgetsScreenState();
}

class _BudgetsScreenState extends State<BudgetsScreen> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  final List<_BudgetItem> _items = [
    _BudgetItem('Food', spent: 550, limit: 1000),
    _BudgetItem('Transport', spent: 120, limit: 200),
    _BudgetItem('Savings', spent: 200, limit: 500),
    _BudgetItem('Rent', spent: 3000, limit: 3000),
  ];

  final Map<String, List<_TemplateItem>> _templates = {
    '50/30/20': [
      _TemplateItem('Needs', percent: 50),
      _TemplateItem('Wants', percent: 30),
      _TemplateItem('Savings', percent: 20),
    ],
    'Zero-Based': [
      _TemplateItem('Housing', percent: 30),
      _TemplateItem('Food', percent: 15),
      _TemplateItem('Transport', percent: 10),
      _TemplateItem('Utilities', percent: 10),
      _TemplateItem('Debt', percent: 10),
      _TemplateItem('Savings', percent: 15),
      _TemplateItem('Giving', percent: 10),
    ],
    'Envelope (basic)': [
      _TemplateItem('Groceries', percent: 20),
      _TemplateItem('Fuel', percent: 10),
      _TemplateItem('Eating Out', percent: 5),
      _TemplateItem('Data/Airtime', percent: 5),
    ],
    'Student': [
      _TemplateItem('Tuition/Fees', percent: 35),
      _TemplateItem('Food', percent: 20),
      _TemplateItem('Transport', percent: 10),
      _TemplateItem('Data/Airtime', percent: 5),
      _TemplateItem('Savings', percent: 10),
      _TemplateItem('Books', percent: 5),
      _TemplateItem('Leisure', percent: 5),
      _TemplateItem('Misc', percent: 10),
    ],
    'Small Business': [
      _TemplateItem('Inventory/COGS', percent: 40),
      _TemplateItem('Marketing', percent: 10),
      _TemplateItem('Rent/Utilities', percent: 15),
      _TemplateItem('Transport', percent: 10),
      _TemplateItem('Savings', percent: 10),
      _TemplateItem('Wages', percent: 10),
      _TemplateItem('Misc', percent: 5),
    ],
  };

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Budgets',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _monthBar(context),
          const SizedBox(height: 8),

          // Overview
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Overview', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  for (final i in _items) _progressItem(i.name, i.spent, i.limit),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _addCategoryDialog,
                          icon: const Icon(Icons.add),
                          label: const Text('Add category'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _autoAllocate,
                          icon: const Icon(Icons.auto_awesome),
                          label: const Text('Auto-allocate from income'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Templates
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Budget templates', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  for (final entry in _templates.entries)
                    _templateTile(entry.key, entry.value),
                ],
              ),
            ),
          ),

          // Manage
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Manage categories', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  ..._items.map(
                    (i) => ListTile(
                      title: Text(i.name),
                      subtitle: Text('ZMW ${i.spent} / ${i.limit}'),
                      trailing: PopupMenuButton<String>(
                        onSelected: (v) {
                          if (v == 'edit') _editCategoryDialog(i);
                          if (v == 'delete') setState(() => _items.remove(i));
                        },
                        itemBuilder: (c) => const [
                          PopupMenuItem(value: 'edit', child: Text('Edit')),
                          PopupMenuItem(value: 'delete', child: Text('Delete')),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      fab: FloatingActionButton.extended(
        onPressed: _addCategoryDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add category'),
      ),
    );
  }

  // UI helpers
  Widget _monthBar(BuildContext context) {
    String label = '${_month.year}-${_month.month.toString().padLeft(2, '0')}';
    return Row(
      children: [
        IconButton(
          tooltip: 'Previous month',
          onPressed: () => setState(() {
            _month = DateTime(_month.year, _month.month - 1);
          }),
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: Center(
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        ),
        IconButton(
          tooltip: 'Next month',
          onPressed: () => setState(() {
            _month = DateTime(_month.year, _month.month + 1);
          }),
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }

  Widget _progressItem(String name, num used, num limit) {
    final progress = (limit == 0 ? 0 : used / limit).clamp(0, 1).toDouble();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(child: Text('$name  ZMW $used / $limit')),
          SizedBox(
            width: 160,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(value: progress, minHeight: 8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _templateTile(String name, List<_TemplateItem> items) {
    return ExpansionTile(
      title: Text(name),
      subtitle: Text(items.map((e) => '${e.name} ${e.percent}%').join(' • ')),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _previewTemplate(name, items),
                  child: const Text('Preview'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  onPressed: () => _applyTemplate(items),
                  child: const Text('Apply'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Actions (scaffolded)
  void _addCategoryDialog() {
    final nameCtrl = TextEditingController();
    final limitCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Add category'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
            const SizedBox(height: 8),
            TextField(controller: limitCtrl, decoration: const InputDecoration(labelText: 'Monthly limit (ZMW)'), keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final name = nameCtrl.text.trim();
              final limit = num.tryParse(limitCtrl.text) ?? 0;
              if (name.isNotEmpty) {
                setState(() => _items.add(_BudgetItem(name, spent: 0, limit: limit)));
              }
              Navigator.pop(c);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _editCategoryDialog(_BudgetItem item) {
    final nameCtrl = TextEditingController(text: item.name);
    final limitCtrl = TextEditingController(text: item.limit.toString());
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Edit category'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
            const SizedBox(height: 8),
            TextField(controller: limitCtrl, decoration: const InputDecoration(labelText: 'Monthly limit (ZMW)'), keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final name = nameCtrl.text.trim();
              final limit = num.tryParse(limitCtrl.text) ?? item.limit;
              if (name.isNotEmpty) {
                setState(() {
                  item
                    ..name = name
                    ..limit = limit;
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

  void _autoAllocate() {
    // Scaffolding: evenly distribute remaining income across categories that have 0 limit
    // This is a placeholder for future income-aware logic.
    setState(() {
      for (final i in _items) {
        if (i.limit == 0) i.limit = 200; // mock default
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Auto-allocated (mock)')));
  }

  void _previewTemplate(String name, List<_TemplateItem> items) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (c) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ...items.map((e) => ListTile(
                  leading: const Icon(Icons.category_outlined),
                  title: Text(e.name),
                  trailing: Text('${e.percent}%'),
                )),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(onPressed: () => Navigator.pop(c), child: const Text('Close')),
            ),
          ],
        ),
      ),
    );
  }

  void _applyTemplate(List<_TemplateItem> items) {
    // Scaffolding: replace current items with template categories, zero spent, 1000 ZMW income baseline
    const totalIncome = 1000; // mock baseline for allocation
    setState(() {
      _items
        ..clear()
        ..addAll(items.map((e) => _BudgetItem(
              e.name,
              spent: 0,
              limit: (totalIncome * (e.percent / 100)).round(),
            )));
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Template applied (mock)')));
  }
}

class _BudgetItem {
  _BudgetItem(this.name, {required this.spent, required this.limit});
  String name;
  num spent;
  num limit;
}

class _TemplateItem {
  const _TemplateItem(this.name, {required this.percent});
  final String name;
  final int percent;
}
