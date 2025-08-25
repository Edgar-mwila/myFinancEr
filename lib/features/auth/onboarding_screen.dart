import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app/app.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  String _currency = 'ZMW';
  String _locale = 'English (Zambia)';
  bool _notifications = true;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Welcome',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Let's manage your finances", style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  const Text('Track expenses, budgets, goals, and collaborate with coalitions.'),
                ],
              ),
            ),
          ),

          // Preferences
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Preferences', style: Theme.of(context).textTheme.titleMedium),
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
                  DropdownButtonFormField<String>(
                    value: _locale,
                    decoration: const InputDecoration(labelText: 'Language'),
                    items: const [
                      DropdownMenuItem(value: 'English (Zambia)', child: Text('English (Zambia)')),
                      DropdownMenuItem(value: 'English', child: Text('English')),
                    ],
                    onChanged: (v) => setState(() => _locale = v ?? _locale),
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _notifications,
                    onChanged: (v) => setState(() => _notifications = v),
                    title: const Text('Enable notifications'),
                    subtitle: const Text('Reminders for bills, budgets, and goals'),
                  ),
                ],
              ),
            ),
          ),

          // Account & Security
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Account & Security', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => context.go('/auth/otp/request'),
                          icon: const Icon(Icons.sms),
                          label: const Text('Request OTP'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => context.go('/auth/otp/verify'),
                          icon: const Icon(Icons.verified),
                          label: const Text('Verify OTP'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => context.go('/auth/pin/setup'),
                          icon: const Icon(Icons.lock),
                          label: const Text('Set PIN'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => context.go('/auth/pin/unlock'),
                          icon: const Icon(Icons.lock_open),
                          label: const Text('Unlock'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Finish
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: FilledButton(
              onPressed: () => context.go('/dashboard'),
              child: const Text('Finish and go to Dashboard'),
            ),
          ),
        ],
      ),
    );
  }
}
