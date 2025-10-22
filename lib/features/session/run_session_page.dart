// # =====================
// # lib/features/session/run_session_page.dart
// # =====================
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flight_field_manager/core/app_model.dart';
import 'package:flight_field_manager/core/models.dart';
import 'package:flight_field_manager/core/util.dart';
import 'package:path_provider/path_provider.dart';

class RunSessionPage extends StatefulWidget {
  final String sessionId;
  const RunSessionPage({super.key, required this.sessionId});
  @override
  State<RunSessionPage> createState() => _RunSessionPageState();
}

class _RunSessionPageState extends State<RunSessionPage> {
  final eventCtrl = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final model = context.watch<AppModel>();
    final s = model.data.sessions.firstWhere((x) => x.id == widget.sessionId);
    final items = model.materializedItems(s);
    final start = s.startedAt;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${s.title} • ${fmtRel(DateTime.now().toUtc().difference(start))}',
        ),
        actions: [
          IconButton(
            onPressed: () async {
              final f = await _exportSessionJson(context);
              if (!mounted) return;
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('Exported to: ${f.path}')));
            },
            icon: const Icon(Icons.file_download),
          ),
          IconButton(
            onPressed: () {
              model.endSession(s);
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Session ended.')));
              setState(() {});
            },
            icon: const Icon(Icons.stop_circle_outlined),
          ),
        ],
      ),
      body: Row(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'Checklist',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (_, i) {
                      final it = items[i];
                      final template = model.data.templates.firstWhere(
                        (t) => t.id == it.checklistTemplateId,
                      );
                      final r = model.runState(s.id, it.id);
                      final checked = (r?.value == true);
                      return ListTile(
                        dense: true,
                        leading: Checkbox(
                          value: checked,
                          onChanged: (v) =>
                              model.setRunValue(s.id, it, v == true),
                        ),
                        title: Text(it.text),
                        subtitle: Text(template.name),
                        trailing: r?.timestamp != null
                            ? Text(
                                TimeOfDay.fromDateTime(
                                  r!.timestamp!.toLocal(),
                                ).format(context),
                              )
                            : null,
                        onTap: () =>
                            model.setRunValue(s.id, it, !(r?.value == true)),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'Event Log',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: eventCtrl,
                          decoration: const InputDecoration(
                            hintText:
                                'Type event… (e.g., "GPS loss", "Dive 40°", "Max 70 m/s")',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: () {
                          final txt = eventCtrl.text.trim();
                          if (txt.isEmpty) return;
                          model.addEvent(s.id, txt);
                          eventCtrl.clear();
                        },
                        child: const Text('Add'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Wrap(
                    spacing: 8,
                    children: [
                      _QuickEventButton(
                        label: 'GPS loss',
                        onTap: () => model.addEvent(
                          s.id,
                          'GPS loss',
                          tags: ['gps'],
                          severity: 'warn',
                        ),
                      ),
                      _QuickEventButton(
                        label: 'Mode change',
                        onTap: () =>
                            model.addEvent(s.id, 'Mode change', tags: ['mode']),
                      ),
                      _QuickEventButton(
                        label: 'Abort',
                        onTap: () =>
                            model.addEvent(s.id, 'Abort', severity: 'crit'),
                      ),
                      _QuickEventButton(
                        label: 'Takeoff',
                        onTap: () =>
                            model.addEvent(s.id, 'Takeoff', tags: ['phase']),
                      ),
                      _QuickEventButton(
                        label: 'Landing',
                        onTap: () =>
                            model.addEvent(s.id, 'Landing', tags: ['phase']),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 16),
                Expanded(
                  child: _EventsList(flightSessionId: s.id, start: start),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<File> _exportSessionJson(BuildContext context) async {
    final model = context.read<AppModel>();
    final s = model.data.sessions.firstWhere((x) => x.id == widget.sessionId);
    final dir = await getApplicationDocumentsDirectory();
    final f = File('${dir.path}/session_${s.id}.json');
    final obj = {
      'session': s.toJson(),
      'setup': model.data.setups
          .firstWhere((x) => x.id == s.setupProfileId)
          .toJson(),
      'templates': model.data.templates
          .where((t) => s.checklistTemplateIds.contains(t.id))
          .map((e) => e.toJson())
          .toList(),
      'items': model.materializedItems(s).map((e) => e.toJson()).toList(),
      'runItems': model.data.runItems
          .where((r) => r.flightSessionId == s.id)
          .map((e) => e.toJson())
          .toList(),
      'events': model.data.events
          .where((ev) => ev.flightSessionId == s.id)
          .map((e) => e.toJson())
          .toList(),
    };
    await f.writeAsString(const JsonEncoder.withIndent(' ').convert(obj));
    return f;
  }
}

class _QuickEventButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _QuickEventButton({required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return OutlinedButton(onPressed: onTap, child: Text(label));
  }
}

class _EventsList extends StatelessWidget {
  final String flightSessionId;
  final DateTime start;
  const _EventsList({required this.flightSessionId, required this.start});
  @override
  Widget build(BuildContext context) {
    final model = context.watch<AppModel>();
    final evs = model.eventsFor(flightSessionId);
    return ListView.separated(
      itemCount: evs.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, i) {
        final e = evs[i];
        final rel = e.timestamp.difference(start);
        return ListTile(
          dense: true,
          title: Text(e.text),
          subtitle: Text(
            '${fmtAbs(e.timestamp)} • ${fmtRel(rel)} • ${e.tags.join(', ')}',
          ),
          leading: Icon(switch (e.severity) {
            'crit' => Icons.error,
            'warn' => Icons.warning,
            _ => Icons.info_outline,
          }),
        );
      },
    );
  }
}
