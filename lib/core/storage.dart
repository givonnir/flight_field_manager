// # =====================
// # lib/core/storage.dart
// # =====================
import 'dart:convert';
import 'dart:io';

import 'package:flight_field_manager/core/models.dart';
import 'package:path_provider/path_provider.dart';

class StorageService {
  final String fileName = 'ffm_data.json';
  File? _file;

  Future<File> _getFile() async {
    if (_file != null) return _file!;
    final dir = await getApplicationDocumentsDirectory();
    final f = File('${dir.path}/$fileName');
    if (!await f.exists()) {
      await f.writeAsString(jsonEncode(AppData.fresh().toJson()));
    }
    _file = f;
    return f;
  }

  Future<AppData> load() async {
    try {
      final f = await _getFile();
      final txt = await f.readAsString();
      final j = jsonDecode(txt) as Map<String, dynamic>;
      return AppData.fromJson(j);
    } catch (_) {
      try {
        final f = await _getFile();
        final bak = File(
          '${f.path}.bak_${DateTime.now().millisecondsSinceEpoch}',
        );
        await f.copy(bak.path);
      } catch (_) {}
      return AppData.fresh();
    }
  }

  Future<void> save(AppData data) async {
    final f = await _getFile();
    final tmp = File('${f.path}.tmp');
    await tmp.writeAsString(jsonEncode(data.toJson()));
    await tmp.rename(f.path);
  }
}
