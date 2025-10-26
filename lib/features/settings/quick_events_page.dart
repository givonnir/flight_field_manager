import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flight_field_manager/core/app_model.dart';
import 'package:flight_field_manager/core/models.dart';

class QuickEventsPage extends StatelessWidget {
  const QuickEventsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final model = context.watch<AppModel>();
    final items = model.data.quickEvents;
    return Scaffold(
      appBar: AppBar(title: const Text('Quick Events')),
      floatingActionButton: FloatingActionButton(onPressed: () => _add(context), child: const Icon(Icons.add)),
      body: ListView.separated(
        itemCount: items.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, i){
          final q = items[i];
          return ListTile(
            title: Text(q.label),
            subtitle: Text('${q.group ?? '—'}  •  ${q.severity.toUpperCase()}  •  ${q.tags.isEmpty ? '—' : q.tags.join(', ')}'),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(onPressed: ()=> _edit(context, q), icon: const Icon(Icons.edit)),
              IconButton(onPressed: ()=> model.deleteQuickEvent(q), icon: const Icon(Icons.delete)),
            ]),
          );
        },
      ),
    );
  }

  void _add(BuildContext context) { _editor(context); }

  void _edit(BuildContext context, QuickEventPreset q) { _editor(context, existing: q); }

  void _editor(BuildContext context, {QuickEventPreset? existing}) {
    final label = TextEditingController(text: existing?.label ?? '');
    final tags = TextEditingController(text: existing?.tags.join(', ') ?? '');
    final group = TextEditingController(text: existing?.group ?? '');
    String severity = existing?.severity ?? 'info';

    showDialog(context: context, builder: (_) => StatefulBuilder(builder: (ctx, setSt){ return AlertDialog(
      title: Text(existing == null ? 'Add Quick Event' : 'Edit Quick Event'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: label, decoration: const InputDecoration(labelText: 'Label')),
        TextField(controller: group, decoration: const InputDecoration(labelText: 'Group (optional)')),
        DropdownButtonFormField<String>(value: severity, onChanged: (v)=> setSt(()=> severity = v ?? 'info'),
          items: const ['info','warn','crit'].map((s)=> DropdownMenuItem(value: s, child: Text(s.toUpperCase()))).toList(),
          decoration: const InputDecoration(labelText: 'Severity')),
        TextField(controller: tags, decoration: const InputDecoration(labelText: 'Tags (comma separated)')),
      ]),
      actions: [
        TextButton(onPressed: ()=> Navigator.pop(ctx), child: const Text('Cancel')),
        FilledButton(onPressed: (){
          final list = tags.text.trim().isEmpty ? <String>[] : tags.text.split(',').map((e)=> e.trim()).where((e)=> e.isNotEmpty).toList();
          if (existing == null) {
            context.read<AppModel>().addQuickEvent(label.text.trim(), tags: list, severity: severity, group: group.text.trim().isEmpty ? null : group.text.trim());
          } else {
            context.read<AppModel>().updateQuickEvent(existing, label: label.text.trim(), tags: list, severity: severity, group: group.text.trim().isEmpty ? null : group.text.trim());
          }
          Navigator.pop(ctx);
        }, child: const Text('Save')),
      ],
    ); }));
  }
}
