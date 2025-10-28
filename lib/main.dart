import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flight_field_manager/core/storage.dart';
import 'package:flight_field_manager/core/app_model.dart';
import 'package:flight_field_manager/app.dart';

import 'package:window_manager/window_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Window manager init
  await windowManager.ensureInitialized();

  // Optional default window options (normal mode)
  const opts = WindowOptions(
    size: Size(1100, 750),
    center: true,
    backgroundColor: Colors.transparent,
  );
  windowManager.waitUntilReadyToShow(opts, () async {
    await windowManager.show();
    await windowManager.focus();
  });

  final storage = StorageService();
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppModel(storage)..init(),
      child: const FlightFieldManagerApp(),
    ),
  );
}
