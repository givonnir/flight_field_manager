import 'package:flutter/foundation.dart';
import 'package:flight_field_manager/core/models.dart';
import 'package:flight_field_manager/core/storage.dart';
import 'package:flight_field_manager/core/util.dart';

class AppModel extends ChangeNotifier {
  final StorageService storage;
  AppData _data = AppData.fresh();
  AppData get data => _data;

  AppModel(this.storage);

  Future<void> init() async {
    _data = await storage.load();
    notifyListeners();
  }

  Future<void> _persist() async {
    await storage.save(_data);
  }

  // Put near other template methods
  void reorderTemplateItems(String templateId, List<String> orderedItemIds) {
    // Normalize all item.order based on the new sequence
    final items = _data.items
        .where((e) => e.checklistTemplateId == templateId)
        .toList();
    final byId = {for (final it in items) it.id: it};
    for (var i = 0; i < orderedItemIds.length; i++) {
      final id = orderedItemIds[i];
      final it = byId[id];
      if (it != null) it.order = i; // 0..N
    }
    _persist();
    notifyListeners();
  }

  // Managed lists
  // Flags
  void addFlag(String name) {
    _data.flags.add(FlagDef.newDef(name));
    _persist();
    notifyListeners();
  }

  void renameFlag(FlagDef f, String name) {
    f.name = name;
    _persist();
    notifyListeners();
  }

  bool canDeleteFlag(FlagDef f) =>
      !_data.setups.any((s) => s.flagIds.contains(f.id)) &&
      !_data.items.any((it) => it.requiredFlagIds.contains(f.id));
  void deleteFlag(FlagDef f) {
    if (!canDeleteFlag(f)) return;
    _data.flags.removeWhere((x) => x.id == f.id);
    _persist();
    notifyListeners();
  }

  // Airframes
  void addAirframe(String name) {
    _data.airframes.add(AirframeType.newType(name));
    _persist();
    notifyListeners();
  }

  void renameAirframe(AirframeType a, String name) {
    a.name = name;
    _persist();
    notifyListeners();
  }

  bool canDeleteAirframe(AirframeType a) =>
      !_data.sessions.any((s) => s.airframeTypeId == a.id);
  void deleteAirframe(AirframeType a) {
    if (!canDeleteAirframe(a)) return;
    _data.airframes.removeWhere((x) => x.id == a.id);
    _persist();
    notifyListeners();
  }

  void updateAirframe(
    AirframeType a, {
    String? name,
    String? defaultSetupId,
    List<String>? defaultTemplateIds,
    String? colorHex,
    String? iconName,
  }) {
    a.name = name ?? a.name;
    a.defaultSetupId = defaultSetupId ?? a.defaultSetupId;
    if (defaultTemplateIds != null) a.defaultTemplateIds = defaultTemplateIds;
    a.colorHex = colorHex ?? a.colorHex;
    a.iconName = iconName ?? a.iconName;
    _persist();
    notifyListeners();
  }

  // Quick events
  void addQuickEvent(
    String label, {
    List<String> tags = const [],
    String severity = 'info',
    String? group,
  }) {
    _data.quickEvents.add(
      QuickEventPreset.newPreset(
        label,
        tags: tags,
        severity: severity,
        group: group,
      ),
    );
    _persist();
    notifyListeners();
  }

  void updateQuickEvent(
    QuickEventPreset q, {
    String? label,
    List<String>? tags,
    String? severity,
    String? group,
  }) {
    q.label = label ?? q.label;
    q.tags = tags ?? q.tags;
    q.severity = severity ?? q.severity;
    q.group = group ?? q.group;
    _persist();
    notifyListeners();
  }

  void deleteQuickEvent(QuickEventPreset q) {
    _data.quickEvents.removeWhere((x) => x.id == q.id);
    _persist();
    notifyListeners();
  }

  // Setup Profiles
  void addSetup(String name, List<String> flagIds) {
    _data.setups.add(SetupProfile.newProfile(name, flagIds));
    _persist();
    notifyListeners();
  }

  void updateSetup(SetupProfile s, {String? name, List<String>? flagIds}) {
    s.name = name ?? s.name;
    s.flagIds = flagIds ?? s.flagIds;
    _persist();
    notifyListeners();
  }

  void deleteSetup(SetupProfile s) {
    _data.setups.removeWhere((e) => e.id == s.id);
    _persist();
    notifyListeners();
  }

  // Templates
  void addTemplate(String name, String category) {
    _data.templates.add(ChecklistTemplate.newTemplate(name, category));
    _persist();
    notifyListeners();
  }

  void updateTemplate(
    ChecklistTemplate t, {
    String? name,
    String? category,
    bool? isActive,
  }) {
    t.name = name ?? t.name;
    t.category = category ?? t.category;
    if (isActive != null) t.isActive = isActive;
    _persist();
    notifyListeners();
  }

