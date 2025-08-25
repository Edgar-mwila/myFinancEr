import 'package:flutter/material.dart';
import '../../app/app.dart';
import '../../app/widgets/education_card.dart';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  GoalCategory? _filter; // null = all
  final List<_Goal> _goals = [
    _Goal(
      title: 'Emergency Fund',
      category: GoalCategory.saving,
      targetAmount: 3000,
      savedAmount: 1200,
      deadline: DateTime.now().add(const Duration(days: 180)),
    ),
    _Goal(
      title: 'School Fees (Term 3)',
      category: GoalCategory.education,
      targetAmount: 1000,
      savedAmount: 550,
      deadline: DateTime.now().add(const Duration(days: 90)),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final items = _filter == null
        ? _goals
        : _goals.where((g) => g.category == _filter).toList();
    return AppScaffold(
      title: 'Goals',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _templatesRow(),
          const SizedBox(height: 8),
          _filterChips(),
          const SizedBox(height: 8),
          ...items.map(_goalCard),
          const SizedBox(height: 8),
          _aiTipsCard(),
          const EducationCard(
            title: 'Emergency Fund 101',
            body: 'Aim for 3–6 months of expenses. Calculate, set a goal, and automate contributions.',
          )
        ],
      ),
      fab: FloatingActionButton.extended(
        onPressed: _addGoalDialog,
        icon: const Icon(Icons.add),
        label: const Text('New goal'),
      ),
    );
  }

  // Quick templates
  Widget _templatesRow() {
    final templates = [
      ('Emergency Fund', GoalCategory.saving, 0),
      ('Buy a Car', GoalCategory.purchase, 0),
      ('School Fees', GoalCategory.education, 0),
      ('Travel', GoalCategory.travel, 0),
      ('Custom', GoalCategory.custom, 0),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final t in templates)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ActionChip(
                label: Text(t.$1),
                onPressed: () => _addGoalDialog(preset: t.$1, category: t.$2),
              ),
            ),
        ],
      ),
    );
  }

  Widget _filterChips() {
    return Wrap(
      spacing: 8,
      children: [
        ChoiceChip(
          label: const Text('All'),
          selected: _filter == null,
          onSelected: (_) => setState(() => _filter = null),
        ),
        for (final c in GoalCategory.values)
          ChoiceChip(
            label: Text(c.label),
            selected: _filter == c,
            onSelected: (_) => setState(() => _filter = c),
          ),
      ],
    );
  }

  Widget _goalCard(_Goal g) {
    final progress = (g.savedAmount / g.targetAmount).clamp(0, 1).toDouble();
    final monthsLeft = g.monthsLeft();
    final monthlyNeeded = g.monthlyRequired();
    final achieved = g.savedAmount >= g.targetAmount;
    return Card(
      child: InkWell(
        onTap: () => _openGoalDetail(g),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(g.title, style: Theme.of(context).textTheme.titleMedium),
                  ),
                  _StatusChip(label: achieved ? 'Achieved' : 'Active'),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(value: progress),
              const SizedBox(height: 6),
              Text('ZMW ${g.savedAmount.toStringAsFixed(0)} / ${g.targetAmount.toStringAsFixed(0)}'),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(child: Text('Due: ${_fmt(g.deadline)} • ${g.category.label}')),
                  if (!achieved) Text('~ZMW ${monthlyNeeded.toStringAsFixed(0)}/mo'),
                ],
              ),
              if (!achieved && monthsLeft > 0)
                Text('About $monthsLeft months left'),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _contributeDialog(g),
                      icon: const Icon(Icons.savings_outlined),
                      label: const Text('Contribute'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _editGoalDialog(g),
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit'),
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  // Detail bottom sheet
  void _openGoalDetail(_Goal g) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (c) => DraggableScrollableSheet(
        expand: false,
        builder: (_, ctl) => ListView(
          controller: ctl,
          padding: const EdgeInsets.all(16),
          children: [
            ListTile(
              leading: const Icon(Icons.flag_outlined),
              title: Text(g.title),
              subtitle: Text('${g.category.label} • Target ZMW ${g.targetAmount}'),
            ),
            ListTile(
              leading: const Icon(Icons.date_range),
              title: Text('Deadline ${_fmt(g.deadline)}'),
              subtitle: Text('Monthly needed: ZMW ${g.monthlyRequired().toStringAsFixed(0)}'),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.pop(c);
                      _contributeDialog(g);
                    },
                    icon: const Icon(Icons.savings_outlined),
                    label: const Text('Contribute'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(c);
                      _editGoalDialog(g);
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
                setState(() => g.savedAmount = g.targetAmount);
                Navigator.pop(c);
              },
              icon: const Icon(Icons.check_circle_outline),
              label: const Text('Mark as achieved'),
            ),
            const Divider(height: 24),
            Text('Contributions', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (g.contributions.isEmpty)
              const Text('No contributions yet')
            else
              ...g.contributions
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

  // AI tips
  Widget _aiTipsCard() {
    if (_goals.isEmpty) return const SizedBox.shrink();
    final active = _goals.where((g) => g.savedAmount < g.targetAmount).toList();
    if (active.isEmpty) return const SizedBox.shrink();
    active.sort((a, b) => a.monthlyRequired().compareTo(b.monthlyRequired()));
    final next = active.first;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('AI Tips', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text('Focus on "${next.title}" next. Save about ZMW ${next.monthlyRequired().toStringAsFixed(0)} per month to hit your deadline.'),
            const SizedBox(height: 6),
            const Text('Tip: Automate a standing order the day after payday.'),
          ],
        ),
      ),
    );
  }

  // Dialogs
  void _addGoalDialog({String? preset, GoalCategory? category}) {
    _showGoalForm(preset: preset, category: category);
  }

  void _editGoalDialog(_Goal g) {
    _showGoalForm(existing: g);
  }

  void _showGoalForm({String? preset, GoalCategory? category, _Goal? existing}) {
    final titleCtrl = TextEditingController(text: existing?.title ?? preset ?? '');
    final targetCtrl = TextEditingController(text: existing?.targetAmount.toString() ?? '');
    final savedCtrl = TextEditingController(text: existing?.savedAmount.toString() ?? '');
    GoalCategory cat = existing?.category ?? category ?? GoalCategory.saving;
    DateTime deadline = existing?.deadline ?? DateTime.now().add(const Duration(days: 120));

    showDialog(
      context: context,
      builder: (c) => StatefulBuilder(builder: (c, setLocal) {
        return AlertDialog(
          title: Text(existing == null ? 'New goal' : 'Edit goal'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<GoalCategory>(
                  value: cat,
                  items: GoalCategory.values
                      .map((gc) => DropdownMenuItem(value: gc, child: Text(gc.label)))
                      .toList(),
                  onChanged: (v) => setLocal(() => cat = v ?? cat),
                  decoration: const InputDecoration(labelText: 'Category'),
                ),
                TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
                TextField(controller: targetCtrl, decoration: const InputDecoration(labelText: 'Target amount (ZMW)'), keyboardType: TextInputType.number),
                TextField(controller: savedCtrl, decoration: const InputDecoration(labelText: 'Already saved (ZMW)'), keyboardType: TextInputType.number),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: deadline,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) setLocal(() => deadline = picked);
                  },
                  icon: const Icon(Icons.date_range),
                  label: Text('Deadline ${_fmt(deadline)}'),
                ),
              ],
            ),
          ),
          actions: [
            if (existing != null)
              TextButton(
                onPressed: () {
                  setState(() => _goals.remove(existing));
                  Navigator.pop(c);
                },
                child: const Text('Delete'),
              ),
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                final goal = _Goal(
                  title: titleCtrl.text.trim(),
                  category: cat,
                  targetAmount: num.tryParse(targetCtrl.text) ?? 0,
                  savedAmount: num.tryParse(savedCtrl.text) ?? 0,
                  deadline: deadline,
                );
                setState(() {
                  if (existing == null) {
                    _goals.add(goal);
                  } else {
                    final i = _goals.indexOf(existing);
                    _goals[i] = goal..contributions = existing.contributions;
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

  void _contributeDialog(_Goal g) {
    final amountCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Contribute to goal'),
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
                  g.contributions.add(_Contribution(date: DateTime.now(), amount: amt));
                  g.savedAmount += amt;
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

// Models
enum GoalCategory { saving, purchase, education, travel, custom }
extension on GoalCategory {
  String get label => switch (this) {
        GoalCategory.saving => 'Saving',
        GoalCategory.purchase => 'Purchase',
        GoalCategory.education => 'Education',
        GoalCategory.travel => 'Travel',
        GoalCategory.custom => 'Custom',
      };
}

class _Contribution {
  _Contribution({required this.date, required this.amount});
  final DateTime date;
  final num amount;
}

class _Goal {
  _Goal({
    required this.title,
    required this.category,
    required this.targetAmount,
    required this.savedAmount,
    required this.deadline,
  });
  String title;
  GoalCategory category;
  num targetAmount;
  num savedAmount;
  DateTime deadline;
  List<_Contribution> contributions = [];

  int monthsLeft() {
    final now = DateTime.now();
    int m = (deadline.year - now.year) * 12 + (deadline.month - now.month);
    return m < 0 ? 0 : m;
  }

  num monthlyRequired() {
    final remaining = (targetAmount - savedAmount).clamp(0, double.infinity);
    final m = monthsLeft();
    return m == 0 ? remaining : (remaining / m);
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) {
    final Color color = label == 'Achieved' ? Colors.green : Colors.orange;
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
