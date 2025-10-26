import 'package:flutter/material.dart';
import 'package:flight_field_manager/features/settings/flags_page.dart';
import 'package:flight_field_manager/features/settings/airframes_page.dart';
import 'package:flight_field_manager/features/settings/quick_events_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings / Managed Data')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.filter_list),
            title: const Text('Flags (Filters)'),
            subtitle: const Text('Manage allowed flags used by Setups and Items'),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FlagsPage())),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.airplanemode_active),
            title: const Text('Airframes'),
            subtitle: const Text('Manage selectable airframe types'),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AirframesPage())),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.flash_on),
            title: const Text('Quick Events'),
            subtitle: const Text('Manage reusable quick event buttons'),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const QuickEventsPage())),
          ),
        ],
      ),
    );
  }
}
