import 'package:flutter/material.dart';
import '../../app/app.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = const [
      ('Budget Overrun', 'Food exceeded by ZMW 50', Icons.warning_amber_outlined),
      ('Rent Reminder', 'Due in 3 days', Icons.event_note),
      ('Coalition', 'Groceries expense awaiting approval', Icons.how_to_vote),
    ];
    return AppScaffold(
      title: 'Notifications',
      body: ListView(
        children: [
          for (final n in items)
            ListTile(
              leading: Icon(n.$3, color: Theme.of(context).colorScheme.secondary),
              title: Text(n.$1),
              subtitle: Text(n.$2),
              trailing: const Icon(Icons.chevron_right),
            )
        ],
      ),
    );
  }
}
