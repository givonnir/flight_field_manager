// # =====================
// # lib/features/templates/template_editor_page.dart
// # =====================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flight_field_manager/core/app_model.dart';
import 'package:flight_field_manager/core/models.dart';

class TemplateEditorPage extends StatelessWidget {
  final String templateId;
  const TemplateEditorPage({super.key, required this.templateId});
  @override
  Widget build(BuildContext context) {
    final model = context.watch<AppModel>();
    final t = model.data.templates.firstWhere((x) => x.id == templateId);
    final items = model.itemsForTemplate(templateId);
    final nameCtrl = TextEditingController(text: t.name);
    final catCtrl = TextEditingController(text: t.category);

    return Scaffold(
      appBar: AppBar(title: Text('Edit: ${t.name}')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addItemDialog(context, templateId),
        child: const Icon(Icons.add_task),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Template name',
                    ),
                    onChanged: (v) => model.updateTemplate(t, name: v),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: catCtrl,
                    decoration: const InputDecoration(labelText: 'Category'),
                    onChanged: (v) => model.updateTemplate(t, category: v),
                  ),
                ),
                const SizedBox(width: 12),
                Row(
                  children: [
                    Switch(
                      value: t.isActive,
                      onChanged: (v) {
                        model.updateTemplate(t, isActive: v);
                      },
                    ),
                    const Text('Active'),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text('Items', style: TextStyle(fontWeight: FontWeight.bold)),
            const Divider(),
            Expanded(
              child: ListView.separated(
                itemCount: items.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, i) {
                  final it = items[i];
                  return ListTile(
                    title: Text(it.text),
                    subtitle: Text(
                      'Type: ${it.type.name} • Requires: ${it.requiredFlags.isEmpty ? '—' : it.requiredFlags.join(', ')} • Order: ${it.order}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: () => _editItemDialog(context, it),
                          icon: const Icon(Icons.edit),
                        ),
                        IconButton(
                          onPressed: () =>
                              context.read<AppModel>().deleteItem(it),
                          icon: const Icon(Icons.delete),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addItemDialog(BuildContext context, String templateId) {
    final txt = TextEditingController();
    final order = TextEditingController(text: '0');
    final flags = TextEditingController(text: '');
    ItemType type = ItemType.check;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSt) {
          return AlertDialog(
            title: const Text('Add Item'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: txt,
                  decoration: const InputDecoration(labelText: 'Text'),
                ),
                DropdownButtonFormField<ItemType>(
                  value: type,
                  onChanged: (v) => setSt(() => type = v!),
                  items: ItemType.values
                      .map(
                        (e) => DropdownMenuItem(value: e, child: Text(e.name)),
                      )
                      .toList(),
                ),
                TextField(
                  controller: flags,
                  decoration: const InputDecoration(
                    labelText: 'Required flags (comma separated)',
                  ),
                ),
                TextField(
                  controller: order,
                  decoration: const InputDecoration(labelText: 'Order'),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  final f = flags.text.trim().isEmpty
                      ? <String>[]
                      : flags.text
                            .split(',')
                            .map((e) => e.trim())
                            .where((e) => e.isNotEmpty)
                            .toList();
                  context.read<AppModel>().addItem(
                    templateId,
                    txt.text.trim(),
                    type: type,
                    requiredFlags: f,
                    order: int.tryParse(order.text.trim()) ?? 0,
                  );
                  Navigator.pop(ctx);
                },
                child: const Text('Add'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _editItemDialog(BuildContext context, ChecklistItemTemplate it) {
    final txt = TextEditingController(text: it.text);
    final order = TextEditingController(text: it.order.toString());
    final flags = TextEditingController(text: it.requiredFlags.join(', '));
    ItemType type = it.type;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSt) {
          return AlertDialog(
            title: const Text('Edit Item'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: txt,
                  decoration: const InputDecoration(labelText: 'Text'),
                ),
                DropdownButtonFormField<ItemType>(
                  value: type,
                  onChanged: (v) => setSt(() => type = v!),
                  items: ItemType.values
                      .map(
                        (e) => DropdownMenuItem(value: e, child: Text(e.name)),
                      )
                      .toList(),
                ),
                TextField(
                  controller: flags,
                  decoration: const InputDecoration(
                    labelText: 'Required flags (comma separated)',
                  ),
                ),
                TextField(
                  controller: order,
                  decoration: const InputDecoration(labelText: 'Order'),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  final f = flags.text.trim().isEmpty
                      ? <String>[]
                      : flags.text
                            .split(',')
                            .map((e) => e.trim())
                            .where((e) => e.isNotEmpty)
                            .toList();
                  context.read<AppModel>().updateItem(
                    it,
                    text: txt.text.trim(),
                    type: type,
                    requiredFlags: f,
                    order: int.tryParse(order.text.trim()) ?? 0,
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
