import 'package:flutter/material.dart';
import '../../app/app.dart';

class ImportsExportsScreen extends StatelessWidget {
  const ImportsExportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Imports & Exports',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Expanded(child: Text('Import CSV transactions')),
                  OutlinedButton(onPressed: () {}, child: const Text('Import CSV')),
                ],
              ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Expanded(child: Text('Export CSV / PDF statement')),
                  OutlinedButton(onPressed: () {}, child: const Text('Export CSV')),
                  const SizedBox(width: 8),
                  FilledButton(onPressed: () {}, child: const Text('Export PDF')),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
