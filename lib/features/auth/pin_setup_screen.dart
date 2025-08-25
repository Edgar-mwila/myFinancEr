import 'package:flutter/material.dart';
import '../../app/app.dart';

class PinSetupScreen extends StatefulWidget {
  const PinSetupScreen({super.key});

  @override
  State<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends State<PinSetupScreen> {
  final _pin1 = TextEditingController();
  final _pin2 = TextEditingController();

  @override
  void dispose() { _pin1.dispose(); _pin2.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Set PIN',
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _pin1,
              keyboardType: TextInputType.number,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Enter PIN'),
              maxLength: 6,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _pin2,
              keyboardType: TextInputType.number,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Confirm PIN'),
              maxLength: 6,
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: () {}, child: const Text('Save PIN')),
          ],
        ),
      ),
    );
  }
}
