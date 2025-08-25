import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app/app.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // In-memory demo metrics (would be computed from stores later)
  final _kpis = _Kpis(incomeMtd: 5200, expensesMtd: 3850, savingsEstMtd: 450);
  final List<_Activity> _recent = [
    _Activity('Taxi', -25, Icons.local_taxi, DateTime.now()),
    _Activity('Salary', 4800, Icons.attach_money, DateTime.now().subtract(const Duration(days: 1))),
    _Activity('Groceries', -180, Icons.shopping_basket, DateTime.now().subtract(const Duration(days: 1))),
  ];
  final List<_Notice> _notices = [
    _Notice('Budget alert', 'Food budget at 90%', Icons.warning_amber, '/reports'),
    _Notice('Bill due', 'Electricity due in 3 days', Icons.receipt_long, '/transactions'),
  ];

  @override
  Widget build(BuildContext context) {
    final net = _kpis.incomeMtd - _kpis.expensesMtd;
    return AppScaffold(
      title: 'Dashboard',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _welcomeCard(),
          const SizedBox(height: 12),
          _kpiRow(net),
          const SizedBox(height: 12),
          _quickActions(),
          const SizedBox(height: 12),
          _budgetsOverview(),
          const SizedBox(height: 12),
          _savingsAssetsRow(),
          const SizedBox(height: 12),
          _recentActivity(),
          const SizedBox(height: 12),
          _notificationsCard(),
        ],
      ),
      fab: FloatingActionButton.extended(
        onPressed: () => context.go('/add'),
        icon: const Icon(Icons.add),
        label: const Text('Quick Add'),
      ),
    );
  }

  // Sections
  Widget _welcomeCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Welcome back', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 4),
              Text('Here\'s a snapshot of your finances.')
            ]),
          ),
          CircleAvatar(backgroundColor: Theme.of(context).colorScheme.primaryContainer, child: const Icon(Icons.person)),
        ]),
      ),
    );
  }

  Widget _kpiRow(num net) {
    final cs = Theme.of(context).colorScheme;
    return Row(children: [
      Expanded(child: _kpiCard('Income (MTD)', 'ZMW ${_kpis.incomeMtd.toStringAsFixed(0)}', Icons.trending_up, cs.primary)),
      const SizedBox(width: 8),
      Expanded(child: _kpiCard('Expenses (MTD)', 'ZMW ${_kpis.expensesMtd.toStringAsFixed(0)}', Icons.trending_down, cs.error)),
      const SizedBox(width: 8),
      Expanded(child: _kpiCard('Net (MTD)', 'ZMW ${net.toStringAsFixed(0)}', net >= 0 ? Icons.add : Icons.remove, net >= 0 ? cs.primary : cs.error)),
      const SizedBox(width: 8),
      Expanded(child: _kpiCard('Savings est.', 'ZMW ${_kpis.savingsEstMtd.toStringAsFixed(0)}', Icons.savings, cs.secondary)),
    ]);
  }

  Widget _kpiCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(children: [
          Container(
            decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
            padding: const EdgeInsets.all(8),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title), Text(value, style: Theme.of(context).textTheme.titleMedium)])),
        ]),
      ),
    );
  }

  Widget _quickActions() {
    final items = <_QuickAction>[
      _QuickAction('Add', Icons.add, '/add'),
      _QuickAction('Transactions', Icons.swap_vert, '/transactions'),
      _QuickAction('Savings', Icons.savings, '/savings'),
      _QuickAction('Reports', Icons.insights, '/reports'),
      _QuickAction('Assets', Icons.home_work, '/assets'),
      _QuickAction('Projects', Icons.timeline, '/projects'),
      _QuickAction('Goals', Icons.flag, '/goals'),
      _QuickAction('Notifications', Icons.notifications, '/notifications'),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Quick actions', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final qa in items)
              ActionChip(
                avatar: Icon(qa.icon, size: 18),
                label: Text(qa.label),
                onPressed: () => context.go(qa.route),
              ),
          ]),
        ]),
      ),
    );
  }

  Widget _budgetsOverview() {
    // Simple preview; full details live in Budgets/Reports
    final rows = [
      ('Food', 0.9, Colors.orange),
      ('Transport', 0.5, Colors.blue),
      ('Rent', 0.7, Colors.green),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text('Budgets overview', style: Theme.of(context).textTheme.titleMedium)),
            TextButton(onPressed: () => context.go('/reports'), child: const Text('See reports')),
          ]),
          const SizedBox(height: 8),
          for (final r in rows) _budgetRow(r.$1, r.$2, r.$3),
        ]),
      ),
    );
  }

  Widget _budgetRow(String name, double progress, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        SizedBox(width: 90, child: Text(name)),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(value: progress.clamp(0, 1), minHeight: 8, color: color, backgroundColor: color.withOpacity(0.2)),
          ),
        ),
        const SizedBox(width: 8),
        Text('${(progress * 100).toStringAsFixed(0)}%'),
      ]),
    );
  }

  Widget _savingsAssetsRow() {
    return Row(children: [
      Expanded(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.savings),
                const SizedBox(width: 8),
                Expanded(child: Text('Savings estimate', style: Theme.of(context).textTheme.titleMedium)),
                TextButton(onPressed: () => context.go('/savings'), child: const Text('Manage')),
              ]),
              const SizedBox(height: 8),
              Text('ZMW ${_kpis.savingsEstMtd.toStringAsFixed(0)} this month'),
              const SizedBox(height: 8),
              LinearProgressIndicator(value: (_kpis.savingsEstMtd / 1000).clamp(0, 1)),
            ]),
          ),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.home_work),
                const SizedBox(width: 8),
                Expanded(child: Text('Assets snapshot', style: Theme.of(context).textTheme.titleMedium)),
                TextButton(onPressed: () => context.go('/assets'), child: const Text('View')),
              ]),
              const SizedBox(height: 8),
              const Text('Top categories: Land, Vehicle, Investments'),
            ]),
          ),
        ),
      ),
    ]);
  }

  Widget _recentActivity() {
    return Card(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ListTile(
          title: Text('Recent activity', style: Theme.of(context).textTheme.titleMedium),
          trailing: TextButton(onPressed: () => context.go('/transactions'), child: const Text('See all')),
        ),
        for (final a in _recent)
          ListTile(
            leading: Icon(a.icon),
            title: Text(a.label),
            subtitle: Text(_fmt(a.when)),
            trailing: Text((a.amount >= 0 ? '+ ' : '- ') + 'ZMW ${a.amount.abs().toStringAsFixed(0)}'),
          ),
      ]),
    );
  }

  Widget _notificationsCard() {
    return Card(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ListTile(
          title: Text('Notifications', style: Theme.of(context).textTheme.titleMedium),
          trailing: TextButton(onPressed: () => context.go('/notifications'), child: const Text('View all')),
        ),
        for (int i = 0; i < _notices.length; i++)
          Dismissible(
            key: ValueKey(_notices[i].title + i.toString()),
            background: Container(color: Colors.green, alignment: Alignment.centerLeft, padding: const EdgeInsets.only(left: 16), child: const Icon(Icons.check, color: Colors.white)),
            secondaryBackground: Container(color: Colors.red, alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 16), child: const Icon(Icons.delete, color: Colors.white)),
            onDismissed: (_) => setState(() => _notices.removeAt(i)),
            child: ListTile(
              leading: Icon(_notices[i].icon),
              title: Text(_notices[i].title),
              subtitle: Text(_notices[i].message),
              onTap: () => context.go(_notices[i].route),
            ),
          ),
      ]),
    );
  }

  static String _fmt(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

// Models
class _Kpis {
  _Kpis({required this.incomeMtd, required this.expensesMtd, required this.savingsEstMtd});
  final num incomeMtd;
  final num expensesMtd;
  final num savingsEstMtd;
}

class _QuickAction {
  _QuickAction(this.label, this.icon, this.route);
  final String label;
  final IconData icon;
  final String route;
}

class _Activity {
  _Activity(this.label, this.amount, this.icon, this.when);
  final String label;
  final num amount;
  final IconData icon;
  final DateTime when;
}

class _Notice {
  _Notice(this.title, this.message, this.icon, this.route);
  final String title;
  final String message;
  final IconData icon;
  final String route;
}
