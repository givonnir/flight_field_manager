// # =====================
// # lib/app.dart
// # =====================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flight_field_manager/core/app_model.dart';
import 'package:flight_field_manager/features/home/home_page.dart';

class FlightFieldManagerApp extends StatelessWidget {
  const FlightFieldManagerApp({super.key});
  @override
  Widget build(BuildContext context) {
    // Ensure model is created
    context.watch<AppModel>();

    final darkScheme = ColorScheme.fromSeed(
      seedColor: Colors.indigo,
      brightness: Brightness.dark,
    );
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flight Field Manager',
      theme: ThemeData(
        colorScheme: darkScheme,
        useMaterial3: true,
        visualDensity: VisualDensity.comfortable,
      ),
      home: const HomePage(),
    );
  }
}