  void deleteTemplate(ChecklistTemplate t) {
    _data.items.removeWhere((e) => e.checklistTemplateId == t.id);
    _data.templates.removeWhere((e) => e.id == t.id);
    _persist();
    notifyListeners();
  }

  List<ChecklistItemTemplate> itemsForTemplate(String templateId) {
    final list = _data.items
        .where((e) => e.checklistTemplateId == templateId)
        .toList();
    list.sort((a, b) => a.order.compareTo(b.order));
    return list;
  }

  void addItem(
    String templateId,
    String text, {
    ItemType type = ItemType.check,
    List<String> requiredFlagIds = const [],
    int order = 0,
    String? unit,
    double? minValue,
    double? maxValue,
    List<String>? choices,
    String? placeholder,
    dynamic defaultValue,
  }) {
    _data.items.add(
      ChecklistItemTemplate.newItem(
        checklistTemplateId: templateId,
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
      ),
    );
    _persist();
    notifyListeners();
  }

  void updateItem(
    ChecklistItemTemplate it, {
    String? text,
    ItemType? type,
    List<String>? requiredFlagIds,
    int? order,
    String? unit,
    double? minValue,
    double? maxValue,
    List<String>? choices,
    String? placeholder,
    dynamic defaultValue,
  }) {
    it.text = text ?? it.text;
    it.type = type ?? it.type;
    if (requiredFlagIds != null) it.requiredFlagIds = requiredFlagIds;
    if (order != null) it.order = order;
    it.unit = unit ?? it.unit;
    it.minValue = minValue ?? it.minValue;
    it.maxValue = maxValue ?? it.maxValue;
    if (choices != null) it.choices = choices;
    it.placeholder = placeholder ?? it.placeholder;
    it.defaultValue = defaultValue ?? it.defaultValue;
    _persist();
    notifyListeners();
  }

  void deleteItem(ChecklistItemTemplate it) {
    _data.items.removeWhere((e) => e.id == it.id);
    _persist();
    notifyListeners();
  }

  // Sessions
  FlightSession startSession({
    required String title,
    required String airframeTypeId,
    required SetupProfile setup,
    required List<ChecklistTemplate> templates,
  }) {
    final s = FlightSession.newSession(
      title: title,
      airframeTypeId: airframeTypeId,
      setupProfileId: setup.id,
      checklistTemplateIds: templates.map((e) => e.id).toList(),
    );
    _data.sessions.add(s);
    _persist();
    notifyListeners();
    return s;
  }

  void endSession(FlightSession s) {
    s.endedAt = nowUtc();
    _persist();
    notifyListeners();
  }

  // Run Items
  List<ChecklistItemTemplate> materializedItems(FlightSession s) {
    final setup = _data.setups.firstWhere((e) => e.id == s.setupProfileId);
    final chosen = _data.items
        .where((it) => s.checklistTemplateIds.contains(it.checklistTemplateId))
        .toList();
    bool hasAllRequired(List<String> req) =>
        req.every((f) => setup.flagIds.contains(f));
    final filtered = chosen
        .where((it) => hasAllRequired(it.requiredFlagIds))
        .toList();
    filtered.sort((a, b) {
      final ta = _data.templates.firstWhere(
        (t) => t.id == a.checklistTemplateId,
      );
      final tb = _data.templates.firstWhere(
        (t) => t.id == b.checklistTemplateId,
      );
      final c = ta.name.compareTo(tb.name);
      if (c != 0) return c;
      return a.order.compareTo(b.order);
    });
    return filtered;
  }

  RunChecklistItem? runState(String flightSessionId, String templateItemId) {
    try {
      return _data.runItems.firstWhere(
        (r) =>
            r.flightSessionId == flightSessionId &&
            r.templateItemId == templateItemId,
      );
    } catch (_) {
      return null;
    }
  }

  void setRunValue(
    String flightSessionId,
    ChecklistItemTemplate it,
    dynamic value,
  ) {
    var r = runState(flightSessionId, it.id);
    if (r == null) {
      r = RunChecklistItem.newRunItem(
        flightSessionId: flightSessionId,
        templateItemId: it.id,
      );
      _data.runItems.add(r);
    }
    r.value = value;
    r.timestamp = nowUtc();
    _persist();
    notifyListeners();
  }

  // Events
  List<EventLogEntry> eventsFor(String flightSessionId) {
    final list = _data.events
        .where((e) => e.flightSessionId == flightSessionId)
        .toList();
    list.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    return list;
  }

  void addEvent(
    String flightSessionId,
    String text, {
    List<String> tags = const [],
    String severity = 'info',
  }) {
    _data.events.add(
      EventLogEntry.newEntry(
        flightSessionId: flightSessionId,
        text: text,
        tags: tags,
        severity: severity,
      ),
    );
    _persist();
    notifyListeners();
  }
}
