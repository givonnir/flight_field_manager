import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:window_manager/window_manager.dart';
import 'package:flight_field_manager/core/app_model.dart';
import 'package:flight_field_manager/core/models.dart';
import 'package:flight_field_manager/core/util.dart';

class CompactOverlayPage extends StatefulWidget {
  final String sessionId;
  const CompactOverlayPage({super.key, required this.sessionId});

  @override
  State<CompactOverlayPage> createState() => _CompactOverlayPageState();
}

class _CompactOverlayPageState extends State<CompactOverlayPage> {
  final eventCtrl = TextEditingController();

  final List<String> _quickCustom = [];

  bool _isCompact = true;

  @override
  void initState() {
    super.initState();
    _enterAlwaysOnTop();
  }

  @override
  void dispose() {
    eventCtrl.dispose();
    super.dispose();
  }

  Future<void> _enterAlwaysOnTop() async {
    await windowManager.setAlwaysOnTop(true);
    await windowManager.setSize(const Size(420, 640));
    await windowManager.setResizable(true); // keep small but resizable
  }

  Future<void> _exitAlwaysOnTop() async {
    await windowManager.setAlwaysOnTop(false);
    await windowManager.setSize(const Size(1100, 750));
    await windowManager.center();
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

  @override
  Widget build(BuildContext context) {
    final model = context.watch<AppModel>();
    final s = model.data.sessions.firstWhere((x) => x.id == widget.sessionId);
    final items = model.materializedItems(s);
    final quick = model.data.quickEvents;

    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        _exitAlwaysOnTop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('Compact • ${s.title}'),
          actions: [
            IconButton(
              tooltip: 'Exit compact mode',
              onPressed: () async {
                await _exitAlwaysOnTop();
                if (mounted) Navigator.pop(context);
              },
              icon: const Icon(Icons.push_pin_outlined),
            ),
          ],
        ),
        body: Column(
          children: [
            // Checklist: condensed, one flat list (fast ticking)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                children: [
                  const Text(
                    'Checklist',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  Text(fmtRel(DateTime.now().toUtc().difference(s.startedAt))),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: items.length,
                itemBuilder: (_, i) {
                  final it = items[i];
                  final r = model.runState(s.id, it.id);
                  final checked = (r?.value == true);
                  return CheckboxListTile(
                    dense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                    value: checked,
                    onChanged: (v) => model.setRunValue(s.id, it, v == true),
                    title: Text(
                      it.text,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    secondary: r?.timestamp != null
                        ? Text(
                            TimeOfDay.fromDateTime(
                              r!.timestamp!.toLocal(),
                            ).format(context),
                          )
                        : null,
                  );
                },
              ),
            ),

            const Divider(height: 1),

            // Quick events + input
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: eventCtrl,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _addEvent(context, s.id),
                      decoration: const InputDecoration(
                        hintText: 'Event… (e.g., GPS loss)',
                        isDense: true,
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
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
              child: SizedBox(
                height: 90, // enough for one row of buttons
                child: Wrap(
                  // scrollDirection: Axis.horizontal,
                  children: [
                    // global quick events
                    ...quick.map(
                      (q) => Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: OutlinedButton(
                          onPressed: () => context.read<AppModel>().addEvent(
                            s.id,
                            q.label,
                            tags: q.tags,
                            severity: q.severity,
                          ),
                          child: Text(q.label),
                        ),
                      ),
                    ),

                    // session-local quick buttons
                    ..._quickCustom.map(
                      (lbl) => Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: OutlinedButton(
                          onPressed: () =>
                              context.read<AppModel>().addEvent(s.id, lbl),
                          child: Text(lbl),
                        ),
                      ),
                    ),

                    // "+" button to add another quick event
                    IconButton(
                      onPressed: () async {
                        final lbl = await _promptForLabel(context);
                        if (lbl != null && lbl.trim().isNotEmpty) {
                          setState(() => _quickCustom.add(lbl.trim()));
                        }
                      },
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addEvent(BuildContext context, String sessionId) {
    final txt = eventCtrl.text.trim();
    if (txt.isEmpty) return;
    context.read<AppModel>().addEvent(sessionId, txt);
    eventCtrl.clear();
  }
}
