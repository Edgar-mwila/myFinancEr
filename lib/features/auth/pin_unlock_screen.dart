import 'package:flutter/material.dart';
import '../../app/app.dart';

class PinUnlockScreen extends StatefulWidget {
  const PinUnlockScreen({super.key});

  @override
  State<PinUnlockScreen> createState() => _PinUnlockScreenState();
}

class _PinUnlockScreenState extends State<PinUnlockScreen> {
  final _pin = TextEditingController();
  @override
  void dispose() { _pin.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Unlock',
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _pin,
              keyboardType: TextInputType.number,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Enter PIN'),
              maxLength: 6,
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: () {}, child: const Text('Unlock')),
          ],
        ),
      ),
    );
  }
}
