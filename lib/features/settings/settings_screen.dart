import 'package:flutter/material.dart';
import '../../app/app.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Security
  bool _biometrics = false;
  bool _pinEnabled = false;
  String? _pin; // in-memory only

  // Preferences
  ThemeMode _themeMode = ThemeMode.system;
  String _locale = 'English (Zambia)';
  String _currency = 'ZMW';

  // Notifications
  bool _notifBudget = true;
  bool _notifBills = true;
  bool _notifTips = false;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Settings',
      body: ListView(
        padding: const EdgeInsets.all(8),
        children: [
          Card(
            child: Column(children: [
              const ListTile(leading: Icon(Icons.lock), title: Text('Security')),
              SwitchListTile(
                value: _pinEnabled,
                onChanged: (v) {
                  if (v) {
                    _setPinDialog();
                  } else {
                    setState(() {
                      _pinEnabled = false;
                      _pin = null;
                    });
                    _snack('PIN disabled');
                  }
                },
                title: const Text('Enable PIN'),
                subtitle: Text(_pinEnabled ? 'PIN set (${_mask(_pin?.length ?? 0)})' : 'No PIN'),
              ),
              SwitchListTile(
                value: _biometrics,
                onChanged: (v) => setState(() => _biometrics = v),
                title: const Text('Enable biometrics'),
                subtitle: const Text('Use device biometrics to unlock'),
              ),
            ]),
          ),

          Card(
            child: Column(children: [
              const ListTile(leading: Icon(Icons.language), title: Text('Locale & Currency')),
              ListTile(
                title: const Text('Language & Region'),
                subtitle: Text(_locale),
                trailing: const Icon(Icons.chevron_right),
                onTap: _pickLocale,
              ),
              ListTile(
                title: const Text('Currency'),
                subtitle: Text(_currency),
                trailing: const Icon(Icons.chevron_right),
                onTap: _pickCurrency,
              ),
            ]),
          ),

          Card(
            child: Column(children: [
              const ListTile(leading: Icon(Icons.color_lens), title: Text('Appearance')),
              RadioListTile<ThemeMode>(
                value: ThemeMode.system,
                groupValue: _themeMode,
                onChanged: (v) => setState(() => _themeMode = v ?? _themeMode),
                title: const Text('Follow system'),
              ),
              RadioListTile<ThemeMode>(
                value: ThemeMode.light,
                groupValue: _themeMode,
                onChanged: (v) => setState(() => _themeMode = v ?? _themeMode),
                title: const Text('Light'),
              ),
              RadioListTile<ThemeMode>(
                value: ThemeMode.dark,
                groupValue: _themeMode,
                onChanged: (v) => setState(() => _themeMode = v ?? _themeMode),
                title: const Text('Dark'),
              ),
            ]),
          ),

          Card(
            child: Column(children: [
              const ListTile(leading: Icon(Icons.notifications), title: Text('Notifications')),
              SwitchListTile(
                value: _notifBudget,
                onChanged: (v) => setState(() => _notifBudget = v),
                title: const Text('Budget alerts'),
                subtitle: const Text('Notify when close to budget limits'),
              ),
              SwitchListTile(
                value: _notifBills,
                onChanged: (v) => setState(() => _notifBills = v),
                title: const Text('Bills & reminders'),
                subtitle: const Text('Due dates and payment reminders'),
              ),
              SwitchListTile(
                value: _notifTips,
                onChanged: (v) => setState(() => _notifTips = v),
                title: const Text('Education tips'),
                subtitle: const Text('Periodic savings and budgeting tips'),
              ),
            ]),
          ),

          Card(
            child: Column(children: [
              const ListTile(leading: Icon(Icons.storage), title: Text('Data management')),
              ListTile(
                leading: const Icon(Icons.table_view),
                title: const Text('Export CSV'),
                onTap: () => _mockExport('CSV'),
              ),
              ListTile(
                leading: const Icon(Icons.backup),
                title: const Text('Backup (mock)'),
                subtitle: const Text('Save in-memory data snapshot'),
                onTap: () => _snack('Backup created (mock).'),
              ),
              ListTile(
                leading: const Icon(Icons.restore),
                title: const Text('Reset app data (mock)'),
                subtitle: const Text('Clears in-memory data'),
                onTap: _confirmReset,
              ),
            ]),
          ),

          Card(
            child: Column(children: const [
              ListTile(leading: Icon(Icons.info_outline), title: Text('About')), 
              ListTile(title: Text('myFinancEr'), subtitle: Text('v0.1 • In-memory demo build')),
              ListTile(title: Text('Made by the Windsurf team'), subtitle: Text('For demo and educational use')),
            ]),
          ),
        ],
      ),
    );
  }

  // Security
  void _setPinDialog() {
    final pin1 = TextEditingController();
    final pin2 = TextEditingController();
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Set PIN'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: pin1, obscureText: true, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'PIN')),
            TextField(controller: pin2, obscureText: true, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Confirm PIN')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (pin1.text.length < 4 || pin1.text != pin2.text) {
                _snack('PINs do not match or too short');
                return;
              }
              setState(() {
                _pinEnabled = true;
                _pin = pin1.text;
              });
              Navigator.pop(c);
              _snack('PIN set');
            },
            child: const Text('Save'),
          )
        ],
      ),
    );
  }

  // Pickers
  void _pickLocale() {
    const locales = ['English (Zambia)', 'English (US)', 'English (UK)'];
    showModalBottomSheet(
      context: context,
      builder: (c) => ListView(
        children: [
          const ListTile(title: Text('Select language & region')),
          for (final l in locales)
            RadioListTile<String>(
              value: l,
              groupValue: _locale,
              onChanged: (v) {
                if (v == null) return;
                setState(() => _locale = v);
                Navigator.pop(c);
              },
              title: Text(l),
            )
        ],
      ),
    );
  }

  void _pickCurrency() {
    const currencies = ['ZMW', 'USD', 'ZAR'];
    showModalBottomSheet(
      context: context,
      builder: (c) => ListView(
        children: [
          const ListTile(title: Text('Select currency')),
          for (final cur in currencies)
            RadioListTile<String>(
              value: cur,
              groupValue: _currency,
              onChanged: (v) {
                if (v == null) return;
                setState(() => _currency = v);
                Navigator.pop(c);
              },
              title: Text(cur),
            )
        ],
      ),
    );
  }

  void _confirmReset() {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Reset data?'),
        content: const Text('This will clear in-memory app data (mock).'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              // mock: just reset toggles
              setState(() {
                _biometrics = false;
                _pinEnabled = false;
                _pin = null;
                _themeMode = ThemeMode.system;
                _locale = 'English (Zambia)';
                _currency = 'ZMW';
                _notifBudget = true;
                _notifBills = true;
                _notifTips = false;
              });
              Navigator.pop(c);
              _snack('Data reset (mock)');
            },
            child: const Text('Reset'),
          )
        ],
      ),
    );
  }

  String _mask(int n) => List.filled(n, '•').join();

  void _mockExport(String type) => _snack('Exported settings to $type (mock)');
  void _snack(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
}
