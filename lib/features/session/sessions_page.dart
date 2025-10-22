// # =====================
// # lib/features/session/sessions_page.dart
// # =====================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flight_field_manager/core/app_model.dart';
import 'package:flight_field_manager/core/util.dart';
import 'package:flight_field_manager/features/session/run_session_page.dart';

class SessionsPage extends StatelessWidget {
  const SessionsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final model = context.watch<AppModel>();
    final sessions = model.data.sessions.toList()
      ..sort((a, b) => (b.startedAt).compareTo(a.startedAt));
    return Scaffold(
      appBar: AppBar(title: const Text('Sessions')),
      body: ListView.separated(
        itemCount: sessions.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, i) {
          final s = sessions[i];
          return ListTile(
            title: Text(s.title),
            subtitle: Text(
              '${s.airframe} • ${fmtAbs(s.startedAt)}${s.endedAt != null ? ' → ${fmtAbs(s.endedAt!)}' : ''}',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => RunSessionPage(sessionId: s.id),
              ),
            ),
          );
        },
      ),
    );
  }
}
