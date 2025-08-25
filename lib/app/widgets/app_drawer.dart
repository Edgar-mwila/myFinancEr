import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final items = <_Item>[
      _Item('Dashboard', Icons.home, '/dashboard'),
      _Item('Transactions', Icons.list_alt, '/transactions'),
      _Item('Budgets', Icons.pie_chart, '/budgets'),
      _Item('Coalitions', Icons.groups, '/coalitions'),
      _Item('Goals', Icons.flag, '/goals'),
      _Item('Savings & Growth', Icons.trending_up, '/savings'),
      _Item('Reports', Icons.insert_chart_outlined, '/reports'),
      _Item('Education', Icons.school, '/education'),
      _Item('Notifications', Icons.notifications, '/notifications'),
      _Item('Settings', Icons.settings, '/settings'),
      _Item('Debts & Credit', Icons.account_balance, '/debts'),
      _Item('Projects', Icons.addchart, '/projects'),
      _Item('Assets', Icons.business_center, '/assets'),
      _Item('Imports & Exports', Icons.import_export, '/imports'),
      _Item('Profile', Icons.person, '/profile'),
      _Item('AI Assistant', Icons.chat, '/assistant'),
    ];

    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            const ListTile(
              title: Text('MyFinancer', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
              subtitle: Text('Personal & Coalition Finance'),
            ),
            const Divider(),
            ...items.map((e) => ListTile(
                  leading: Icon(e.icon),
                  title: Text(e.label),
                  onTap: () {
                    context.go(e.route);
                  },
                )),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.add_circle_outline),
              title: const Text('Quick Add Transaction'),
              onTap: () => context.go('/add'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Item {
  final String label;
  final IconData icon;
  final String route;
  _Item(this.label, this.icon, this.route);
}
