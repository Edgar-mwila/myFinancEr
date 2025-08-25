import 'package:flutter/material.dart';
import '../../app/app.dart';

class QuickAddScreen extends StatefulWidget {
  const QuickAddScreen({super.key});

  @override
  State<QuickAddScreen> createState() => _QuickAddScreenState();
}

class _QuickAddScreenState extends State<QuickAddScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  String _type = 'expense';
  String _category = 'Food';
  DateTime _date = DateTime.now();
  bool _forecast = false;
  String? _project;
  String? _goal;

  final List<String> _expenseCategories = const ['Food', 'Transport', 'Rent', 'Personal', 'Utilities', 'Health', 'Education'];
  final List<String> _incomeCategories = const ['Salary', 'Business', 'Interest', 'Gift', 'Other'];
  final List<String> _projectOptions = const ['None', 'Build a House', 'Start Poultry', 'Open Shop', 'Freelance'];
  final List<String> _goalOptions = const ['None', 'Emergency Fund', 'Buy a Car', 'School Fees', 'Travel', 'Custom'];

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Quick Add',
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'expense', label: Text('Expense'), icon: Icon(Icons.remove_circle)),
                  ButtonSegment(value: 'income', label: Text('Income'), icon: Icon(Icons.add_circle)),
                ],
                selected: {_type},
                onSelectionChanged: (s) => setState(() {
                  _type = s.first;
                  // reset category to first of relevant list to avoid stale selection
                  _category = _type == 'expense' ? _expenseCategories.first : _incomeCategories.first;
                }),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _amountCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Amount (ZMW)'),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Enter amount';
                  final n = num.tryParse(v);
                  if (n == null) return 'Enter a valid number';
                  if (n <= 0) return 'Amount must be > 0';
                  return null;
                },
              ),
              const SizedBox(height: 8),
              Wrap(spacing: 8, children: [
                for (final amt in [50, 100, 200, 500])
                  ActionChip(label: Text('+$amt'), onPressed: () {
                    final current = num.tryParse(_amountCtrl.text) ?? 0;
                    _amountCtrl.text = (current + amt).toString();
                    setState(() {});
                  }),
              ]),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _category,
                items: (_type == 'expense' ? _expenseCategories : _incomeCategories)
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _category = v ?? _category),
                decoration: const InputDecoration(labelText: 'Category'),
              ),
              const SizedBox(height: 12),
              Wrap(spacing: 8, children: [
                ActionChip(label: const Text('AI: Groceries?'), onPressed: () => setState(() => _category = 'Food')),
                ActionChip(label: const Text('AI: Transport?'), onPressed: () => setState(() => _category = 'Transport')),
                if (_type == 'income')
                  ActionChip(label: const Text('AI: Salary?'), onPressed: () => setState(() => _category = 'Salary')),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _date,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) setState(() => _date = picked);
                    },
                    icon: const Icon(Icons.today),
                    label: Text('${_date.year}-${_date.month.toString().padLeft(2, '0')}-${_date.day.toString().padLeft(2, '0')}'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: CheckboxListTile(
                    value: _forecast,
                    onChanged: (v) => setState(() => _forecast = v ?? false),
                    title: const Text('Forecast'),
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                ),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _project ?? 'None',
                    items: _projectOptions.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                    onChanged: (v) => setState(() => _project = (v == 'None') ? null : v),
                    decoration: const InputDecoration(labelText: 'Link to Project'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _goal ?? 'None',
                    items: _goalOptions.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                    onChanged: (v) => setState(() => _goal = (v == 'None') ? null : v),
                    decoration: const InputDecoration(labelText: 'Link to Goal'),
                  ),
                ),
              ]),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteCtrl,
                decoration: const InputDecoration(labelText: 'Notes'),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => _save(closeAfter: true),
                icon: const Icon(Icons.save),
                label: const Text('Save'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => _save(closeAfter: false),
                icon: const Icon(Icons.add_circle_outline),
                label: const Text('Save & add another'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _save({required bool closeAfter}) {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final amt = num.parse(_amountCtrl.text);
    final sign = _type == 'income' ? 1 : -1;
    final summary = StringBuffer()
      ..write('${_type == "income" ? 'Income' : 'Expense'} ')
      ..write('ZMW ${(amt * sign).toStringAsFixed(0)} ')
      ..write('• $_category • ')
      ..write('${_date.year}-${_date.month.toString().padLeft(2, '0')}-${_date.day.toString().padLeft(2, '0')}');
    if (_project != null) summary.write(' • Project: $_project');
    if (_goal != null) summary.write(' • Goal: $_goal');
    if (_forecast) summary.write(' • Forecast');

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Saved locally (mock): ${summary.toString()}')),
    );

    if (closeAfter) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _amountCtrl.clear();
        _noteCtrl.clear();
        _date = DateTime.now();
        _forecast = false;
        _project = null;
        _goal = null;
      });
    }
  }
}
