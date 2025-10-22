// # =====================
// # lib/features/home/home_page.dart
// # =====================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flight_field_manager/core/app_model.dart';
import 'package:flight_field_manager/features/session/start_session_page.dart';
import 'package:flight_field_manager/features/session/sessions_page.dart';
import 'package:flight_field_manager/features/templates/templates_page.dart';
import 'package:flight_field_manager/features/setups/setups_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) {
    final model = context.watch<AppModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Flight Field Manager')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                FilledButton.icon(
                  onPressed: () => _openStartSession(context),
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('New Session'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _openSessions(context),
                  icon: const Icon(Icons.history),
                  label: Text('Open Sessions (${model.data.sessions.length})'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _openTemplates(context),
                  icon: const Icon(Icons.checklist),
                  label: Text('Templates (${model.data.templates.length})'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _openSetups(context),
                  icon: const Icon(Icons.tune),
                  label: Text('Setups (${model.data.setups.length})'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Quick Tips:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              '• Start a session → choose a Setup → select checklists → run checklist & log events.',
            ),
            const Text(
              '• Items that require flags (e.g., payload) only appear when the Setup includes them.',
            ),
            const Text(
              '• Data autosaves to a single JSON file in your app data folder.',
            ),
          ],
        ),
      ),
    );
  }

  void _openStartSession(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const StartSessionPage()));
  }

  void _openSessions(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const SessionsPage()));
  }

  void _openTemplates(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const TemplatesPage()));
  }

  void _openSetups(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const SetupsPage()));
  }
}
