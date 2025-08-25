import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app/app.dart';
import 'create_coalition_screen.dart';

class CoalitionDetailScreen extends StatefulWidget {
  const CoalitionDetailScreen({super.key});

  @override
  State<CoalitionDetailScreen> createState() => _CoalitionDetailScreenState();
}

class _CoalitionDetailScreenState extends State<CoalitionDetailScreen>
    with SingleTickerProviderStateMixin {
  late Coalition coalition;
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 7, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final extra = GoRouterState.of(context).extra;
    coalition = (extra is Coalition)
        ? extra
        : Coalition(
            id: 'demo',
            name: 'Demo Coalition',
            type: CoalitionType.group,
            currency: 'ZMW',
            members: [
              CoalitionMember(userName: 'You', role: 'Leader'),
              CoalitionMember(userName: 'Jane', role: 'Treasurer'),
              CoalitionMember(userName: 'John', role: 'Member'),
            ],
          );

    return AppScaffold(
      title: coalition.name,
      body: Column(
        children: [
          _header(context),
          TabBar(
            controller: _tab,
            isScrollable: true,
            tabs: const [
              Tab(text: 'Overview'),
              Tab(text: 'Members & Roles'),
              Tab(text: 'Requests'),
              Tab(text: 'Budgets'),
              Tab(text: 'Goals'),
              Tab(text: 'Settings'),
              Tab(text: 'Activity'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tab,
              children: [
                _tabOverview(),
                _tabMembers(),
                _tabRequests(),
                _tabBudgets(),
                _tabGoals(),
                _tabSettings(),
                _tabActivity(),
              ],
            ),
          ),
        ],
      ),
      fab: FloatingActionButton.extended(
        onPressed: () => _showQuickActions(context),
        icon: const Icon(Icons.add_task),
        label: const Text('Quick actions'),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final icon = switch (coalition.type) {
      CoalitionType.family => Icons.family_restroom,
      CoalitionType.roommates => Icons.home_outlined,
      CoalitionType.group => Icons.groups,
      CoalitionType.event => Icons.event,
      CoalitionType.savingsCircle => Icons.savings_outlined,
    };
    return Card(
      margin: const EdgeInsets.all(16),
      child: ListTile(
        leading: Icon(icon),
        title: Text('${coalition.name} • ${coalition.currency}'),
        subtitle: Text('${coalition.members.length} members • ${coalition.type.label}'),
      ),
    );
  }

  // Overview
  Widget _tabOverview() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        ListTile(
          leading: Icon(Icons.account_balance_wallet_outlined),
          title: Text('Shared balance'),
          subtitle: Text('ZMW 0 (mock)'),
        ),
        ListTile(
          leading: Icon(Icons.task_alt),
          title: Text('Pending approvals'),
          subtitle: Text('2 requests (mock)'),
        ),
      ],
    );
  }

  // Members & Roles
  Widget _tabMembers() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ...coalition.members.map((m) => Card(
              child: ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(m.userName),
                subtitle: Text(m.role),
                trailing: PopupMenuButton<String>(
                  onSelected: (v) {
                    if (v == 'role') _changeRole(m);
                    if (v == 'remove') _removeMember(m);
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'role', child: Text('Change role')),
                    PopupMenuItem(value: 'remove', child: Text('Remove')),
                  ],
                ),
              ),
            )),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: _inviteMember,
          icon: const Icon(Icons.person_add_alt),
          label: const Text('Invite member'),
        ),
        const SizedBox(height: 16),
        _permissionsMatrix(),
      ],
    );
  }

  Widget _permissionsMatrix() {
    // Simple visualization of permissions by role for scaffolding
    final roles = _rolesForType(coalition.type);
    final perms = ['View', 'Add', 'Request', 'Approve', 'Manage'];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Permissions (scaffold)', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: [
                  const DataColumn(label: Text('Role')),
                  ...perms.map((p) => DataColumn(label: Text(p))),
                ],
                rows: roles
                    .map(
                      (r) => DataRow(cells: [
                        DataCell(Text(r)),
                        ...perms.map((_) => const DataCell(Icon(Icons.check, size: 16))).toList(),
                      ]),
                    )
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<String> _rolesForType(CoalitionType t) => switch (t) {
        CoalitionType.family => ['Parent', 'Child'],
        CoalitionType.roommates => ['Lead', 'Member'],
        CoalitionType.group => ['Leader', 'Treasurer', 'Member'],
        CoalitionType.event => ['Organizer', 'Vendor', 'Attendee'],
        CoalitionType.savingsCircle => ['Chair', 'Secretary', 'Member'],
      };

  // Requests (approvals)
  Widget _tabRequests() {
    final requests = const [
      ('John', 'Reimbursement for groceries', 240),
      ('Jane', 'Advance for venue deposit', 1500),
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ...requests.map((r) => Card(
              child: ListTile(
                leading: const Icon(Icons.receipt_long),
                title: Text(r.$2),
                subtitle: Text('${r.$1} • ZMW ${r.$3}'),
                trailing: Wrap(
                  spacing: 8,
                  children: [
                    IconButton(onPressed: () {}, icon: const Icon(Icons.close), tooltip: 'Reject'),
                    IconButton(onPressed: () {}, icon: const Icon(Icons.check), tooltip: 'Approve'),
                  ],
                ),
              ),
            )),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.add_circle_outline),
          label: const Text('New request'),
        ),
      ],
    );
  }

  // Shared budgets (light scaffold)
  Widget _tabBudgets() {
    final items = const [
      ('Food', 1200, 2000),
      ('Venue', 5000, 6000),
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ...items.map((i) => ListTile(
              leading: const Icon(Icons.pie_chart_outline),
              title: Text(i.$1),
              subtitle: Text('ZMW ${i.$2} / ${i.$3}'),
            )),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.add_chart),
          label: const Text('Add shared budget'),
        ),
      ],
    );
  }

  // Shared goals
  Widget _tabGoals() {
    final items = const [
      ('Emergency fund', 2000, 10000),
      ('Trip', 1500, 8000),
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ...items.map((i) => ListTile(
              leading: const Icon(Icons.flag_outlined),
              title: Text(i.$1),
              subtitle: Text('ZMW ${i.$2} / ${i.$3}'),
            )),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.add),
          label: const Text('Add goal'),
        ),
      ],
    );
  }

  // Settings
  Widget _tabSettings() {
    final thresholdCtrl = TextEditingController(text: '2');
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Rules', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                TextField(
                  controller: thresholdCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Approval threshold (number of approvers)',
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: coalition.currency,
                        decoration: const InputDecoration(labelText: 'Currency'),
                        items: const [
                          DropdownMenuItem(value: 'ZMW', child: Text('ZMW - Zambian Kwacha')),
                          DropdownMenuItem(value: 'USD', child: Text('USD - US Dollar')),
                        ],
                        onChanged: (v) => setState(() => coalition.currency = v ?? coalition.currency),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.share),
                        label: const Text('Copy invite link'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // Activity (mock)
  Widget _tabActivity() {
    final items = const [
      ('You', 'Created coalition'),
      ('Jane', 'Requested reimbursement (ZMW 240)'),
      ('You', 'Approved request'),
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ...items.map((i) => ListTile(
              leading: const Icon(Icons.timeline),
              title: Text(i.$2),
              subtitle: Text(i.$1),
            )),
      ],
    );
  }

  // Quick actions
  void _showQuickActions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.person_add_alt),
              title: const Text('Invite member'),
              onTap: () {
                Navigator.pop(c);
                _inviteMember();
              },
            ),
            ListTile(
              leading: const Icon(Icons.request_quote_outlined),
              title: const Text('New request'),
              onTap: () => Navigator.pop(c),
            ),
            ListTile(
              leading: const Icon(Icons.add_chart),
              title: const Text('Add shared budget'),
              onTap: () => Navigator.pop(c),
            ),
          ],
        ),
      ),
    );
  }

  void _inviteMember() {
    final nameCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Invite member'),
        content: TextField(
          controller: nameCtrl,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final name = nameCtrl.text.trim();
              if (name.isNotEmpty) {
                setState(() => coalition.members.add(CoalitionMember(userName: name, role: 'Member')));
              }
              Navigator.pop(c);
            },
            child: const Text('Invite'),
          ),
        ],
      ),
    );
  }

  void _changeRole(CoalitionMember m) {
    final roles = _rolesForType(coalition.type);
    String role = m.role;
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Change role for ${m.userName}')
            ,
        content: DropdownButtonFormField<String>(
          value: role,
          items: roles.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
          onChanged: (v) => role = v ?? role,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              setState(() => m.role = role);
              Navigator.pop(c);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _removeMember(CoalitionMember m) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Remove member?'),
        content: Text('Remove ${m.userName} from ${coalition.name}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              setState(() => coalition.members.remove(m));
              Navigator.pop(c);
            },
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }
}
