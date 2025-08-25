import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app/app.dart';
import '../../app/widgets/education_card.dart';
import 'create_coalition_screen.dart';

class CoalitionsScreen extends StatefulWidget {
  const CoalitionsScreen({super.key});

  @override
  State<CoalitionsScreen> createState() => _CoalitionsScreenState();
}

class _CoalitionsScreenState extends State<CoalitionsScreen> {
  CoalitionType? _filter; // null = all

  final List<Coalition> _items = [
    Coalition(
      id: '1',
      name: 'Ncube Household',
      type: CoalitionType.family,
      currency: 'ZMW',
      members: [
        CoalitionMember(userName: 'You', role: 'Parent'),
        CoalitionMember(userName: 'Junior', role: 'Child'),
        CoalitionMember(userName: 'Aunt', role: 'Parent'),
      ],
    ),
    Coalition(
      id: '2',
      name: 'Kalingalinga Room 5',
      type: CoalitionType.roommates,
      currency: 'ZMW',
      members: [
        CoalitionMember(userName: 'You', role: 'Lead'),
        CoalitionMember(userName: 'Chipo', role: 'Member'),
      ],
    ),
    Coalition(
      id: '3',
      name: 'Wedding 18 Oct',
      type: CoalitionType.event,
      currency: 'ZMW',
      members: [
        CoalitionMember(userName: 'You', role: 'Organizer'),
        CoalitionMember(userName: 'MC', role: 'Vendor'),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = _filter == null
        ? _items
        : _items.where((e) => e.type == _filter).toList();

    return AppScaffold(
      title: 'Coalitions',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _filterChips(),
          const SizedBox(height: 8),
          ...filtered.map((c) => _coalitionTile(context, c)),
          const SizedBox(height: 8),
          const EducationCard(
            title: 'What is a Coalition?',
            body: 'A coalition is any group coordinating money (household, roommates, committee, savings circle). Learn roles & transparency tips.',
          ),
        ],
      ),
      fab: FloatingActionButton.extended(
        onPressed: () => context.go('/coalitions/create'),
        icon: const Icon(Icons.group_add),
        label: const Text('Create coalition'),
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
        for (final t in CoalitionType.values)
          ChoiceChip(
            label: Text(t.label),
            selected: _filter == t,
            onSelected: (_) => setState(() => _filter = t),
          ),
      ],
    );
  }

  Widget _coalitionTile(BuildContext context, Coalition c) {
    final icon = switch (c.type) {
      CoalitionType.family => Icons.family_restroom,
      CoalitionType.roommates => Icons.home_outlined,
      CoalitionType.group => Icons.groups,
      CoalitionType.event => Icons.event,
      CoalitionType.savingsCircle => Icons.savings_outlined,
    };
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(c.name),
        subtitle: Text('${c.members.length} Members • ${c.currency}'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.go('/coalitions/detail', extra: c),
      ),
    );
  }
}
