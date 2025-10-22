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
  final List<String> _quickCustom = [];

  @override
  Widget build(BuildContext context) {
    final model = context.watch<AppModel>();
    final s = model.data.sessions.firstWhere((x) => x.id == widget.sessionId);
    final items = model.materializedItems(s);
    final start = s.startedAt;

    // Group checklist items by template for visual separation
    final Map<String, List<ChecklistItemTemplate>> byTpl = {};
    for (final it in items) {
      byTpl.putIfAbsent(it.checklistTemplateId, () => []).add(it);
    }
    final List<_Row> rows = [];
    byTpl.forEach((tplId, list) {
      final tpl = model.data.templates.firstWhere((t) => t.id == tplId);
      list.sort((a, b) => a.order.compareTo(b.order));
      rows.add(_Row.header(tpl.name));
      for (final it in list) {
        rows.add(_Row.item(it));
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${s.title}  •  ${fmtRel(DateTime.now().toUtc().difference(start))}',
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
          // Checklist (grouped by template with headers)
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
                    itemCount: rows.length,
                    itemBuilder: (_, i) {
                      final row = rows[i];
                      if (row.isHeader) {
                        return Container(
                          color: Theme.of(
                            context,
                          ).colorScheme.surfaceVariant.withOpacity(0.4),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          child: Text(
                            row.headerTitle!,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        );
                      } else {
                        final it = row.item!;
                        final r = model.runState(s.id, it.id);
                        final checked = (r?.value == true);
                        final template = model.data.templates.firstWhere(
                          (t) => t.id == it.checklistTemplateId,
                        );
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
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          const VerticalDivider(width: 1),
          // Event log (with quick-add & merged timeline)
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
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _addEvent(context, s.id),
                          decoration: const InputDecoration(
                            hintText:
                                'Type event… (e.g., "GPS loss", "Dive 40°", "Max 70 m/s")',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: () => _addEvent(context, s.id),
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
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _QuickEventButton(
                        label: 'GPS loss',
                        onTap: () => context.read<AppModel>().addEvent(
                          s.id,
                          'GPS loss',
                          tags: ['gps'],
                          severity: 'warn',
                        ),
                      ),
                      _QuickEventButton(
                        label: 'Mode change',
                        onTap: () => context.read<AppModel>().addEvent(
                          s.id,
                          'Mode change',
                          tags: ['mode'],
                        ),
                      ),
                      _QuickEventButton(
                        label: 'Abort',
                        onTap: () => context.read<AppModel>().addEvent(
                          s.id,
                          'Abort',
                          severity: 'crit',
                        ),
                      ),
                      _QuickEventButton(
                        label: 'Takeoff',
                        onTap: () => context.read<AppModel>().addEvent(
                          s.id,
                          'Takeoff',
                          tags: ['phase'],
                        ),
                      ),
                      _QuickEventButton(
                        label: 'Landing',
                        onTap: () => context.read<AppModel>().addEvent(
                          s.id,
                          'Landing',
                          tags: ['phase'],
                        ),
                      ),
                      // custom quick buttons
                      ..._quickCustom.map(
                        (lbl) => _QuickEventButton(
                          label: lbl,
                          onTap: () =>
                              context.read<AppModel>().addEvent(s.id, lbl),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Add quick button',
                        onPressed: () async {
                          final lbl = await _promptForLabel(context);
                          if (lbl != null && lbl.trim().isNotEmpty)
                            setState(() => _quickCustom.add(lbl.trim()));
                        },
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 16),
                Expanded(
                  child: _TimelineList(flightSessionId: s.id, start: start),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _addEvent(BuildContext context, String sessionId) {
    final txt = eventCtrl.text.trim();
    if (txt.isEmpty) return;
    context.read<AppModel>().addEvent(sessionId, txt);
    eventCtrl.clear();
  }

  Future<String?> _promptForLabel(BuildContext context) async {
    final c = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('New quick event'),
        content: TextField(
          controller: c,
          decoration: const InputDecoration(labelText: 'Button label'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, c.text),
            child: const Text('Add'),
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
    await f.writeAsString(const JsonEncoder.withIndent('  ').convert(obj));
    return f;
  }
}

class _Row {
  final String? headerTitle;
  final ChecklistItemTemplate? item;
  const _Row.header(this.headerTitle) : item = null;
  const _Row.item(this.item) : headerTitle = null;
  bool get isHeader => headerTitle != null;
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

class _TimelineEntry {
  _TimelineEntry(this.ts, this.kind, this.title, this.subtitle, this.icon);
  final DateTime ts;
  final String kind;
  final String title;
  final String subtitle;
  final IconData icon;
}

class _TimelineList extends StatelessWidget {
  final String flightSessionId;
  final DateTime start;
  const _TimelineList({required this.flightSessionId, required this.start});
  @override
  Widget build(BuildContext context) {
    final model = context.watch<AppModel>();
    final evs = model
        .eventsFor(flightSessionId)
        .map(
          (e) => _TimelineEntry(
            e.timestamp,
            'event',
            e.text,
            e.tags.join(', '),
            switch (e.severity) {
              'crit' => Icons.error,
              'warn' => Icons.warning,
              _ => Icons.info_outline,
            },
          ),
        );

    final checks = model.data.runItems
        .where(
          (r) =>
              r.flightSessionId == flightSessionId &&
              r.timestamp != null &&
              r.value == true,
        )
        .map((r) {
          final it = model.data.items.firstWhere(
            (i) => i.id == r.templateItemId,
          );
          final tpl = model.data.templates.firstWhere(
            (t) => t.id == it.checklistTemplateId,
          );
          return _TimelineEntry(
            r.timestamp!,
            'check',
            '✓ ${it.text}',
            tpl.name,
            Icons.check_circle_outline,
          );
        });

    final all = [...evs, ...checks]..sort((a, b) => a.ts.compareTo(b.ts));

    return ListView.separated(
      itemCount: all.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, i) {
        final e = all[i];
        final rel = e.ts.difference(start);
        return ListTile(
          dense: true,
          leading: Icon(e.icon),
          title: Text(e.title),
          subtitle: Text(
            '${fmtAbs(e.ts)}  •  ${fmtRel(rel)}${e.subtitle.isNotEmpty ? '  •  ${e.subtitle}' : ''}',
          ),
        );
      },
    );
  }
}
