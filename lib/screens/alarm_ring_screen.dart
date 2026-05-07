import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/alarm_provider.dart';

class AlarmRingScreen extends StatelessWidget {
  const AlarmRingScreen({super.key});

  static const routeName = '/alarm-ring';

  @override
  Widget build(BuildContext context) {
    final alarm = context.watch<AlarmProvider>().nextAlarm;

    return Scaffold(
      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).colorScheme.primary.withValues(alpha: 0.95),
              Theme.of(context).colorScheme.tertiary.withValues(alpha: 0.88),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.alarm_on_rounded, size: 92, color: Colors.white),
              const SizedBox(height: 28),
              Text(
                alarm?.name ?? 'Alarm',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                TimeOfDay.now().format(context),
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 54),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: alarm == null
                          ? null
                          : () async {
                              await context.read<AlarmProvider>().snoozeAlarm(
                                alarm,
                              );
                              if (context.mounted) Navigator.pop(context);
                            },
                      icon: const Icon(Icons.snooze_rounded),
                      label: const Text('Snooze'),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () async {
                        await context.read<AlarmProvider>().recordWakeUp();
                        if (context.mounted) Navigator.pop(context);
                      },
                      icon: const Icon(Icons.stop_rounded),
                      label: const Text('Stop'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
