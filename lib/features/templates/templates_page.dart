// # =====================
// # lib/features/templates/templates_page.dart
// # =====================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flight_field_manager/core/app_model.dart';
import 'package:flight_field_manager/features/templates/template_editor_page.dart';

class TemplatesPage extends StatelessWidget {
  const TemplatesPage({super.key});
  @override
  Widget build(BuildContext context) {
    final model = context.watch<AppModel>();
    final tpl = model.data.templates;
    return Scaffold(
      appBar: AppBar(title: const Text('Templates')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addTemplateDialog(context),
        child: const Icon(Icons.add),
      ),
      body: ListView.separated(
        itemCount: tpl.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, i) {
          final t = tpl[i];
          return ListTile(
            title: Text(t.name),
            subtitle: Text(
              '${t.category} • v${t.version} • ${t.isActive ? 'Active' : 'Inactive'}',
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => TemplateEditorPage(templateId: t.id),
                    ),
                  ),
                  icon: const Icon(Icons.edit),
                ),
                IconButton(
                  onPressed: () => model.deleteTemplate(t),
                  icon: const Icon(Icons.delete),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _addTemplateDialog(BuildContext context) {
    final name = TextEditingController();
    final category = TextEditingController(text: 'Standard');
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('New Template'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            TextField(
              controller: category,
              decoration: const InputDecoration(labelText: 'Category'),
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
              if (name.text.trim().isEmpty) return;
              context.read<AppModel>().addTemplate(
                name.text.trim(),
                category.text.trim(),
              );
              Navigator.pop(context);
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }
}
