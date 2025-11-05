import 'package:flight_field_manager/core/util.dart';

enum ItemType { check, note, number, choice }

class FlagDef {
  String id;
  String name;
  FlagDef({required this.id, required this.name});
  factory FlagDef.newDef(String name) => FlagDef(id: newId(), name: name);
  Map<String, dynamic> toJson() => {'id': id, 'name': name};
  factory FlagDef.fromJson(Map<String, dynamic> j) =>
      FlagDef(id: j['id'], name: j['name']);
}

class AirframeType {
  String id;
  String name;

  // NEW (all optional)
  String? defaultSetupId; // points to SetupProfile.id
  List<String> defaultTemplateIds; // points to ChecklistTemplate.id
  String? colorHex; // e.g. '#1976D2'
  String? iconName; // e.g. 'flight', 'send', 'airplanemode_active'

  AirframeType({
    required this.id,
    required this.name,
    this.defaultSetupId,
    List<String>? defaultTemplateIds,
    this.colorHex,
    this.iconName,
  }) : defaultTemplateIds = defaultTemplateIds ?? [];

  factory AirframeType.newType(String name) =>
      AirframeType(id: newId(), name: name);

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'defaultSetupId': defaultSetupId,
    'defaultTemplateIds': defaultTemplateIds,
    'colorHex': colorHex,
    'iconName': iconName,
  };

  factory AirframeType.fromJson(Map<String, dynamic> j) => AirframeType(
    id: j['id'],
    name: j['name'],
    defaultSetupId: j['defaultSetupId'],
    defaultTemplateIds: List<String>.from(j['defaultTemplateIds'] ?? const []),
    colorHex: j['colorHex'],
    iconName: j['iconName'],
  );
}

class QuickEventPreset {
  String id;
  String label;
  List<String> tags;
  String severity; // info|warn|crit
  String? group;
  QuickEventPreset({
    required this.id,
    required this.label,
    this.tags = const [],
    this.severity = 'info',
    this.group,
  });
  factory QuickEventPreset.newPreset(
    String label, {
    List<String> tags = const [],
    String severity = 'info',
    String? group,
  }) => QuickEventPreset(
    id: newId(),
    label: label,
    tags: tags,
    severity: severity,
    group: group,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'tags': tags,
    'severity': severity,
    'group': group,
  };
  factory QuickEventPreset.fromJson(Map<String, dynamic> j) => QuickEventPreset(
    id: j['id'],
    label: j['label'],
    tags: List<String>.from(j['tags'] ?? []),
    severity: j['severity'] ?? 'info',
    group: j['group'],
  );
}

class SetupProfile {
  String id;
  String name;
  List<String> flagIds; // references FlagDef
  SetupProfile({required this.id, required this.name, required this.flagIds});
  factory SetupProfile.newProfile(String name, List<String> flagIds) =>
      SetupProfile(id: newId(), name: name, flagIds: flagIds);
  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'flagIds': flagIds};
  factory SetupProfile.fromJson(Map<String, dynamic> j) => SetupProfile(
    id: j['id'],
    name: j['name'],
    flagIds: List<String>.from(j['flagIds'] ?? []),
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
  List<String> requiredFlagIds; // references FlagDef
  int order;

  // NEW: type-specific fields (all optional / nullable → backward compatible)
  String? unit; // number: "V", "m/s", etc.
  double? minValue; // number
  double? maxValue; // number
  List<String>? choices; // choice
  String? placeholder; // note
  dynamic defaultValue; // number/string/bool depending on type

  ChecklistItemTemplate({
    required this.id,
    required this.checklistTemplateId,
    required this.text,
    this.type = ItemType.check,
    this.requiredFlagIds = const [],
    this.order = 0,
    this.unit,
    this.minValue,
    this.maxValue,
    this.choices,
    this.placeholder,
    this.defaultValue,
  });

  // ChecklistItemTemplate({
  //   required this.id,
  //   required this.checklistTemplateId,
  //   required this.text,
  //   this.type = ItemType.check,
  //   this.requiredFlagIds = const [],
  //   this.order = 0,
  // });
  factory ChecklistItemTemplate.newItem({
    required String checklistTemplateId,
    required String text,
    ItemType type = ItemType.check,
    List<String> requiredFlagIds = const [],
    int order = 0,
    String? unit,
    double? minValue,
    double? maxValue,
    List<String>? choices,
    String? placeholder,
    dynamic defaultValue,
  }) => ChecklistItemTemplate(
    id: newId(),
    checklistTemplateId: checklistTemplateId,
    text: text,
    type: type,
    requiredFlagIds: requiredFlagIds,
    order: order,
    unit: unit,
    minValue: minValue,
    maxValue: maxValue,
    choices: choices,
    placeholder: placeholder,
    defaultValue: defaultValue,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'checklistTemplateId': checklistTemplateId,
    'text': text,
    'type': type.name,
    'requiredFlagIds': requiredFlagIds,
    'order': order,
    'unit': unit,
    'minValue': minValue,
    'maxValue': maxValue,
    'choices': choices,
    'placeholder': placeholder,
    'defaultValue': defaultValue,
  };
  factory ChecklistItemTemplate.fromJson(
    Map<String, dynamic> j,
  ) => ChecklistItemTemplate(
    id: j['id'],
    checklistTemplateId: j['checklistTemplateId'],
    text: j['text'],
    type: ItemType.values.firstWhere(
      (e) => e.name == j['type'],
      orElse: () => ItemType.check,
    ),
    requiredFlagIds: List<String>.from(j['requiredFlagIds'] ?? []),
    order: j['order'] ?? 0,
    unit: j['unit'],
    minValue: (j['minValue'] is num) ? (j['minValue'] as num).toDouble() : null,
    maxValue: (j['maxValue'] is num) ? (j['maxValue'] as num).toDouble() : null,
    choices: (j['choices'] as List?)?.map((e) => e.toString()).toList(),
    placeholder: j['placeholder'],
    defaultValue: j['defaultValue'],
  );
}

