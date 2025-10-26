import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flight_field_manager/core/app_model.dart';
import 'package:flight_field_manager/core/models.dart';

class SetupsPage extends StatelessWidget { const SetupsPage({super.key});
  @override Widget build(BuildContext context) {
    final model = context.watch<AppModel>();
    final setups = model.data.setups;
    final flags = model.data.flags;
    final map = { for (final f in flags) f.id : f.name };
    return Scaffold(
      appBar: AppBar(title: const Text('Setups')),
      floatingActionButton: FloatingActionButton(onPressed: () => _addSetupDialog(context), child: const Icon(Icons.add)),
      body: ListView.separated(
        itemCount: setups.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, i){ final s = setups[i]; return ListTile(
          title: Text(s.name), subtitle: Text('Flags: ${s.flagIds.isEmpty ? '—' : s.flagIds.map((id)=>map[id]??id).join(', ')}'),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            IconButton(onPressed: ()=> _editSetupDialog(context, s), icon: const Icon(Icons.edit)),
            IconButton(onPressed: ()=> context.read<AppModel>().deleteSetup(s), icon: const Icon(Icons.delete)),
          ]),
        ); },
      ),
    );
  }

  void _addSetupDialog(BuildContext context) {
    final name = TextEditingController();
    final List<String> selected = [];
    showDialog(context: context, builder: (_) => StatefulBuilder(builder: (ctx, setSt){ return AlertDialog(
      title: const Text('New Setup'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: name, decoration: const InputDecoration(labelText: 'Name')),
        const SizedBox(height: 6),
        Align(alignment: Alignment.centerLeft, child: Wrap(spacing: 6, children: context.read<AppModel>().data.flags.map((f) => FilterChip(label: Text(f.name), selected: selected.contains(f.id), onSelected: (sel){ setSt(()=> sel ? selected.add(f.id) : selected.remove(f.id)); })).toList())),
      ]),
      actions: [
        TextButton(onPressed: ()=> Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: (){ context.read<AppModel>().addSetup(name.text.trim(), selected); Navigator.pop(context); }, child: const Text('Create')),
      ],
    ); }));
  }

  void _editSetupDialog(BuildContext context, SetupProfile s) {
    final name = TextEditingController(text: s.name);
    final List<String> selected = List<String>.from(s.flagIds);
    showDialog(context: context, builder: (_) => StatefulBuilder(builder: (ctx, setSt){ return AlertDialog(
      title: const Text('Edit Setup'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: name, decoration: const InputDecoration(labelText: 'Name')),
        const SizedBox(height: 6),
        Align(alignment: Alignment.centerLeft, child: Wrap(spacing: 6, children: context.read<AppModel>().data.flags.map((f) => FilterChip(label: Text(f.name), selected: selected.contains(f.id), onSelected: (sel){ setSt(()=> sel ? selected.add(f.id) : selected.remove(f.id)); })).toList())),
      ]),
      actions: [
        TextButton(onPressed: ()=> Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: (){ context.read<AppModel>().updateSetup(s, name: name.text.trim(), flagIds: selected); Navigator.pop(context); }, child: const Text('Save')),
      ],
    ); }));
  }
}
