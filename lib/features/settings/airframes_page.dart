import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flight_field_manager/core/app_model.dart';
import 'package:flight_field_manager/core/models.dart';

class AirframesPage extends StatelessWidget {
  const AirframesPage({super.key});
  @override
  Widget build(BuildContext context) {
    final model = context.watch<AppModel>();
    final items = model.data.airframes;
    return Scaffold(
      appBar: AppBar(title: const Text('Airframes')),
      floatingActionButton: FloatingActionButton(onPressed: () => _add(context), child: const Icon(Icons.add)),
      body: ListView.separated(
        itemCount: items.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, i){
          final a = items[i];
          final canDelete = model.canDeleteAirframe(a);
          return ListTile(
            title: Text(a.name),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(onPressed: ()=> _edit(context, a), icon: const Icon(Icons.edit)),
              IconButton(onPressed: canDelete ? ()=> model.deleteAirframe(a) : null, icon: const Icon(Icons.delete)),
            ]),
          );
        },
      ),
    );
  }

  void _add(BuildContext context) {
    final c = TextEditingController();
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('Add Airframe'),
      content: TextField(controller: c, decoration: const InputDecoration(labelText: 'Name')),
      actions: [
        TextButton(onPressed: ()=> Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: (){ if (c.text.trim().isEmpty) return; context.read<AppModel>().addAirframe(c.text.trim()); Navigator.pop(context); }, child: const Text('Add')),
      ],
    ));
  }

  void _edit(BuildContext context, AirframeType a) {
    final c = TextEditingController(text: a.name);
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('Rename Airframe'),
      content: TextField(controller: c, decoration: const InputDecoration(labelText: 'Name')),
      actions: [
        TextButton(onPressed: ()=> Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: (){ if (c.text.trim().isEmpty) return; context.read<AppModel>().renameAirframe(a, c.text.trim()); Navigator.pop(context); }, child: const Text('Save')),
      ],
    ));
  }
}