class FlightSession {
  String id;
  String title;
  String airframeTypeId; // references AirframeType
  String setupProfileId;
  DateTime startedAt;
  DateTime? endedAt;
  List<String> checklistTemplateIds;
  FlightSession({
    required this.id,
    required this.title,
    required this.airframeTypeId,
    required this.setupProfileId,
    required this.startedAt,
    this.endedAt,
    required this.checklistTemplateIds,
  });
  factory FlightSession.newSession({
    required String title,
    required String airframeTypeId,
    required String setupProfileId,
    required List<String> checklistTemplateIds,
  }) => FlightSession(
    id: newId(),
    title: title,
    airframeTypeId: airframeTypeId,
    setupProfileId: setupProfileId,
    startedAt: nowUtc(),
    checklistTemplateIds: checklistTemplateIds,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'airframeTypeId': airframeTypeId,
    'setupProfileId': setupProfileId,
    'startedAt': startedAt.toIso8601String(),
    'endedAt': endedAt?.toIso8601String(),
    'checklistTemplateIds': checklistTemplateIds,
  };
  factory FlightSession.fromJson(Map<String, dynamic> j) => FlightSession(
    id: j['id'],
    title: j['title'],
    airframeTypeId: j['airframeTypeId'],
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
  List<FlagDef> flags;
  List<AirframeType> airframes;
  List<QuickEventPreset> quickEvents;
  List<SetupProfile> setups;
  List<ChecklistTemplate> templates;
  List<ChecklistItemTemplate> items;
  List<FlightSession> sessions;
  List<RunChecklistItem> runItems;
  List<EventLogEntry> events;
  AppData({
    required this.flags,
    required this.airframes,
    required this.quickEvents,
    required this.setups,
    required this.templates,
    required this.items,
    required this.sessions,
    required this.runItems,
    required this.events,
  });
  Map<String, dynamic> toJson() => {
    'flags': flags.map((e) => e.toJson()).toList(),
    'airframes': airframes.map((e) => e.toJson()).toList(),
    'quickEvents': quickEvents.map((e) => e.toJson()).toList(),
    'setups': setups.map((e) => e.toJson()).toList(),
    'templates': templates.map((e) => e.toJson()).toList(),
    'items': items.map((e) => e.toJson()).toList(),
    'sessions': sessions.map((e) => e.toJson()).toList(),
    'runItems': runItems.map((e) => e.toJson()).toList(),
    'events': events.map((e) => e.toJson()).toList(),
  };
  factory AppData.fromJson(Map<String, dynamic> j) => AppData(
    flags: (j['flags'] as List? ?? [])
        .map((e) => FlagDef.fromJson(Map<String, dynamic>.from(e)))
        .toList(),
    airframes: (j['airframes'] as List? ?? [])
        .map((e) => AirframeType.fromJson(Map<String, dynamic>.from(e)))
        .toList(),
    quickEvents: (j['quickEvents'] as List? ?? [])
        .map((e) => QuickEventPreset.fromJson(Map<String, dynamic>.from(e)))
        .toList(),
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
    final fPayload = FlagDef.newDef('payload');
    final fFpv = FlagDef.newDef('fpv');
    final airframeA = AirframeType.newType('Fixed-wing');
    final airframeB = AirframeType.newType('Quadcopter');

    final sp = SetupProfile.newProfile('Baseline (no payload)', []);
    final sp2 = SetupProfile.newProfile('Payload mission', [fPayload.id]);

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
        requiredFlagIds: [fPayload.id],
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

    final quick = <QuickEventPreset>[
      QuickEventPreset.newPreset(
        'GPS loss',
        tags: ['gps'],
        severity: 'warn',
        group: 'Failures',
      ),
      QuickEventPreset.newPreset('Mode change', tags: ['mode'], group: 'Ops'),
      QuickEventPreset.newPreset('Abort', severity: 'crit', group: 'Emergency'),
      QuickEventPreset.newPreset('Takeoff', tags: ['phase'], group: 'Phases'),
      QuickEventPreset.newPreset('Landing', tags: ['phase'], group: 'Phases'),
    ];

    return AppData(
      flags: [fPayload, fFpv],
      airframes: [airframeA, airframeB],
      quickEvents: quick,
      setups: [sp, sp2],
      templates: [t1, t2],
      items: it,
      sessions: [],
      runItems: [],
      events: [],
    );
  }
}
