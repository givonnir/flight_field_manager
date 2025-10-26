import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flight_field_manager/core/app_model.dart';
import 'package:flight_field_manager/core/models.dart';

class TemplateEditorPage extends StatefulWidget {
  final String templateId;
  const TemplateEditorPage({super.key, required this.templateId});

  @override
  State<TemplateEditorPage> createState() => _TemplateEditorPageState();
}

class _TemplateEditorPageState extends State<TemplateEditorPage> {
  // Local, mutable order of item IDs while dragging.
  late List<String> _itemIds;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final model = context.read<AppModel>();
    if (!_initialized) {
      _itemIds = model
          .itemsForTemplate(widget.templateId)
          .map((e) => e.id)
          .toList();
      _initialized = true;
    } else {
      // Resync with latest list if items were added/removed elsewhere.
      final latestIds = model
          .itemsForTemplate(widget.templateId)
          .map((e) => e.id)
          .toList();
      final known = _itemIds.where(latestIds.contains).toList();
      final extras = latestIds.where((id) => !known.contains(id));
      _itemIds = [...known, ...extras];
    }
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<AppModel>();
    final t = model.data.templates.firstWhere((x) => x.id == widget.templateId);
    final nameCtrl = TextEditingController(text: t.name);
    final catCtrl = TextEditingController(text: t.category);
    final flags = model.data.flags;

    // Build the items list in the local (dragged) order.
    final items =
        model
            .itemsForTemplate(widget.templateId)
            .where((it) => _itemIds.contains(it.id))
            .toList()
          ..sort(
            (a, b) => _itemIds.indexOf(a.id).compareTo(_itemIds.indexOf(b.id)),
          );

    return Scaffold(
      appBar: AppBar(title: Text('Edit: ${t.name}')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addItemDialog(context, widget.templateId),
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
                      onChanged: (v) => model.updateTemplate(t, isActive: v),
                    ),
                    const Text('Active'),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Items (drag to reorder)',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const Divider(),
            Expanded(
              child: ReorderableListView.builder(
                buildDefaultDragHandles: false,
                itemCount: items.length,
                onReorder: (oldIndex, newIndex) {
                  setState(() {
                    if (newIndex > oldIndex) newIndex -= 1;
                    final moved = _itemIds.removeAt(oldIndex);
                    _itemIds.insert(newIndex, moved);
                  });
                  context.read<AppModel>().reorderTemplateItems(
                    widget.templateId,
                    _itemIds,
                  );
                },
                itemBuilder: (_, i) {
                  final it = items[i];
                  final reqNames = _namesFor(it.requiredFlagIds, flags);
                  return ListTile(
                    key: ValueKey(it.id),
                    leading: const Icon(Icons.drag_indicator),
                    title: Text(it.text),
                    subtitle: Text(
                      'Type: ${it.type.name}  •  Requires: ${reqNames.isEmpty ? '—' : reqNames.join(', ')}  •  Order: $i',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ReorderableDragStartListener(
                          index: i,
                          child: const Icon(Icons.drag_handle),
                        ),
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
                    onTap: () => _editItemDialog(context, it),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  static List<String> _namesFor(List<String> ids, List<FlagDef> all) {
    final map = {for (final f in all) f.id: f.name};
    return ids.map((id) => map[id] ?? id).toList();
  }

  void _addItemDialog(BuildContext context, String templateId) {
    final txt = TextEditingController();
    final order = TextEditingController(text: '0');
    ItemType type = ItemType.check;
    final model = context.read<AppModel>();
    final List<String> selectedFlagIds = [];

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
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Wrap(
                    spacing: 6,
                    children: model.data.flags
                        .map(
                          (f) => FilterChip(
                            label: Text(f.name),
                            selected: selectedFlagIds.contains(f.id),
                            onSelected: (sel) {
                              setSt(
                                () => sel
                                    ? selectedFlagIds.add(f.id)
                                    : selectedFlagIds.remove(f.id),
                              );
                            },
                          ),
                        )
                        .toList(),
                  ),
                ),
                TextField(
                  controller: order,
                  decoration: const InputDecoration(
                    labelText: 'Order (optional)',
                  ),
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
                  final ord = int.tryParse(order.text.trim());
                  model.addItem(
                    templateId,
                    txt.text.trim(),
                    type: type,
                    requiredFlagIds: selectedFlagIds,
                    order: ord ?? 0,
                  );
                  // Ensure new item appears at end of local order
                  final newList = model
                      .itemsForTemplate(templateId)
                      .map((e) => e.id)
                      .toList();
                  setState(() {
                    _itemIds = newList;
                  });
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
    ItemType type = it.type;
    final model = context.read<AppModel>();
    final List<String> selectedFlagIds = List<String>.from(it.requiredFlagIds);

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
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Wrap(
                    spacing: 6,
                    children: model.data.flags
                        .map(
                          (f) => FilterChip(
                            label: Text(f.name),
                            selected: selectedFlagIds.contains(f.id),
                            onSelected: (sel) {
                              setSt(
                                () => sel
                                    ? selectedFlagIds.add(f.id)
                                    : selectedFlagIds.remove(f.id),
                              );
                            },
                          ),
                        )
                        .toList(),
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
                  model.updateItem(
                    it,
                    text: txt.text.trim(),
                    type: type,
                    requiredFlagIds: selectedFlagIds,
                    order: int.tryParse(order.text.trim()) ?? it.order,
                  );
                  // If ID list is missing this item (unlikely), ensure present
                  if (!_itemIds.contains(it.id)) {
                    setState(() => _itemIds.add(it.id));
                  }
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
