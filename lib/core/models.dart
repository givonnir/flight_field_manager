// # =====================
// # lib/core/models.dart
// # =====================

import 'package:flight_field_manager/core/util.dart';

enum ItemType { check, note, number, choice }

class SetupProfile {
  String id;
  String name;
  List<String> flags; // e.g., ['payload', 'fpv']
  SetupProfile({required this.id, required this.name, required this.flags});
  factory SetupProfile.newProfile(String name, List<String> flags) =>
      SetupProfile(id: newId(), name: name, flags: flags);
  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'flags': flags};
  factory SetupProfile.fromJson(Map<String, dynamic> j) => SetupProfile(
    id: j['id'],
    name: j['name'],
    flags: List<String>.from(j['flags'] ?? []),
  );
}

class ChecklistTemplate {
  String id;
  String name;
  String category; // e.g., "Pre-Flight", "First Flight"
  int version;
  bool isActive;
  ChecklistTemplate({
    required this.id,
    required this.name,
    required this.category,
    this.version = 1,
    this.isActive = true,
  });
  factory ChecklistTemplate.newTemplate(String name, String category) =>
      ChecklistTemplate(id: newId(), name: name, category: category);
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category,
    'version': version,
    'isActive': isActive,
  };
  factory ChecklistTemplate.fromJson(Map<String, dynamic> j) =>
      ChecklistTemplate(
        id: j['id'],
        name: j['name'],
        category: j['category'],
        version: j['version'] ?? 1,
        isActive: j['isActive'] ?? true,
      );
}

class ChecklistItemTemplate {
  String id;
  String checklistTemplateId;
  String text;
  ItemType type;
  List<String> requiredFlags; // item appears only if setup has these flags
  int order;
  ChecklistItemTemplate({
    required this.id,
    required this.checklistTemplateId,
    required this.text,
    this.type = ItemType.check,
    this.requiredFlags = const [],
    this.order = 0,
  });
  factory ChecklistItemTemplate.newItem({
    required String checklistTemplateId,
    required String text,
    ItemType type = ItemType.check,
    List<String> requiredFlags = const [],
    int order = 0,
  }) => ChecklistItemTemplate(
    id: newId(),
    checklistTemplateId: checklistTemplateId,
    text: text,
    type: type,
    requiredFlags: requiredFlags,
    order: order,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'checklistTemplateId': checklistTemplateId,
    'text': text,
    'type': type.name,
    'requiredFlags': requiredFlags,
    'order': order,
  };
  factory ChecklistItemTemplate.fromJson(Map<String, dynamic> j) =>
      ChecklistItemTemplate(
        id: j['id'],
        checklistTemplateId: j['checklistTemplateId'],
        text: j['text'],
        type: ItemType.values.firstWhere(
          (e) => e.name == j['type'],
          orElse: () => ItemType.check,
        ),
        requiredFlags: List<String>.from(j['requiredFlags'] ?? []),
        order: j['order'] ?? 0,
      );
}

class FlightSession {
  String id;
  String title;
  String airframe;
  String setupProfileId;
  DateTime startedAt;
  DateTime? endedAt;
  List<String> checklistTemplateIds;
  FlightSession({
    required this.id,
    required this.title,
    required this.airframe,
    required this.setupProfileId,
    required this.startedAt,
    this.endedAt,
    required this.checklistTemplateIds,
  });
  factory FlightSession.newSession({
    required String title,
    required String airframe,
    required String setupProfileId,
    required List<String> checklistTemplateIds,
  }) => FlightSession(
    id: newId(),
    title: title,
    airframe: airframe,
    setupProfileId: setupProfileId,
    startedAt: nowUtc(),
    checklistTemplateIds: checklistTemplateIds,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'airframe': airframe,
    'setupProfileId': setupProfileId,
    'startedAt': startedAt.toIso8601String(),
    'endedAt': endedAt?.toIso8601String(),
    'checklistTemplateIds': checklistTemplateIds,
  };
  factory FlightSession.fromJson(Map<String, dynamic> j) => FlightSession(
    id: j['id'],
    title: j['title'],
    airframe: j['airframe'],
    setupProfileId: j['setupProfileId'],
    startedAt: DateTime.parse(j['startedAt']).toUtc(),
    endedAt: j['endedAt'] != null ? DateTime.parse(j['endedAt']).toUtc() : null,
    checklistTemplateIds: List<String>.from(j['checklistTemplateIds'] ?? []),
  );
}

class RunChecklistItem {
  String id;
  String flightSessionId;
  String templateItemId;
  dynamic value; // bool/string/number depending on type
  DateTime? timestamp;
  RunChecklistItem({
    required this.id,
    required this.flightSessionId,
    required this.templateItemId,
    this.value,
    this.timestamp,
  });
  factory RunChecklistItem.newRunItem({
    required String flightSessionId,
    required String templateItemId,
  }) => RunChecklistItem(
    id: newId(),
    flightSessionId: flightSessionId,
    templateItemId: templateItemId,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'flightSessionId': flightSessionId,
    'templateItemId': templateItemId,
    'value': value,
    'timestamp': timestamp?.toIso8601String(),
  };
  factory RunChecklistItem.fromJson(Map<String, dynamic> j) => RunChecklistItem(
    id: j['id'],
    flightSessionId: j['flightSessionId'],
    templateItemId: j['templateItemId'],
    value: j['value'],
    timestamp: j['timestamp'] != null
        ? DateTime.parse(j['timestamp']).toUtc()
        : null,
  );
}

