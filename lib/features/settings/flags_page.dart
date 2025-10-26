import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flight_field_manager/core/app_model.dart';
import 'package:flight_field_manager/core/models.dart';

class FlagsPage extends StatelessWidget {
  const FlagsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final model = context.watch<AppModel>();
    final flags = model.data.flags;
    return Scaffold(
      appBar: AppBar(title: const Text('Flags (Filters)')),
      floatingActionButton: FloatingActionButton(onPressed: () => _add(context), child: const Icon(Icons.add)),
      body: ListView.separated(
        itemCount: flags.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, i){
          final f = flags[i];
          final canDelete = model.canDeleteFlag(f);
          return ListTile(
            title: Text(f.name),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(onPressed: ()=> _edit(context, f), icon: const Icon(Icons.edit)),
              IconButton(onPressed: canDelete ? ()=> model.deleteFlag(f) : null, icon: const Icon(Icons.delete)),
            ]),
          );
        },
      ),
    );
  }

  void _add(BuildContext context) {
    final c = TextEditingController();
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('Add Flag'),
      content: TextField(controller: c, decoration: const InputDecoration(labelText: 'Name')),
      actions: [
        TextButton(onPressed: ()=> Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: (){ if (c.text.trim().isEmpty) return; context.read<AppModel>().addFlag(c.text.trim()); Navigator.pop(context); }, child: const Text('Add')),
      ],
    ));
  }

  void _edit(BuildContext context, FlagDef f) {
    final c = TextEditingController(text: f.name);
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('Rename Flag'),
      content: TextField(controller: c, decoration: const InputDecoration(labelText: 'Name')),
      actions: [
        TextButton(onPressed: ()=> Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: (){ if (c.text.trim().isEmpty) return; context.read<AppModel>().renameFlag(f, c.text.trim()); Navigator.pop(context); }, child: const Text('Save')),
      ],
    ));
  }
}
