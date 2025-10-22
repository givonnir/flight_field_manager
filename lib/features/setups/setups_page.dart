// # =====================
// # lib/features/setups/setups_page.dart
// # =====================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flight_field_manager/core/app_model.dart';
import 'package:flight_field_manager/core/models.dart';

class SetupsPage extends StatelessWidget {
  const SetupsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final model = context.watch<AppModel>();
    final setups = model.data.setups;
    return Scaffold(
      appBar: AppBar(title: const Text('Setups')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addSetupDialog(context),
        child: const Icon(Icons.add),
      ),
      body: ListView.separated(
        itemCount: setups.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, i) {
          final s = setups[i];
          return ListTile(
            title: Text(s.name),
            subtitle: Text(
              'Flags: ${s.flags.isEmpty ? '—' : s.flags.join(', ')}',
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: () => _editSetupDialog(context, s),
                  icon: const Icon(Icons.edit),
                ),
                IconButton(
                  onPressed: () => context.read<AppModel>().deleteSetup(s),
                  icon: const Icon(Icons.delete),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _addSetupDialog(BuildContext context) {
    final name = TextEditingController();
    final flags = TextEditingController(text: 'payload');
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('New Setup'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            TextField(
              controller: flags,
              decoration: const InputDecoration(
                labelText: 'Flags (comma separated)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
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
              context.read<AppModel>().addSetup(name.text.trim(), f);
              Navigator.pop(context);
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  void _editSetupDialog(BuildContext context, SetupProfile s) {
    final name = TextEditingController(text: s.name);
    final flags = TextEditingController(text: s.flags.join(', '));
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Setup'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            TextField(
              controller: flags,
              decoration: const InputDecoration(
                labelText: 'Flags (comma separated)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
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
              context.read<AppModel>().updateSetup(
                s,
                name: name.text.trim(),
                flags: f,
              );
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
