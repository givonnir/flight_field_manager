# Flight Field Manager - AI Coding Instructions

## Architecture Overview

This is a Flutter app for flight operations management with a single-file JSON persistence model and Provider state management.

**Core Data Flow**: `AppModel` (Provider) ↔ `StorageService` ↔ Local JSON file (`ffm_data.json`)
- All app state lives in `AppData` class in `lib/core/models.dart`
- Changes persist automatically via `_persist()` in `AppModel`
- No database - everything serializes to/from JSON with backup on corruption

## Key Architectural Patterns

### ID-Based Relationships
All entities use UUID strings for relationships (not direct object references):
```dart
// Setup references flags by ID
class SetupProfile {
  List<String> flagIds; // References FlagDef.id
}

// Items reference templates by ID  
class ChecklistItemTemplate {
  String checklistTemplateId; // References ChecklistTemplate.id
}
```

### Flag-Based Filtering System
The core workflow uses "flags" to conditionally show checklist items:
1. Define flags (e.g., "payload", "fpv") in Settings
2. Create setup profiles with flag combinations
3. Items with `requiredFlagIds` only appear when those flags are in the active setup
4. This enables context-sensitive checklists (e.g., payload-specific items only show for payload missions)

### Session Runtime Model
- **Templates** define static checklists
- **Sessions** instantiate templates with specific setup/flags
- **RunChecklistItem** tracks individual completion state per session
- **EventLogEntry** provides timestamped logging during sessions

## File Organization

```
lib/
├── main.dart              # App entry point with Provider setup
├── app.dart               # MaterialApp configuration
├── core/
│   ├── models.dart        # All data models with JSON serialization
│   ├── app_model.dart     # Provider state management & business logic
│   ├── storage.dart       # File-based persistence with corruption recovery
│   └── util.dart          # UUID generation, datetime utilities
└── features/              # Feature-based UI organization
    ├── home/              # Main navigation hub
    ├── session/           # Session start/run/history
    ├── templates/         # Checklist template management
    ├── setups/            # Setup profile management
    └── settings/          # Flags, airframes, quick events
```

## Development Workflows

### Adding New Data Types
1. Define model class in `lib/core/models.dart` with JSON serialization
2. Add to `AppData` class with list field
3. Add business logic methods to `AppModel`
4. Create UI in appropriate feature folder

### Extending the Flag System
Flags are string-based references - ensure consistency across:
- `FlagDef.id` in storage
- `SetupProfile.flagIds` selections  
- `ChecklistItemTemplate.requiredFlagIds` filters
- `AppModel.materializedItems()` filtering logic

### Session State Management
Sessions track completion via `RunChecklistItem` entities that link:
- `flightSessionId` → which session
- `templateItemId` → which checklist item  
- `value` → completion state (bool/string/number based on item type)

### JSON Persistence Notes
- Storage auto-creates backup files on corruption
- Legacy data migrations handled in `StorageService.load()`
- All datetime fields stored as ISO8601 strings, parsed to UTC
- File operations use atomic writes via temp files

## UI Patterns

### Provider Integration
Access app state via `context.watch<AppModel>()` - all mutations automatically persist and trigger rebuilds.

### Navigation
Simple `Navigator.push()` with `MaterialPageRoute` - no complex routing needed for this app's scope.

### Form Validation
Validation typically happens through button state (disabled when invalid) rather than explicit validators.

## Key Dependencies

- **provider**: State management via `ChangeNotifier`
- **path_provider**: Cross-platform local storage paths
- **uuid**: Generating unique IDs for all entities
- **intl**: Date/time formatting utilities

## Testing Considerations

Test the flag filtering logic in `AppModel.materializedItems()` - this is the core business logic that determines which checklist items appear for different setup configurations.