class EventLogEntry {
  String id;
  String flightSessionId;
  DateTime timestamp;
  String text;
  List<String> tags;
  String severity; // info|warn|crit
  EventLogEntry({
    required this.id,
    required this.flightSessionId,
    required this.timestamp,
    required this.text,
    this.tags = const [],
    this.severity = 'info',
  });
  factory EventLogEntry.newEntry({
    required String flightSessionId,
    required String text,
    List<String> tags = const [],
    String severity = 'info',
  }) => EventLogEntry(
    id: newId(),
    flightSessionId: flightSessionId,
    timestamp: nowUtc(),
    text: text,
    tags: tags,
    severity: severity,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'flightSessionId': flightSessionId,
    'timestamp': timestamp.toIso8601String(),
    'text': text,
    'tags': tags,
    'severity': severity,
  };
  factory EventLogEntry.fromJson(Map<String, dynamic> j) => EventLogEntry(
    id: j['id'],
    flightSessionId: j['flightSessionId'],
    timestamp: DateTime.parse(j['timestamp']).toUtc(),
    text: j['text'],
    tags: List<String>.from(j['tags'] ?? []),
    severity: j['severity'] ?? 'info',
  );
}

class AppData {
  List<SetupProfile> setups;
  List<ChecklistTemplate> templates;
  List<ChecklistItemTemplate> items;
  List<FlightSession> sessions;
  List<RunChecklistItem> runItems;
  List<EventLogEntry> events;
  AppData({
    required this.setups,
    required this.templates,
    required this.items,
    required this.sessions,
    required this.runItems,
    required this.events,
  });
  Map<String, dynamic> toJson() => {
    'setups': setups.map((e) => e.toJson()).toList(),
    'templates': templates.map((e) => e.toJson()).toList(),
    'items': items.map((e) => e.toJson()).toList(),
    'sessions': sessions.map((e) => e.toJson()).toList(),
    'runItems': runItems.map((e) => e.toJson()).toList(),
    'events': events.map((e) => e.toJson()).toList(),
  };
  factory AppData.fromJson(Map<String, dynamic> j) => AppData(
    setups: (j['setups'] as List? ?? [])
        .map((e) => SetupProfile.fromJson(Map<String, dynamic>.from(e)))
        .toList(),
    templates: (j['templates'] as List? ?? [])
        .map((e) => ChecklistTemplate.fromJson(Map<String, dynamic>.from(e)))
        .toList(),
    items: (j['items'] as List? ?? [])
        .map(
          (e) => ChecklistItemTemplate.fromJson(Map<String, dynamic>.from(e)),
        )
        .toList(),
    sessions: (j['sessions'] as List? ?? [])
        .map((e) => FlightSession.fromJson(Map<String, dynamic>.from(e)))
        .toList(),
    runItems: (j['runItems'] as List? ?? [])
        .map((e) => RunChecklistItem.fromJson(Map<String, dynamic>.from(e)))
        .toList(),
    events: (j['events'] as List? ?? [])
        .map((e) => EventLogEntry.fromJson(Map<String, dynamic>.from(e)))
        .toList(),
  );
  static AppData fresh() {
    final sp = SetupProfile.newProfile('Baseline (no payload)', []);
    final sp2 = SetupProfile.newProfile('Payload mission', ['payload']);
    final t1 = ChecklistTemplate.newTemplate('Pre-Flight', 'Standard');
    final t2 = ChecklistTemplate.newTemplate('First Flight', 'Standard');
    final it = <ChecklistItemTemplate>[
      ChecklistItemTemplate.newItem(
        checklistTemplateId: t1.id,
        text: 'Airframe inspection complete',
        order: 1,
      ),
      ChecklistItemTemplate.newItem(
        checklistTemplateId: t1.id,
        text: 'Battery secured & voltage OK',
        order: 2,
      ),
      ChecklistItemTemplate.newItem(
        checklistTemplateId: t1.id,
        text: 'Payload mounted & powered',
        requiredFlags: ['payload'],
        order: 3,
      ),
      ChecklistItemTemplate.newItem(
        checklistTemplateId: t1.id,
        text: 'Control surfaces correct (Manual)',
        order: 4,
      ),
      ChecklistItemTemplate.newItem(
        checklistTemplateId: t2.id,
        text: 'Failsafe configured & tested',
        order: 1,
      ),
      ChecklistItemTemplate.newItem(
        checklistTemplateId: t2.id,
        text: 'RTF comms recorded',
        order: 2,
      ),
    ];
    return AppData(
      setups: [sp, sp2],
      templates: [t1, t2],
      items: it,
      sessions: [],
      runItems: [],
      events: [],
    );
  }
}
