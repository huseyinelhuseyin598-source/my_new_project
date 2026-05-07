import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/alarm_provider.dart';
import '../widgets/glass_panel.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final wakeUps = context.watch<AlarmProvider>().wakeUps;
    final lastSeven = wakeUps
        .where(
          (date) =>
              date.isAfter(DateTime.now().subtract(const Duration(days: 7))),
        )
        .length;
    final avgHour = wakeUps.isEmpty
        ? 0.0
        : wakeUps.map((e) => e.hour + e.minute / 60).reduce((a, b) => a + b) /
              wakeUps.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Sleep stats')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Row(
            children: [
              Expanded(
                child: _Metric(title: 'Wake-ups', value: '${wakeUps.length}'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _Metric(title: 'This week', value: '$lastSeven'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _Metric(
            title: 'Average wake time',
            value: wakeUps.isEmpty
                ? '--:--'
                : '${avgHour.floor().toString().padLeft(2, '0')}:${((avgHour % 1) * 60).round().toString().padLeft(2, '0')}',
          ),
          const SizedBox(height: 16),
          GlassPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Recent wake-ups',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                if (wakeUps.isEmpty)
                  const Text('No wake-up records yet')
                else
                  ...wakeUps.reversed
                      .take(10)
                      .map(
                        (date) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.wb_sunny_rounded),
                          title: Text(
                            '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
                          ),
                          trailing: Text(
                            '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}',
                          ),
                        ),
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}
