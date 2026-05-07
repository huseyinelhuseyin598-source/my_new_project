import 'dart:async';

import 'package:flutter/material.dart';

import '../models/alarm_model.dart';
import 'glass_panel.dart';

class NextAlarmCard extends StatefulWidget {
  const NextAlarmCard({required this.alarm, super.key});

  final AlarmModel? alarm;

  @override
  State<NextAlarmCard> createState() => _NextAlarmCardState();
}

class _NextAlarmCardState extends State<NextAlarmCard> {
  late Timer _timer;
  Duration _remaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    _tick();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void didUpdateWidget(covariant NextAlarmCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    _tick();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _tick() {
    final alarm = widget.alarm;
    if (!mounted) return;
    setState(() {
      _remaining = alarm == null
          ? Duration.zero
          : alarm.nextTrigger().difference(DateTime.now());
    });
  }

  @override
  Widget build(BuildContext context) {
    final alarm = widget.alarm;
    final hours = _remaining.inHours;
    final minutes = _remaining.inMinutes.remainder(60);
    final seconds = _remaining.inSeconds.remainder(60);

    return GlassPanel(
      padding: const EdgeInsets.all(22),
      child: Row(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Theme.of(
                context,
              ).colorScheme.primary.withValues(alpha: 0.14),
            ),
            child: Icon(
              Icons.alarm_rounded,
              color: Theme.of(context).colorScheme.primary,
              size: 30,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  alarm == null ? 'No upcoming alarm' : alarm.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  alarm == null
                      ? 'Create your first calm wake-up'
                      : '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')} remaining',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.62),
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
