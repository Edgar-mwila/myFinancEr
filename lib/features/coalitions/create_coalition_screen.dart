import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app/app.dart';

enum CoalitionType { family, roommates, group, event, savingsCircle }

extension CoalitionTypeX on CoalitionType {
  String get label => switch (this) {
        CoalitionType.family => 'Family',
        CoalitionType.roommates => 'Roommates',
        CoalitionType.group => 'Group / Committee',
        CoalitionType.event => 'Event',
        CoalitionType.savingsCircle => 'Savings Circle (Chilimba)'
      };
}

class CreateCoalitionScreen extends StatefulWidget {
  const CreateCoalitionScreen({super.key});

  @override
  State<CreateCoalitionScreen> createState() => _CreateCoalitionScreenState();
}

class _CreateCoalitionScreenState extends State<CreateCoalitionScreen> {
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  CoalitionType _type = CoalitionType.family;
  String _currency = 'ZMW';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Create coalition',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Type', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: CoalitionType.values
                        .map((t) => ChoiceChip(
                              label: Text(t.label),
                              selected: _type == t,
                              onSelected: (_) => setState(() => _type = t),
                            ))
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(labelText: 'Coalition name'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _currency,
                    decoration: const InputDecoration(labelText: 'Currency'),
                    items: const [
                      DropdownMenuItem(value: 'ZMW', child: Text('ZMW - Zambian Kwacha')),
                      DropdownMenuItem(value: 'USD', child: Text('USD - US Dollar')),
                    ],
                    onChanged: (v) => setState(() => _currency = v ?? _currency),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _descCtrl,
                    decoration: const InputDecoration(labelText: 'Description (optional)'),
                    maxLines: 2,
                  ),
                ],
              ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Default roles & permissions (preview)', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  ..._roleRowsForType(_type),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: _create,
            icon: const Icon(Icons.check),
            label: const Text('Create'),
          ),
        ],
      ),
    );
  }

  List<Widget> _roleRowsForType(CoalitionType type) {
    final data = switch (type) {
      CoalitionType.family => [
          ('Parent', 'approve, edit rules, manage members'),
          ('Child', 'view, submit requests')
        ],
      CoalitionType.roommates => [
          ('Lead', 'approve expenses, settle balances'),
          ('Member', 'log expenses, view')
        ],
      CoalitionType.group => [
          ('Leader', 'approve, manage roles, broadcast'),
          ('Treasurer', 'approve payouts, reconcile'),
          ('Member', 'contribute, view')
        ],
      CoalitionType.event => [
          ('Organizer', 'approve, assign budgets'),
          ('Vendor', 'submit claims'),
          ('Attendee', 'view schedule/dues')
        ],
      CoalitionType.savingsCircle => [
          ('Chair', 'approve, rotate schedule'),
          ('Secretary', 'record contributions'),
          ('Member', 'contribute, view')
        ],
    };

    return data
        .map((e) => ListTile(
              leading: const Icon(Icons.badge_outlined),
              title: Text(e.$1),
              subtitle: Text(e.$2),
            ))
        .toList();
  }

  void _create() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter a name')));
      return;
    }
    final coalition = Coalition(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      type: _type,
      currency: _currency,
      members: [
        CoalitionMember(userName: 'You', role: _defaultAdminRole(_type)),
      ],
    );
    context.go('/coalitions/detail', extra: coalition);
  }

  String _defaultAdminRole(CoalitionType t) => switch (t) {
        CoalitionType.family => 'Parent',
        CoalitionType.roommates => 'Lead',
        CoalitionType.group => 'Leader',
        CoalitionType.event => 'Organizer',
        CoalitionType.savingsCircle => 'Chair'
      };
}

// Minimal coalition model for scaffolding (in-memory)
class Coalition {
  Coalition({
    required this.id,
    required this.name,
    required this.type,
    required this.currency,
    required this.members,
  });
  final String id;
  String name;
  CoalitionType type;
  String currency;
  List<CoalitionMember> members;
}

class CoalitionMember {
  CoalitionMember({required this.userName, required this.role});
  String userName;
  String role;
}
