import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flight_field_manager/core/app_model.dart';
import 'package:flight_field_manager/core/models.dart';

import 'package:flight_field_manager/core/models.dart';
import 'package:provider/provider.dart';
import 'package:flight_field_manager/core/app_model.dart';

class AirframesPage extends StatelessWidget {
  const AirframesPage({super.key});
  @override
  Widget build(BuildContext context) {
    final model = context.watch<AppModel>();
    final items = model.data.airframes;
    return Scaffold(
      appBar: AppBar(title: const Text('Airframes')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _add(context),
        child: const Icon(Icons.add),
      ),
      body: ListView.separated(
        itemCount: items.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, i) {
          final a = items[i];
          final canDelete = model.canDeleteAirframe(a);
          return ListTile(
            title: Text(a.name),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: () => _edit(context, a),
                  icon: const Icon(Icons.edit),
                ),
                IconButton(
                  onPressed: canDelete ? () => model.deleteAirframe(a) : null,
                  icon: const Icon(Icons.delete),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _add(BuildContext context) {
    final c = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add Airframe'),
        content: TextField(
          controller: c,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (c.text.trim().isEmpty) return;
              context.read<AppModel>().addAirframe(c.text.trim());
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  // void _edit(BuildContext context, AirframeType a) {
  //   final c = TextEditingController(text: a.name);
  //   showDialog(
  //     context: context,
  //     builder: (_) => AlertDialog(
  //       title: const Text('Rename Airframe'),
  //       content: TextField(
  //         controller: c,
  //         decoration: const InputDecoration(labelText: 'Name'),
  //       ),
  //       actions: [
  //         TextButton(
  //           onPressed: () => Navigator.pop(context),
  //           child: const Text('Cancel'),
  //         ),
  //         FilledButton(
  //           onPressed: () {
  //             if (c.text.trim().isEmpty) return;
  //             context.read<AppModel>().renameAirframe(a, c.text.trim());
  //             Navigator.pop(context);
  //           },
  //           child: const Text('Save'),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  void _edit(BuildContext context, AirframeType a) {
    final model = context.read<AppModel>();
    final name = TextEditingController(text: a.name);
    String? defaultSetupId = a.defaultSetupId;
    // Work on a local, mutable copy of the selected templates
    final selectedTplIds = a.defaultTemplateIds.toSet();
    final colorHex = TextEditingController(text: a.colorHex ?? '');
    final iconName = TextEditingController(text: a.iconName ?? '');

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSt) {
          return AlertDialog(
            title: const Text('Edit Airframe'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: name,
                    decoration: const InputDecoration(labelText: 'Name'),
                  ),

                  const SizedBox(height: 12),
                  const Text(
                    'Default Setup',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  DropdownButtonFormField<String>(
                    value: defaultSetupId,
                    isExpanded: true,
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('— None —'),
                      ),
                      ...model.data.setups.map(
                        (s) =>
                            DropdownMenuItem(value: s.id, child: Text(s.name)),
                      ),
                    ],
                    onChanged: (v) => setSt(() => defaultSetupId = v),
                  ),

                  const SizedBox(height: 12),
                  const Text(
                    'Default Checklists',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: model.data.templates
                        .where((t) => t.isActive)
                        .map(
                          (t) => FilterChip(
                            label: Text('${t.name} (${t.category})'),
                            selected: selectedTplIds.contains(t.id),
                            onSelected: (sel) {
                              setSt(() {
                                sel
                                    ? selectedTplIds.add(t.id)
                                    : selectedTplIds.remove(t.id);
                              });
                            },
                          ),
                        )
                        .toList(),
                  ),

                  const SizedBox(height: 12),
                  const Text(
                    'Visuals (optional)',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: colorHex,
                          decoration: const InputDecoration(
                            labelText: 'Color Hex (e.g. #1976D2)',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: iconName,
                          decoration: const InputDecoration(
                            labelText: 'Icon name (e.g. airplanemode_active)',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text('Tip: icon names are from Material Icons.'),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  model.updateAirframe(
                    a,
                    name: name.text.trim().isEmpty ? a.name : name.text.trim(),
                    defaultSetupId: defaultSetupId,
                    defaultTemplateIds: selectedTplIds.toList(),
                    colorHex: colorHex.text.trim().isEmpty
                        ? null
                        : colorHex.text.trim(),
                    iconName: iconName.text.trim().isEmpty
                        ? null
                        : iconName.text.trim(),
                  );
                  Navigator.pop(ctx);
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      ),
    );
  }
}
