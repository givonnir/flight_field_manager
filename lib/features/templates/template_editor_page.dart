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
                  final typeSummary = _typeSummary(it);
                  return ListTile(
                    key: ValueKey(it.id),
                    leading: const Icon(Icons.drag_indicator),
                    title: Text(it.text),
                    subtitle: Text(
                      [
                        'Type: ${it.type.name}${typeSummary.isNotEmpty ? ' $typeSummary' : ''}',
                        if (reqNames.isNotEmpty)
                          'Requires: ${reqNames.join(', ')}',
                        'Order: $i',
                      ].join('  •  '),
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

  String _typeSummary(ChecklistItemTemplate it) {
    switch (it.type) {
      case ItemType.number:
        final range = [
          if (it.minValue != null) '${it.minValue}',
          if (it.maxValue != null) '${it.maxValue}',
        ];
        final r = (it.minValue != null || it.maxValue != null)
            ? '(${range.join('..')}${it.unit != null ? ' ${it.unit}' : ''})'
            : (it.unit != null ? '(${it.unit})' : '');
        return r;
      case ItemType.choice:
        final choices = (it.choices ?? const []);
        return choices.isNotEmpty ? '[${choices.join(', ')}]' : '';
      case ItemType.note:
        return it.placeholder != null && it.placeholder!.isNotEmpty
            ? '(note)'
            : '';
      case ItemType.check:
        return '';
    }
  }

  void _addItemDialog(BuildContext context, String templateId) {
    final txt = TextEditingController();
    final order = TextEditingController(text: '0');
    ItemType type = ItemType.check;
    final model = context.read<AppModel>();
    final List<String> selectedFlagIds = [];

    // type-specific controllers
    final unitCtrl = TextEditingController();
    final minCtrl = TextEditingController();
    final maxCtrl = TextEditingController();
    final choicesCtrl = TextEditingController();
    final placeholderCtrl = TextEditingController();
    final defaultCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSt) {
          return AlertDialog(
            title: const Text('Add Item'),
            content: SingleChildScrollView(
              child: Column(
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
                          (e) =>
                              DropdownMenuItem(value: e, child: Text(e.name)),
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
                  const SizedBox(height: 6),
                  if (type == ItemType.number) ...[
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: unitCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Unit (e.g., V, m/s)',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: minCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Min (optional)',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: maxCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Max (optional)',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: defaultCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Default value (optional)',
                      ),
                    ),
                  ],
                  if (type == ItemType.choice) ...[
                    TextField(
                      controller: choicesCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Choices (comma-separated)',
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: defaultCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Default choice (optional)',
                      ),
                    ),
                  ],
                  if (type == ItemType.note) ...[
                    TextField(
                      controller: placeholderCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Placeholder / hint (optional)',
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: defaultCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Default text (optional)',
                      ),
                    ),
                  ],
                  TextField(
                    controller: order,
                    decoration: const InputDecoration(
                      labelText: 'Order (optional)',
                    ),
                    keyboardType: TextInputType.number,
                  ),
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
                  final unit = unitCtrl.text.trim().isEmpty
                      ? null
                      : unitCtrl.text.trim();
                  final minV = double.tryParse(minCtrl.text.trim());
                  final maxV = double.tryParse(maxCtrl.text.trim());
                  final choices = choicesCtrl.text.trim().isEmpty
                      ? null
                      : choicesCtrl.text
                            .split(',')
                            .map((e) => e.trim())
                            .where((e) => e.isNotEmpty)
                            .toList();
                  final placeholder = placeholderCtrl.text.trim().isEmpty
                      ? null
                      : placeholderCtrl.text.trim();
                  dynamic defVal;
                  switch (type) {
                    case ItemType.number:
                      defVal = double.tryParse(defaultCtrl.text.trim());
                      break;
                    case ItemType.choice:
                      defVal = defaultCtrl.text.trim().isEmpty
                          ? null
                          : defaultCtrl.text.trim();
                      break;
                    case ItemType.note:
                      defVal = defaultCtrl.text.trim().isEmpty
                          ? null
                          : defaultCtrl.text.trim();
                      break;
                    case ItemType.check:
                      defVal = null;
                      break;
                  }

                  context.read<AppModel>().addItem(
                    templateId,
                    txt.text.trim(),
                    type: type,
                    requiredFlagIds: selectedFlagIds,
                    order: int.tryParse(order.text.trim()) ?? 0,
                    unit: unit,
                    minValue: minV,
                    maxValue: maxV,
                    choices: choices,
                    placeholder: placeholder,
                    defaultValue: defVal,
                  );
                  // ensure local order reflects newly added item
                  final newList = context
                      .read<AppModel>()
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

    // type-specific controllers
    final unitCtrl = TextEditingController(text: it.unit ?? '');
    final minCtrl = TextEditingController(text: it.minValue?.toString() ?? '');
    final maxCtrl = TextEditingController(text: it.maxValue?.toString() ?? '');
    final choicesCtrl = TextEditingController(
      text: (it.choices ?? const []).join(', '),
    );
    final placeholderCtrl = TextEditingController(text: it.placeholder ?? '');
    final defaultCtrl = TextEditingController(
      text: it.defaultValue?.toString() ?? '',
    );

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSt) {
          return AlertDialog(
            title: const Text('Edit Item'),
            content: SingleChildScrollView(
              child: Column(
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
                          (e) =>
                              DropdownMenuItem(value: e, child: Text(e.name)),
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
                  const SizedBox(height: 6),
                  if (type == ItemType.number) ...[
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: unitCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Unit (e.g., V, m/s)',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: minCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Min (optional)',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: maxCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Max (optional)',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: defaultCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Default value (optional)',
                      ),
                    ),
                  ],
                  if (type == ItemType.choice) ...[
                    TextField(
                      controller: choicesCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Choices (comma-separated)',
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: defaultCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Default choice (optional)',
                      ),
                    ),
                  ],
                  if (type == ItemType.note) ...[
                    TextField(
                      controller: placeholderCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Placeholder / hint (optional)',
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: defaultCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Default text (optional)',
                      ),
                    ),
                  ],
                  TextField(
                    controller: order,
                    decoration: const InputDecoration(labelText: 'Order'),
                    keyboardType: TextInputType.number,
                  ),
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
                  final unit = unitCtrl.text.trim().isEmpty
                      ? null
                      : unitCtrl.text.trim();
                  final minV = double.tryParse(minCtrl.text.trim());
                  final maxV = double.tryParse(maxCtrl.text.trim());
                  final choices = choicesCtrl.text.trim().isEmpty
                      ? null
                      : choicesCtrl.text
                            .split(',')
                            .map((e) => e.trim())
                            .where((e) => e.isNotEmpty)
                            .toList();
                  final placeholder = placeholderCtrl.text.trim().isEmpty
                      ? null
                      : placeholderCtrl.text.trim();
                  dynamic defVal;
                  switch (type) {
                    case ItemType.number:
                      defVal = double.tryParse(defaultCtrl.text.trim());
                      break;
                    case ItemType.choice:
                      defVal = defaultCtrl.text.trim().isEmpty
                          ? null
                          : defaultCtrl.text.trim();
                      break;
                    case ItemType.note:
                      defVal = defaultCtrl.text.trim().isEmpty
                          ? null
                          : defaultCtrl.text.trim();
                      break;
                    case ItemType.check:
                      defVal = null;
                      break;
                  }

                  model.updateItem(
                    it,
                    text: txt.text.trim(),
                    type: type,
                    requiredFlagIds: selectedFlagIds,
                    order: int.tryParse(order.text.trim()) ?? it.order,
                    unit: unit,
                    minValue: minV,
                    maxValue: maxV,
                    choices: choices,
                    placeholder: placeholder,
                    defaultValue: defVal,
                  );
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
