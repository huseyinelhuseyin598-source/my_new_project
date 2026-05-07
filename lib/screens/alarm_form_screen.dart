import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/alarm_model.dart';
import '../providers/alarm_provider.dart';
import '../widgets/glass_panel.dart';

class AlarmFormScreen extends StatefulWidget {
  const AlarmFormScreen({this.alarm, super.key});

  final AlarmModel? alarm;

  @override
  State<AlarmFormScreen> createState() => _AlarmFormScreenState();
}

class _AlarmFormScreenState extends State<AlarmFormScreen> {
  static const _tones = [
    'Default',
    'Soft Bell',
    'Morning Air',
    'Digital Pulse',
  ];
  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  late final TextEditingController _name;
  late TimeOfDay _time;
  late List<int> _repeatDays;
  late String _tone;
  late double _volume;
  late bool _vibration;
  late bool _snooze;
  late int _snoozeMinutes;

  @override
  void initState() {
    super.initState();
    final alarm = widget.alarm;
    _name = TextEditingController(text: alarm?.name ?? '');
    _time = TimeOfDay(
      hour: alarm?.hour ?? TimeOfDay.now().hour,
      minute: alarm?.minute ?? TimeOfDay.now().minute,
    );
    _repeatDays = [...?alarm?.repeatDays];
    _tone = alarm?.tone ?? _tones.first;
    _volume = alarm?.volume ?? 0.8;
    _vibration = alarm?.vibration ?? true;
    _snooze = alarm?.snooze ?? true;
    _snoozeMinutes =
        alarm?.snoozeMinutes ?? context.read<AlarmProvider>().defaultSnooze;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.alarm != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? 'Edit alarm' : 'New alarm'),
        actions: [TextButton(onPressed: _save, child: const Text('Save'))],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
          children: [
            GlassPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextButton.icon(
                    onPressed: _pickTime,
                    icon: const Icon(Icons.schedule_rounded),
                    label: Text(
                      _time.format(context),
                      style: Theme.of(context).textTheme.displayMedium
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: _name,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(
                      labelText: 'Alarm name',
                      prefixIcon: Icon(Icons.label_outline_rounded),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GlassPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Repeat days',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(7, (index) {
                      final day = index + 1;
                      final selected = _repeatDays.contains(day);
                      return ChoiceChip(
                        label: Text(_days[index]),
                        selected: selected,
                        onSelected: (_) {
                          setState(() {
                            selected
                                ? _repeatDays.remove(day)
                                : _repeatDays.add(day);
                            _repeatDays.sort();
                          });
                        },
                      );
                    }),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GlassPanel(
              child: Column(
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: _tone,
                    items: _tones
                        .map(
                          (tone) =>
                              DropdownMenuItem(value: tone, child: Text(tone)),
                        )
                        .toList(),
                    onChanged: (value) =>
                        setState(() => _tone = value ?? _tone),
                    decoration: const InputDecoration(
                      labelText: 'Alarm tone',
                      prefixIcon: Icon(Icons.music_note_rounded),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Icon(Icons.volume_up_rounded),
                      Expanded(
                        child: Slider(
                          value: _volume,
                          onChanged: (value) => setState(() => _volume = value),
                        ),
                      ),
                      Text('${(_volume * 100).round()}%'),
                    ],
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Vibration'),
                    value: _vibration,
                    onChanged: (value) => setState(() => _vibration = value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Snooze'),
                    value: _snooze,
                    onChanged: (value) => setState(() => _snooze = value),
                  ),
                  if (_snooze)
                    StepperControl(
                      value: _snoozeMinutes,
                      onChanged: (value) =>
                          setState(() => _snoozeMinutes = value),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) {
      setState(() => _time = picked);
    }
  }

  Future<void> _save() async {
    final provider = context.read<AlarmProvider>();
    final existing = widget.alarm;
    if (existing == null) {
      await provider.addAlarm(
        name: _name.text,
        time: _time,
        repeatDays: _repeatDays,
        tone: _tone,
        volume: _volume,
        vibration: _vibration,
        snooze: _snooze,
        snoozeMinutes: _snoozeMinutes,
      );
    } else {
      await provider.updateAlarm(
        existing.copyWith(
          name: _name.text.trim().isEmpty ? 'Alarm' : _name.text.trim(),
          hour: _time.hour,
          minute: _time.minute,
          repeatDays: _repeatDays,
          tone: _tone,
          volume: _volume,
          vibration: _vibration,
          snooze: _snooze,
          snoozeMinutes: _snoozeMinutes,
        ),
      );
    }
    if (mounted) Navigator.pop(context);
  }
}

class StepperControl extends StatelessWidget {
  const StepperControl({
    required this.value,
    required this.onChanged,
    super.key,
  });

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Text('Snooze minutes')),
        IconButton.filledTonal(
          onPressed: value <= 1 ? null : () => onChanged(value - 1),
          icon: const Icon(Icons.remove_rounded),
        ),
        SizedBox(width: 48, child: Center(child: Text('$value'))),
        IconButton.filledTonal(
          onPressed: () => onChanged(value + 1),
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    );
  }
}
