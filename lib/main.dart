// # =====================
// # lib/main.dart
// # =====================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flight_field_manager/core/storage.dart';
import 'package:flight_field_manager/core/app_model.dart';
import 'package:flight_field_manager/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = StorageService();
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppModel(storage)..init(),
      child: const FlightFieldManagerApp(),
    ),
  );
}
