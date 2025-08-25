import 'package:flutter/material.dart';
import '../../app/app.dart';

class AssetsScreen extends StatefulWidget {
  const AssetsScreen({super.key});

  @override
  State<AssetsScreen> createState() => _AssetsScreenState();
}

class _AssetsScreenState extends State<AssetsScreen> {
  final List<_Asset> _assets = [
    _Asset('Plot in Chongwe', AssetType.land, value: 45000, acquired: DateTime(2022, 6, 10)),
    _Asset('Toyota Corolla', AssetType.vehicle, value: 80000, acquired: DateTime(2021, 3, 5)),
    _Asset('Goats', AssetType.livestock, quantity: 12, value: 12000, acquired: DateTime(2023, 1, 15)),
    _Asset('TFSA Index Fund', AssetType.investment, value: 15000, acquired: DateTime(2024, 2, 1)),
  ];

  // Controls
  AssetTypeFilter _typeFilter = AssetTypeFilter.all;
  String _search = '';
  bool _sortByValueDesc = true;

  @override
  Widget build(BuildContext context) {
    final list = _filtered();
    final sum = _summary(list);
    return AppScaffold(
      title: 'Assets & Portfolio',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _summaryCard(sum),
          const SizedBox(height: 12),
          _filtersBar(list.length),
          const SizedBox(height: 8),
          Card(
            child: Column(children: [
              const ListTile(title: Text('Your assets')),
              for (int i = 0; i < list.length; i++) _assetTile(list[i], i),
            ]),
          ),
        ],
      ),
      fab: FloatingActionButton.extended(
        onPressed: _addAssetDialog,
        icon: const Icon(Icons.add_business),
        label: const Text('Add asset'),
      ),
    );
  }

  Widget _summaryCard(_PortfolioSummary s) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Portfolio summary', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: _kv('Total value', 'ZMW ${s.totalValue.toStringAsFixed(0)}')),
            Expanded(child: _kv('Assets', '${s.count}')),
            Expanded(child: _kv('Avg value', 'ZMW ${s.avgValue.toStringAsFixed(0)}')),
          ]),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final e in s.breakdown.entries)
              Chip(label: Text('${e.key.label}: ZMW ${e.value.toStringAsFixed(0)}')),
          ]),
        ]),
      ),
    );
  }

  Widget _filtersBar(int count) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(children: [
          DropdownButton<AssetTypeFilter>(
            value: _typeFilter,
            onChanged: (v) => setState(() => _typeFilter = v ?? _typeFilter),
            items: AssetTypeFilter.values
                .map((e) => DropdownMenuItem(value: e, child: Text(e.label)))
                .toList(),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 240,
            child: TextField(
              decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search name or notes'),
              onChanged: (v) => setState(() => _search = v.trim()),
            ),
          ),
          const Spacer(),
          const Text('Sort by value'),
          Switch(value: _sortByValueDesc, onChanged: (v) => setState(() => _sortByValueDesc = v)),
          const SizedBox(width: 8),
          OutlinedButton.icon(onPressed: () => _mockExport('CSV'), icon: const Icon(Icons.table_view), label: const Text('Export CSV')),
          const SizedBox(width: 8),
          OutlinedButton.icon(onPressed: () => _mockExport('PDF'), icon: const Icon(Icons.picture_as_pdf), label: const Text('Export PDF')),
          const SizedBox(width: 8),
          Text('$count items'),
        ]),
      ),
    );
  }

  Widget _assetTile(_Asset a, int index) {
    return ListTile(
      leading: Icon(_icon(a.type)),
      title: Text(a.name),
      subtitle: Text('${a.type.label} • ${_fmt(a.acquired)}${a.quantity != null ? ' • Qty ${a.quantity}' : ''}'),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        Text('ZMW ${a.value?.toStringAsFixed(0) ?? '-'}'),
        PopupMenuButton<String>(
          onSelected: (v) {
            switch (v) {
              case 'edit':
                _editAssetDialog(a);
                break;
              case 'delete':
                _confirmDelete(index);
                break;
            }
          },
          itemBuilder: (c) => const [
            PopupMenuItem(value: 'edit', child: Text('Edit')),
            PopupMenuItem(value: 'delete', child: Text('Delete')),
          ],
        )
      ]),
      onTap: () => _editAssetDialog(a),
    );
  }

  // Data ops
  List<_Asset> _filtered() {
    Iterable<_Asset> out = _assets;
    if (_typeFilter != AssetTypeFilter.all) {
      out = out.where((a) => a.type == _typeFilter.toType());
    }
    if (_search.isNotEmpty) {
      out = out.where((a) => a.name.toLowerCase().contains(_search.toLowerCase()) || (a.notes ?? '').toLowerCase().contains(_search.toLowerCase()));
    }
    final list = out.toList();
    list.sort((a, b) {
      final va = a.value ?? 0;
      final vb = b.value ?? 0;
      return _sortByValueDesc ? vb.compareTo(va) : va.compareTo(vb);
    });
    return list;
  }

  _PortfolioSummary _summary(List<_Asset> list) {
    num total = 0;
    final Map<AssetType, num> byType = {};
    for (final a in list) {
      final v = a.value ?? 0;
      total += v;
      byType[a.type] = (byType[a.type] ?? 0) + v;
    }
    return _PortfolioSummary(
      totalValue: total,
      count: list.length,
      avgValue: list.isEmpty ? 0 : total / list.length,
      breakdown: byType,
    );
  }

  void _confirmDelete(int index) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete asset?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              setState(() => _assets.removeAt(index));
              Navigator.pop(c);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Asset deleted')));
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // Dialogs
  void _addAssetDialog() => _showAssetDialog();
  void _editAssetDialog(_Asset a) => _showAssetDialog(existing: a);

  void _showAssetDialog({_Asset? existing}) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    AssetType type = existing?.type ?? AssetType.land;
    final valueCtrl = TextEditingController(text: existing?.value?.toStringAsFixed(0) ?? '');
    final qtyCtrl = TextEditingController(text: existing?.quantity?.toString() ?? '');
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');
    DateTime acquired = existing?.acquired ?? DateTime.now();

    showDialog(
      context: context,
      builder: (c) => StatefulBuilder(builder: (c, setLocal) {
        return AlertDialog(
          title: Text(existing == null ? 'Add asset' : 'Edit asset'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
                DropdownButtonFormField<AssetType>(
                  value: type,
                  items: AssetType.values.map((e) => DropdownMenuItem(value: e, child: Text(e.label))).toList(),
                  onChanged: (v) => setLocal(() => type = v ?? type),
                  decoration: const InputDecoration(labelText: 'Type'),
                ),
                TextField(controller: valueCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Estimated value (ZMW)')),
                if (type == AssetType.livestock) TextField(controller: qtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Quantity')),
                TextField(controller: notesCtrl, decoration: const InputDecoration(labelText: 'Notes')),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(child: Text('Acquired: ${_fmt(acquired)}')),
                  TextButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: acquired,
                        firstDate: DateTime(DateTime.now().year - 20),
                        lastDate: DateTime(DateTime.now().year + 1),
                      );
                      if (picked != null) setLocal(() => acquired = picked);
                    },
                    icon: const Icon(Icons.event),
                    label: const Text('Pick date'),
                  )
                ]),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                final built = _Asset(
                  nameCtrl.text.trim().isEmpty ? 'Asset' : nameCtrl.text.trim(),
                  type,
                  value: num.tryParse(valueCtrl.text),
                  quantity: int.tryParse(qtyCtrl.text),
                  notes: notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim(),
                  acquired: acquired,
                );
                setState(() {
                  if (existing == null) {
                    _assets.add(built);
                  } else {
                    final i = _assets.indexOf(existing);
                    _assets[i] = built;
                  }
                });
                Navigator.pop(c);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Asset saved')));
              },
              child: Text(existing == null ? 'Add' : 'Save'),
            )
          ],
        );
      }),
    );
  }

  // Helpers
  IconData _icon(AssetType t) => switch (t) {
        AssetType.land => Icons.terrain,
        AssetType.vehicle => Icons.directions_car,
        AssetType.livestock => Icons.pets,
        AssetType.investment => Icons.trending_up,
        AssetType.cash => Icons.account_balance_wallet,
      };

  Widget _kv(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [Expanded(child: Text(k)), Text(v)]),
      );

  void _mockExport(String type) {
    final count = _filtered().length;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Exported $count rows to $type (mock)')));
  }

  static String _fmt(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

// Models
enum AssetType { land, vehicle, livestock, investment, cash }
extension on AssetType {
  String get label => switch (this) {
        AssetType.land => 'Land',
        AssetType.vehicle => 'Vehicle',
        AssetType.livestock => 'Livestock',
        AssetType.investment => 'Investment',
        AssetType.cash => 'Cash',
      };
}

enum AssetTypeFilter { all, land, vehicle, livestock, investment, cash }
extension on AssetTypeFilter {
  String get label => switch (this) {
        AssetTypeFilter.all => 'All types',
        AssetTypeFilter.land => 'Land',
        AssetTypeFilter.vehicle => 'Vehicle',
        AssetTypeFilter.livestock => 'Livestock',
        AssetTypeFilter.investment => 'Investment',
        AssetTypeFilter.cash => 'Cash',
      };
  AssetType? toType() => switch (this) {
        AssetTypeFilter.all => null,
        AssetTypeFilter.land => AssetType.land,
        AssetTypeFilter.vehicle => AssetType.vehicle,
        AssetTypeFilter.livestock => AssetType.livestock,
        AssetTypeFilter.investment => AssetType.investment,
        AssetTypeFilter.cash => AssetType.cash,
      };
}

class _Asset {
  _Asset(this.name, this.type, {this.value, this.quantity, this.notes, required this.acquired});
  String name;
  AssetType type;
  num? value; // ZMW
  int? quantity; // for livestock, items
  String? notes;
  DateTime acquired;
}

class _PortfolioSummary {
  _PortfolioSummary({required this.totalValue, required this.count, required this.avgValue, required this.breakdown});
  final num totalValue;
  final int count;
  final num avgValue;
  final Map<AssetType, num> breakdown;
}
