// # =====================
// # lib/features/session/start_session_page.dart
// # =====================
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:flight_field_manager/core/app_model.dart';
import 'package:flight_field_manager/features/session/run_session_page.dart';

class StartSessionPage extends StatefulWidget {
  const StartSessionPage({super.key});
  @override
  State<StartSessionPage> createState() => _StartSessionPageState();
}

class _StartSessionPageState extends State<StartSessionPage> {
  String? setupId;
  final titleCtrl = TextEditingController(
    text: 'Flight ${DateFormat('yyyyMMdd_HHmm').format(DateTime.now())}',
  );
  final airframeCtrl = TextEditingController(text: 'Test Airframe');
  final Set<String> chosenTemplates = {};

  @override
  Widget build(BuildContext context) {
    final model = context.watch<AppModel>();
    final setups = model.data.setups;
    final templates = model.data.templates.where((t) => t.isActive).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Start Session')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: titleCtrl,
            decoration: const InputDecoration(labelText: 'Session title'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: airframeCtrl,
            decoration: const InputDecoration(labelText: 'Airframe'),
          ),
          const SizedBox(height: 12),
          const Text(
            'Setup Profile',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          DropdownButtonFormField<String>(
            value: setupId,
            onChanged: (v) => setState(() => setupId = v),
            items: setups
                .map(
                  (s) => DropdownMenuItem(
                    value: s.id,
                    child: Text('${s.name} [${s.flags.join(', ')}]'),
                  ),
                )
                .toList(),
            decoration: const InputDecoration(hintText: 'Choose setup'),
          ),
          const SizedBox(height: 12),
          const Text(
            'Checklists to include',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          ...templates.map(
            (t) => CheckboxListTile(
              value: chosenTemplates.contains(t.id),
              onChanged: (v) {
                setState(() {
                  v == true
                      ? chosenTemplates.add(t.id)
                      : chosenTemplates.remove(t.id);
                });
              },
              title: Text(t.name),
              subtitle: Text(t.category),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: (setupId == null || chosenTemplates.isEmpty)
                ? null
                : () {
                    final setup = setups.firstWhere((s) => s.id == setupId);
                    final chosen = templates
                        .where((t) => chosenTemplates.contains(t.id))
                        .toList();
                    final s = model.startSession(
                      title: titleCtrl.text.trim(),
                      airframe: airframeCtrl.text.trim(),
                      setup: setup,
                      templates: chosen,
                    );
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (_) => RunSessionPage(sessionId: s.id),
                      ),
                    );
                  },
            icon: const Icon(Icons.play_arrow),
            label: const Text('Start'),
          ),
        ],
      ),
    );
  }
}
