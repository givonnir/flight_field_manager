// # =====================
// # lib/core/util.dart
// # =====================
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();
String newId() => _uuid.v4();

DateTime nowUtc() => DateTime.now().toUtc();

String fmtAbs(DateTime t) =>
    DateFormat('yyyy-MM-dd HH:mm:ss').format(t.toLocal());
String fmtRel(Duration d) =>
    "T+${d.inMinutes.remainder(60).toString().padLeft(2, '0')}:${(d.inSeconds.remainder(60)).toString().padLeft(2, '0')}";
