import 'package:flutter/material.dart';
import '../../app/app.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Basic profile
  String name = 'Eunice';
  String phone = '+260 7x xxx xxxx';
  String email = 'user@example.com';
  String currency = 'ZMW';
  String locale = 'English (Zambia)';

  // Preferences
  ThemePref theme = ThemePref.system;
  bool notifTransactions = true;
  bool notifGoals = true;
  bool notifDebts = true;
  bool notifCoalitions = false;

  bool pinOnLaunch = true;
  bool biometricEnabled = false;

  // Mock summaries (in-memory placeholders)
  int goalsActive = 3;
  int goalsAchieved = 1;
  int debtsActive = 2;
  num debtsTotal = 5400;
  int coalitionsCount = 2;
  int coursesInProgress = 2;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Profile',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _header(),
          const SizedBox(height: 12),
          _personalCard(),
          const SizedBox(height: 12),
          _prefsCard(),
          const SizedBox(height: 12),
          _notificationsCard(),
          const SizedBox(height: 12),
          _securityCard(),
          const SizedBox(height: 12),
          _activitySummaryCard(),
        ],
      ),
    );
  }

  Widget _header() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              child: Text(name.isNotEmpty ? name.substring(0, 1) : '?'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(email, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 2),
                  Text(phone, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            OutlinedButton.icon(
              onPressed: _editPersonal,
              icon: const Icon(Icons.edit),
              label: const Text('Edit'),
            )
          ],
        ),
      ),
    );
  }

  Widget _personalCard() {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Name'),
            subtitle: Text(name),
            trailing: const Icon(Icons.chevron_right),
            onTap: _editPersonal,
          ),
          const Divider(height: 0),
          ListTile(
            leading: const Icon(Icons.email_outlined),
            title: const Text('Email'),
            subtitle: Text(email),
            trailing: const Icon(Icons.chevron_right),
            onTap: _editPersonal,
          ),
          const Divider(height: 0),
          ListTile(
            leading: const Icon(Icons.phone_outlined),
            title: const Text('Phone'),
            subtitle: Text(phone),
            trailing: const Icon(Icons.chevron_right),
            onTap: _editPersonal,
          ),
        ],
      ),
    );
  }

  Widget _prefsCard() {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.language),
            title: const Text('Locale'),
            subtitle: Text(locale),
            trailing: const Icon(Icons.edit),
            onTap: _pickLocale,
          ),
          const Divider(height: 0),
          ListTile(
            leading: const Icon(Icons.monetization_on_outlined),
            title: const Text('Currency'),
            subtitle: Text(currency),
            trailing: const Icon(Icons.edit),
            onTap: _pickCurrency,
          ),
          const Divider(height: 0),
          ListTile(
            leading: const Icon(Icons.brightness_6_outlined),
            title: const Text('Theme'),
            subtitle: Text(theme.label),
            trailing: const Icon(Icons.edit),
            onTap: _pickTheme,
          ),
        ],
      ),
    );
  }

  Widget _notificationsCard() {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ListTile(
            leading: Icon(Icons.notifications_active_outlined),
            title: Text('Notifications'),
            subtitle: Text('Control alerts for transactions, goals, debts, coalitions'),
          ),
          SwitchListTile(
            value: notifTransactions,
            onChanged: (v) => setState(() => notifTransactions = v),
            title: const Text('Transaction alerts'),
            secondary: const Icon(Icons.receipt_long_outlined),
          ),
          SwitchListTile(
            value: notifGoals,
            onChanged: (v) => setState(() => notifGoals = v),
            title: const Text('Goal reminders'),
            secondary: const Icon(Icons.flag_outlined),
          ),
          SwitchListTile(
            value: notifDebts,
            onChanged: (v) => setState(() => notifDebts = v),
            title: const Text('Debt due notices'),
            secondary: const Icon(Icons.account_balance_wallet_outlined),
          ),
          SwitchListTile(
            value: notifCoalitions,
            onChanged: (v) => setState(() => notifCoalitions = v),
            title: const Text('Coalition updates'),
            secondary: const Icon(Icons.groups_outlined),
          ),
        ],
      ),
    );
  }

  Widget _securityCard() {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ListTile(
            leading: Icon(Icons.lock_outline),
            title: Text('Security'),
            subtitle: Text('PIN/biometrics preferences (local only)'),
          ),
          SwitchListTile(
            value: pinOnLaunch,
            onChanged: (v) => setState(() => pinOnLaunch = v),
            title: const Text('Require PIN on launch'),
            secondary: const Icon(Icons.pin_outlined),
          ),
          SwitchListTile(
            value: biometricEnabled,
            onChanged: (v) => setState(() => biometricEnabled = v),
            title: const Text('Enable biometrics'),
            secondary: const Icon(Icons.fingerprint),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(
              children: [
                OutlinedButton.icon(
                  onPressed: _setPinDialog,
                  icon: const Icon(Icons.password_outlined),
                  label: const Text('Set/Change PIN'),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.info_outline),
                  label: const Text('Security tips'),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _activitySummaryCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Overview', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _statChip(Icons.flag_outlined, '$goalsActive Active goals'),
                _statChip(Icons.verified_outlined, '$goalsAchieved Achieved goals'),
                _statChip(Icons.account_balance_wallet_outlined, '$debtsActive Active debts'),
                _statChip(Icons.monetization_on_outlined, 'ZMW ${debtsTotal.toStringAsFixed(0)} Total debt'),
                _statChip(Icons.groups_outlined, '$coalitionsCount Coalitions'),
                _statChip(Icons.menu_book_outlined, '$coursesInProgress Courses in progress'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 6),
          Text(text),
        ],
      ),
    );
  }

  // Editors & pickers
  void _editPersonal() {
    final nameCtrl = TextEditingController(text: name);
    final phoneCtrl = TextEditingController(text: phone);
    final mailCtrl = TextEditingController(text: email);
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Edit profile'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Full name')),
              TextField(controller: mailCtrl, decoration: const InputDecoration(labelText: 'Email')),
              TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Phone')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              setState(() {
                name = nameCtrl.text.trim();
                phone = phoneCtrl.text.trim();
                email = mailCtrl.text.trim();
              });
              Navigator.pop(c);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _pickCurrency() {
    final options = ['ZMW', 'USD', 'ZAR', 'KES', 'NGN'];
    String cur = currency;
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Select currency'),
        content: DropdownButton<String>(
          value: cur,
          items: options.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: (v) => setState(() => cur = v ?? cur),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              setState(() => currency = cur);
              Navigator.pop(c);
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  void _pickLocale() {
    final options = ['English (Zambia)', 'English (US)', 'English (UK)'];
    String loc = locale;
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Select language/locale'),
        content: DropdownButton<String>(
          value: loc,
          items: options.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: (v) => setState(() => loc = v ?? loc),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              setState(() => locale = loc);
              Navigator.pop(c);
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  void _pickTheme() {
    ThemePref selected = theme;
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Theme preference'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<ThemePref>(
              value: ThemePref.system,
              groupValue: selected,
              onChanged: (v) => setState(() => selected = v ?? selected),
              title: const Text('System default'),
            ),
            RadioListTile<ThemePref>(
              value: ThemePref.light,
              groupValue: selected,
              onChanged: (v) => setState(() => selected = v ?? selected),
              title: const Text('Light'),
            ),
            RadioListTile<ThemePref>(
              value: ThemePref.dark,
              groupValue: selected,
              onChanged: (v) => setState(() => selected = v ?? selected),
              title: const Text('Dark'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              setState(() => theme = selected);
              Navigator.pop(c);
            },
            child: const Text('Apply'),
          )
        ],
      ),
    );
  }

  void _setPinDialog() {
    final pinCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Set/Change PIN'),
        content: TextField(
          controller: pinCtrl,
          decoration: const InputDecoration(labelText: 'New PIN'),
          obscureText: true,
          keyboardType: TextInputType.number,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(c), child: const Text('Save')),
        ],
      ),
    );
  }
}

enum ThemePref { system, light, dark }
extension on ThemePref {
  String get label => switch (this) {
        ThemePref.system => 'System default',
        ThemePref.light => 'Light',
        ThemePref.dark => 'Dark',
      };
}
