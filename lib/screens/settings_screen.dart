import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/alarm_provider.dart';
import '../widgets/glass_panel.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AlarmProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Settings')),
          body: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              GlassPanel(
                child: Column(
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Dark mode'),
                      secondary: const Icon(Icons.dark_mode_rounded),
                      value: provider.isDarkMode,
                      onChanged: provider.setDarkMode,
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Global vibration'),
                      secondary: const Icon(Icons.vibration_rounded),
                      value: provider.globalVibration,
                      onChanged: provider.setGlobalVibration,
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.snooze_rounded),
                      title: const Text('Default snooze'),
                      subtitle: Slider(
                        min: 1,
                        max: 30,
                        divisions: 29,
                        value: provider.defaultSnooze.toDouble(),
                        label: '${provider.defaultSnooze} min',
                        onChanged: (value) =>
                            provider.setDefaultSnooze(value.round()),
                      ),
                      trailing: Text('${provider.defaultSnooze}m'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              GlassPanel(
                child: Column(
                  children: const [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.notifications_active_rounded),
                      title: Text('Local notifications'),
                      subtitle: Text(
                        'Exact alarms and notification permissions are requested on launch.',
                      ),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.widgets_rounded),
                      title: Text('Home widget'),
                      subtitle: Text(
                        'Next alarm data is exported for Android/iOS native widgets.',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
