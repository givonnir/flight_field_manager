// # =====================
// # lib/core/app_model.dart
// # =====================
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

  // Setup Profiles
  void addSetup(String name, List<String> flags) {
    _data.setups.add(SetupProfile.newProfile(name, flags));
    _persist();
    notifyListeners();
  }

  void updateSetup(SetupProfile s, {String? name, List<String>? flags}) {
    s.name = name ?? s.name;
    s.flags = flags ?? s.flags;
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
    List<String> requiredFlags = const [],
    int order = 0,
  }) {
    _data.items.add(
      ChecklistItemTemplate.newItem(
        checklistTemplateId: templateId,
        text: text,
        type: type,
        requiredFlags: requiredFlags,
        order: order,
      ),
    );
    _persist();
    notifyListeners();
  }

  void updateItem(
    ChecklistItemTemplate it, {
    String? text,
    ItemType? type,
    List<String>? requiredFlags,
    int? order,
  }) {
    it.text = text ?? it.text;
    it.type = type ?? it.type;
    if (requiredFlags != null) it.requiredFlags = requiredFlags;
    if (order != null) it.order = order;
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
    required String airframe,
    required SetupProfile setup,
    required List<ChecklistTemplate> templates,
  }) {
    final s = FlightSession.newSession(
      title: title,
      airframe: airframe,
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
        req.every((f) => setup.flags.contains(f));
    final filtered = chosen
        .where((it) => hasAllRequired(it.requiredFlags))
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

  // Export (JSON in app data directory)
  // Returns file path for snackbar UX (export used directly in UI earlier)
}
