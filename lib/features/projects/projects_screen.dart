import 'package:flutter/material.dart';
import '../../app/app.dart';
import '../../app/widgets/education_card.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  final List<_Project> _projects = [
    _Project(
      name: 'Build a House',
      description: 'CAPEX/OPEX planner, milestones, procurement',
      category: ProjectCategory.construction,
      startDate: DateTime.now().subtract(const Duration(days: 30)),
      endDate: DateTime.now().add(const Duration(days: 270)),
      budget: 250000,
    )
      ..milestones.addAll([
        _Milestone(title: 'Land purchase', due: DateTime.now().subtract(const Duration(days: 20)), done: true),
        _Milestone(title: 'Foundation', due: DateTime.now().add(const Duration(days: 20))),
      ])
      ..txns.addAll([
        _Txn(date: DateTime.now().subtract(const Duration(days: 15)), amount: -50000, note: 'Land payment'),
        _Txn(date: DateTime.now().subtract(const Duration(days: 3)), amount: -12000, note: 'Materials'),
      ]),
    _Project(
      name: 'Start Poultry',
      description: 'Starter kit, feed schedule, cash-flow',
      category: ProjectCategory.agri,
      startDate: DateTime.now(),
      endDate: DateTime.now().add(const Duration(days: 120)),
      budget: 15000,
    )
      ..txns.addAll([
        _Txn(date: DateTime.now().add(const Duration(days: 30)), amount: 8000, note: 'Projected sales batch 1', forecast: true),
        _Txn(date: DateTime.now().add(const Duration(days: 60)), amount: -4000, note: 'Feed purchase', forecast: true),
      ]),
  ];

  ProjectCategory? _filter;

  @override
  Widget build(BuildContext context) {
    final items = _filter == null
        ? _projects
        : _projects.where((p) => p.category == _filter).toList();
    return AppScaffold(
      title: 'Projects & Business',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _templatesRow(),
          const SizedBox(height: 8),
          _filterChips(),
          const SizedBox(height: 8),
          ...items.map(_projectCard),
          const SizedBox(height: 8),
          const EducationCard(
            title: 'Cash-flow What-ifs',
            body: 'Simulate cost +10% or sales delay scenarios to understand risk.',
          ),
        ],
      ),
      fab: FloatingActionButton.extended(
        onPressed: _addProjectDialog,
        icon: const Icon(Icons.addchart),
        label: const Text('New project'),
      ),
    );
  }

  Widget _templatesRow() {
    final templates = [
      ('Build a House', ProjectCategory.construction),
      ('Start Poultry', ProjectCategory.agri),
      ('Open Shop', ProjectCategory.retail),
      ('Freelance', ProjectCategory.services),
      ('Custom', ProjectCategory.custom),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(children: [
        for (final t in templates)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ActionChip(
              label: Text(t.$1),
              onPressed: () => _addProjectDialog(preset: t.$1, category: t.$2),
            ),
          ),
      ]),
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
        for (final c in ProjectCategory.values)
          ChoiceChip(
            label: Text(c.label),
            selected: _filter == c,
            onSelected: (_) => setState(() => _filter = c),
          ),
      ],
    );
  }

  Widget _projectCard(_Project p) {
    final spent = p.spent();
    final revenue = p.revenue();
    final net = revenue + spent; // spent is negative
    final progress = (spent.abs() / (p.budget == 0 ? 1 : p.budget)).clamp(0, 1).toDouble();
    final achieved = DateTime.now().isAfter(p.endDate) || p.milestones.isNotEmpty && p.milestones.every((m) => m.done);
    return Card(
      child: InkWell(
        onTap: () => _openProjectDetail(p),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(p.name, style: Theme.of(context).textTheme.titleMedium)),
              _StatusChip(label: achieved ? 'Completed' : 'Active'),
            ]),
            const SizedBox(height: 8),
            Text(p.description, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: progress),
            const SizedBox(height: 6),
            Row(children: [
              Expanded(child: Text('Budget ZMW ${p.budget.toStringAsFixed(0)}')),
              Text('Spent ZMW ${spent.abs().toStringAsFixed(0)}'),
            ]),
            Row(children: [
              Expanded(child: Text('Revenue ZMW ${revenue.toStringAsFixed(0)}')),
              Text('Net ZMW ${net.toStringAsFixed(0)}'),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _addTxnDialog(p, income: false),
                  icon: const Icon(Icons.remove_circle_outline),
                  label: const Text('Add expense'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _addTxnDialog(p, income: true),
                  icon: const Icon(Icons.add_circle_outline),
                  label: const Text('Add income'),
                ),
              ),
            ]),
          ]),
        ),
      ),
    );
  }

  void _openProjectDetail(_Project p) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (c) => DefaultTabController(
        length: 4,
        child: DraggableScrollableSheet(
          expand: false,
          builder: (_, ctl) => Column(children: [
            ListTile(
              title: Text(p.name),
              subtitle: Text('${p.category.label} • ${_fmt(p.startDate)} → ${_fmt(p.endDate)}'),
              trailing: IconButton(icon: const Icon(Icons.edit), onPressed: () { Navigator.pop(c); _editProjectDialog(p); }),
            ),
            const TabBar(tabs: [
              Tab(text: 'Overview'),
              Tab(text: 'Milestones'),
              Tab(text: 'Cash Flow'),
              Tab(text: 'What-ifs'),
            ]),
            Expanded(
              child: TabBarView(children: [
                _overviewTab(p),
                _milestonesTab(p),
                _cashflowTab(p),
                _whatIfsTab(p),
              ]),
            )
          ]),
        ),
      ),
    );
  }

  Widget _overviewTab(_Project p) {
    final spent = p.spent();
    final revenue = p.revenue();
    final net = revenue + spent;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _kvRow('Budget', 'ZMW ${p.budget.toStringAsFixed(0)}'),
        _kvRow('Spent', 'ZMW ${spent.abs().toStringAsFixed(0)}'),
        _kvRow('Revenue', 'ZMW ${revenue.toStringAsFixed(0)}'),
        _kvRow('Net', 'ZMW ${net.toStringAsFixed(0)}'),
        const Divider(height: 24),
        Text('Recent activity', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        ...p.txns.take(5).map((t) => ListTile(
              leading: Icon(t.amount >= 0 ? Icons.south_west : Icons.north_east, color: t.amount >= 0 ? Colors.green : Colors.red),
              title: Text('${t.amount >= 0 ? '+' : ''}ZMW ${t.amount.toStringAsFixed(0)}'),
              subtitle: Text('${_fmt(t.date)} • ${t.note}${t.forecast ? ' (forecast)' : ''}'),
            )),
      ],
    );
  }

  Widget _milestonesTab(_Project p) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (int i = 0; i < p.milestones.length; i++)
          Card(
            child: ListTile(
              leading: Checkbox(
                value: p.milestones[i].done,
                onChanged: (v) => setState(() => p.milestones[i].done = v ?? false),
              ),
              title: Text(p.milestones[i].title),
              subtitle: Text('Due ${_fmt(p.milestones[i].due)}'),
              trailing: Wrap(spacing: 0, children: [
                IconButton(
                  tooltip: 'Edit',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _editMilestoneDialog(p, i),
                ),
                IconButton(
                  tooltip: 'Delete',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => setState(() => p.milestones.removeAt(i)),
                ),
              ]),
            ),
          ),
        OutlinedButton.icon(
          onPressed: () => _addMilestoneDialog(p),
          icon: const Icon(Icons.flag_outlined),
          label: const Text('Add milestone'),
        ),
      ],
    );
  }

  Widget _cashflowTab(_Project p) {
    final income = p.txns.where((t) => t.amount >= 0).toList();
    final expenses = p.txns.where((t) => t.amount < 0).toList();
    final totalIncome = p.revenue();
    final totalExpenses = p.spent().abs();
    final net = totalIncome - totalExpenses;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Summary header
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              Expanded(child: _kvRow('Income', 'ZMW ${totalIncome.toStringAsFixed(0)}')),
              Expanded(child: _kvRow('Expenses', 'ZMW ${totalExpenses.toStringAsFixed(0)}')),
              Expanded(child: _kvRow('Net', 'ZMW ${net.toStringAsFixed(0)}')),
            ]),
          ),
        ),
        const SizedBox(height: 8),
        Text('Income', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        if (income.isEmpty)
          const Text('No income yet')
        else
          ...income.map((t) {
            final idx = p.txns.indexOf(t);
            return _txnTileWithActions(p, idx);
          }),
        const SizedBox(height: 12),
        Text('Expenses', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        if (expenses.isEmpty)
          const Text('No expenses yet')
        else
          ...expenses.map((t) {
            final idx = p.txns.indexOf(t);
            return _txnTileWithActions(p, idx);
          }),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: FilledButton.icon(onPressed: () => _addTxnDialog(p, income: true), icon: const Icon(Icons.add), label: const Text('Add income'))),
          const SizedBox(width: 8),
          Expanded(child: OutlinedButton.icon(onPressed: () => _addTxnDialog(p, income: false), icon: const Icon(Icons.remove), label: const Text('Add expense'))),
        ])
      ],
    );
  }

  Widget _whatIfsTab(_Project p) {
    // Simple simulators: cost +10%, revenue -10%, delay
    final spent = p.spent().abs();
    final revenue = p.revenue();
    final baseNet = revenue - spent;
    final scenarios = [
      ('Costs +10%', revenue - spent * 1.10),
      ('Revenue -10%', revenue * 0.90 - spent),
      ('Delay 1 month', baseNet - 0),
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final s in scenarios)
          Card(
            child: ListTile(
              leading: const Icon(Icons.science_outlined),
              title: Text(s.$1),
              subtitle: Text('Projected net: ZMW ${s.$2.toStringAsFixed(0)}'),
            ),
          ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _addForecastDialog(p),
          icon: const Icon(Icons.trending_up),
          label: const Text('Add forecast'),
        ),
      ],
    );
  }

  

  Widget _txnTileWithActions(_Project p, int index) {
    final t = p.txns[index];
    return Card(
      child: ListTile(
        leading: Icon(t.amount >= 0 ? Icons.south_west : Icons.north_east, color: t.amount >= 0 ? Colors.green : Colors.red),
        title: Text('${t.amount >= 0 ? '+' : ''}ZMW ${t.amount.toStringAsFixed(0)}'),
        subtitle: Text('${_fmt(t.date)} • ${t.note}${t.forecast ? ' (forecast)' : ''}'),
        trailing: Wrap(spacing: 0, children: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _editTxnDialog(p, index),
          ),
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => setState(() => p.txns.removeAt(index)),
          ),
        ]),
      ),
    );
  }

  void _addProjectDialog({String? preset, ProjectCategory? category}) {
    _showProjectForm(preset: preset, category: category);
  }

  void _editProjectDialog(_Project p) {
    _showProjectForm(existing: p);
  }

  void _showProjectForm({String? preset, ProjectCategory? category, _Project? existing}) {
    final nameCtrl = TextEditingController(text: existing?.name ?? preset ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final budgetCtrl = TextEditingController(text: existing?.budget.toString() ?? '');
    ProjectCategory cat = existing?.category ?? category ?? ProjectCategory.custom;
    DateTime start = existing?.startDate ?? DateTime.now();
    DateTime end = existing?.endDate ?? DateTime.now().add(const Duration(days: 120));

    showDialog(
      context: context,
      builder: (c) => StatefulBuilder(builder: (c, setLocal) {
        return AlertDialog(
          title: Text(existing == null ? 'New project' : 'Edit project'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<ProjectCategory>(
                  value: cat,
                  items: ProjectCategory.values
                      .map((e) => DropdownMenuItem(value: e, child: Text(e.label)))
                      .toList(),
                  onChanged: (v) => setLocal(() => cat = v ?? cat),
                  decoration: const InputDecoration(labelText: 'Category'),
                ),
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
                TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Description')),
                TextField(controller: budgetCtrl, decoration: const InputDecoration(labelText: 'Budget (ZMW)'), keyboardType: TextInputType.number),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(context: context, initialDate: start, firstDate: DateTime(2000), lastDate: DateTime(2100));
                        if (picked != null) setLocal(() => start = picked);
                      },
                      icon: const Icon(Icons.today),
                      label: Text('Start ${_fmt(start)}'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(context: context, initialDate: end, firstDate: DateTime(2000), lastDate: DateTime(2100));
                        if (picked != null) setLocal(() => end = picked);
                      },
                      icon: const Icon(Icons.event),
                      label: Text('End ${_fmt(end)}'),
                    ),
                  ),
                ])
              ],
            ),
          ),
          actions: [
            if (existing != null)
              TextButton(
                onPressed: () {
                  setState(() => _projects.remove(existing));
                  Navigator.pop(c);
                },
                child: const Text('Delete'),
              ),
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                final proj = _Project(
                  name: nameCtrl.text.trim(),
                  description: descCtrl.text.trim(),
                  category: cat,
                  startDate: start,
                  endDate: end,
                  budget: num.tryParse(budgetCtrl.text) ?? 0,
                );
                setState(() {
                  if (existing == null) {
                    _projects.add(proj);
                  } else {
                    final i = _projects.indexOf(existing);
                    proj.milestones = existing.milestones;
                    proj.txns = existing.txns;
                    _projects[i] = proj;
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

  void _addMilestoneDialog(_Project p) {
    final titleCtrl = TextEditingController();
    DateTime due = DateTime.now().add(const Duration(days: 30));
    showDialog(
      context: context,
      builder: (c) => StatefulBuilder(builder: (c, setLocal) {
        return AlertDialog(
          title: const Text('Add milestone'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(context: context, initialDate: due, firstDate: DateTime(2000), lastDate: DateTime(2100));
                  if (picked != null) setLocal(() => due = picked);
                },
                icon: const Icon(Icons.event),
                label: Text('Due ${_fmt(due)}'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                setState(() => p.milestones.add(_Milestone(title: titleCtrl.text.trim(), due: due)));
                Navigator.pop(c);
              },
              child: const Text('Add'),
            )
          ],
        );
      }),
    );
  }

  void _editMilestoneDialog(_Project p, int index) {
    final m = p.milestones[index];
    final titleCtrl = TextEditingController(text: m.title);
    DateTime due = m.due;
    bool done = m.done;
    showDialog(
      context: context,
      builder: (c) => StatefulBuilder(builder: (c, setLocal) {
        return AlertDialog(
          title: const Text('Edit milestone'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
              CheckboxListTile(
                value: done,
                onChanged: (v) => setLocal(() => done = v ?? false),
                title: const Text('Completed'),
                controlAffinity: ListTileControlAffinity.leading,
              ),
              OutlinedButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(context: context, initialDate: due, firstDate: DateTime(2000), lastDate: DateTime(2100));
                  if (picked != null) setLocal(() => due = picked);
                },
                icon: const Icon(Icons.event),
                label: Text('Due ${_fmt(due)}'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                setState(() => p.milestones.removeAt(index));
                Navigator.pop(c);
              },
              child: const Text('Delete'),
            ),
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                setState(() {
                  m.title = titleCtrl.text.trim();
                  m.due = due;
                  m.done = done;
                });
                Navigator.pop(c);
              },
              child: const Text('Save'),
            )
          ],
        );
      }),
    );
  }

  void _addTxnDialog(_Project p, {required bool income}) {
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    DateTime date = DateTime.now();
    bool forecast = false;
    showDialog(
      context: context,
      builder: (c) => StatefulBuilder(builder: (c, setLocal) {
        return AlertDialog(
          title: Text(income ? 'Add income' : 'Add expense'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: amountCtrl, decoration: const InputDecoration(labelText: 'Amount (ZMW)'), keyboardType: TextInputType.number),
                TextField(controller: noteCtrl, decoration: const InputDecoration(labelText: 'Note')),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(context: context, initialDate: date, firstDate: DateTime(2000), lastDate: DateTime(2100));
                        if (picked != null) setLocal(() => date = picked);
                      },
                      icon: const Icon(Icons.today),
                      label: Text(_fmt(date)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: CheckboxListTile(
                      value: forecast,
                      onChanged: (v) => setLocal(() => forecast = v ?? false),
                      title: const Text('Forecast'),
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                  ),
                ])
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                final amt = num.tryParse(amountCtrl.text) ?? 0;
                if (amt == 0) return;
                setState(() => p.txns.add(_Txn(
                      date: date,
                      amount: income ? amt : -amt,
                      note: noteCtrl.text.trim(),
                      forecast: forecast,
                    )));
                Navigator.pop(c);
              },
              child: const Text('Save'),
            )
          ],
        );
      }),
    );
  }

  void _editTxnDialog(_Project p, int index) {
    final t = p.txns[index];
    final amountCtrl = TextEditingController(text: t.amount.abs().toString());
    final noteCtrl = TextEditingController(text: t.note);
    DateTime date = t.date;
    bool forecast = t.forecast;
    bool isIncome = t.amount >= 0;
    showDialog(
      context: context,
      builder: (c) => StatefulBuilder(builder: (c, setLocal) {
        return AlertDialog(
          title: const Text('Edit transaction'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: amountCtrl, decoration: const InputDecoration(labelText: 'Amount (ZMW)'), keyboardType: TextInputType.number),
                TextField(controller: noteCtrl, decoration: const InputDecoration(labelText: 'Note')),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(context: context, initialDate: date, firstDate: DateTime(2000), lastDate: DateTime(2100));
                        if (picked != null) setLocal(() => date = picked);
                      },
                      icon: const Icon(Icons.today),
                      label: Text(_fmt(date)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButton<bool>(
                      value: isIncome,
                      items: const [
                        DropdownMenuItem(value: true, child: Text('Income')),
                        DropdownMenuItem(value: false, child: Text('Expense')),
                      ],
                      onChanged: (v) => setLocal(() => isIncome = v ?? true),
                    ),
                  ),
                ]),
                CheckboxListTile(
                  value: forecast,
                  onChanged: (v) => setLocal(() => forecast = v ?? false),
                  title: const Text('Forecast'),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                setState(() => p.txns.removeAt(index));
                Navigator.pop(c);
              },
              child: const Text('Delete'),
            ),
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                final amt = num.tryParse(amountCtrl.text) ?? 0;
                if (amt == 0) return;
                setState(() {
                  t.amount = isIncome ? amt : -amt;
                  t.note = noteCtrl.text.trim();
                  t.date = date;
                  t.forecast = forecast;
                });
                Navigator.pop(c);
              },
              child: const Text('Save'),
            )
          ],
        );
      }),
    );
  }

  void _addForecastDialog(_Project p) {
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController(text: 'Forecast');
    DateTime date = DateTime.now().add(const Duration(days: 30));
    bool income = true;
    showDialog(
      context: context,
      builder: (c) => StatefulBuilder(builder: (c, setLocal) {
        return AlertDialog(
          title: const Text('Add forecast'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: amountCtrl, decoration: const InputDecoration(labelText: 'Amount (ZMW)'), keyboardType: TextInputType.number),
              TextField(controller: noteCtrl, decoration: const InputDecoration(labelText: 'Note')),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(context: context, initialDate: date, firstDate: DateTime(2000), lastDate: DateTime(2100));
                      if (picked != null) setLocal(() => date = picked);
                    },
                    icon: const Icon(Icons.event),
                    label: Text('Date ${_fmt(date)}'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButton<bool>(
                    value: income,
                    items: const [
                      DropdownMenuItem(value: true, child: Text('Income')),
                      DropdownMenuItem(value: false, child: Text('Expense')),
                    ],
                    onChanged: (v) => setLocal(() => income = v ?? true),
                  ),
                ),
              ])
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                final amt = num.tryParse(amountCtrl.text) ?? 0;
                if (amt == 0) return;
                setState(() => p.txns.add(_Txn(
                      date: date,
                      amount: income ? amt : -amt,
                      note: noteCtrl.text.trim(),
                      forecast: true,
                    )));
                Navigator.pop(c);
              },
              child: const Text('Save'),
            )
          ],
        );
      }),
    );
  }

  Widget _kvRow(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [Expanded(child: Text(k)), Text(v)]),
      );

  String _fmt(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

// Models
enum ProjectCategory { construction, agri, retail, services, custom }
extension on ProjectCategory {
  String get label => switch (this) {
        ProjectCategory.construction => 'Construction',
        ProjectCategory.agri => 'Agriculture',
        ProjectCategory.retail => 'Retail',
        ProjectCategory.services => 'Services',
        ProjectCategory.custom => 'Custom',
      };
}

class _Milestone {
  _Milestone({required this.title, required this.due, this.done = false});
  String title;
  DateTime due;
  bool done;
}

class _Txn {
  _Txn({required this.date, required this.amount, required this.note, this.forecast = false});
  DateTime date;
  num amount; // positive = income, negative = expense
  String note;
  bool forecast;
}

class _Project {
  _Project({
    required this.name,
    required this.description,
    required this.category,
    required this.startDate,
    required this.endDate,
    required this.budget,
  });
  String name;
  String description;
  ProjectCategory category;
  DateTime startDate;
  DateTime endDate;
  num budget;
  List<_Milestone> milestones = [];
  List<_Txn> txns = [];

  num spent() => txns.where((t) => t.amount < 0).fold<num>(0, (a, t) => a + t.amount);
  num revenue() => txns.where((t) => t.amount >= 0).fold<num>(0, (a, t) => a + t.amount);
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) {
    final Color color = label == 'Completed' ? Colors.green : Colors.orange;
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
