class AlarmModel {
  const AlarmModel({
    required this.id,
    required this.name,
    required this.hour,
    required this.minute,
    required this.repeatDays,
    required this.tone,
    required this.volume,
    this.isEnabled = true,
    this.vibration = true,
    this.snooze = true,
    this.snoozeMinutes = 5,
    this.createdAt,
  });

  final String id;
  final String name;
  final int hour;
  final int minute;
  final List<int> repeatDays;
  final String tone;
  final double volume;
  final bool isEnabled;
  final bool vibration;
  final bool snooze;
  final int snoozeMinutes;
  final DateTime? createdAt;

  AlarmModel copyWith({
    String? id,
    String? name,
    int? hour,
    int? minute,
    List<int>? repeatDays,
    String? tone,
    double? volume,
    bool? isEnabled,
    bool? vibration,
    bool? snooze,
    int? snoozeMinutes,
    DateTime? createdAt,
  }) {
    return AlarmModel(
      id: id ?? this.id,
      name: name ?? this.name,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      repeatDays: repeatDays ?? this.repeatDays,
      tone: tone ?? this.tone,
      volume: volume ?? this.volume,
      isEnabled: isEnabled ?? this.isEnabled,
      vibration: vibration ?? this.vibration,
      snooze: snooze ?? this.snooze,
      snoozeMinutes: snoozeMinutes ?? this.snoozeMinutes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  DateTime nextTrigger([DateTime? now]) {
    final base = now ?? DateTime.now();
    DateTime candidate = DateTime(
      base.year,
      base.month,
      base.day,
      hour,
      minute,
    );

    if (repeatDays.isEmpty) {
      if (!candidate.isAfter(base)) {
        candidate = candidate.add(const Duration(days: 1));
      }
      return candidate;
    }

    for (var offset = 0; offset < 8; offset++) {
      final day = base.add(Duration(days: offset));
      candidate = DateTime(day.year, day.month, day.day, hour, minute);
      if (repeatDays.contains(candidate.weekday) && candidate.isAfter(base)) {
        return candidate;
      }
    }
    return candidate.add(const Duration(days: 7));
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'hour': hour,
      'minute': minute,
      'repeatDays': repeatDays,
      'tone': tone,
      'volume': volume,
      'isEnabled': isEnabled,
      'vibration': vibration,
      'snooze': snooze,
      'snoozeMinutes': snoozeMinutes,
      'createdAt': (createdAt ?? DateTime.now()).toIso8601String(),
    };
  }

  factory AlarmModel.fromMap(Map<dynamic, dynamic> map) {
    return AlarmModel(
      id: map['id'] as String,
      name: map['name'] as String,
      hour: map['hour'] as int,
      minute: map['minute'] as int,
      repeatDays: List<int>.from(map['repeatDays'] as List),
      tone: map['tone'] as String,
      volume: (map['volume'] as num).toDouble(),
      isEnabled: map['isEnabled'] as bool? ?? true,
      vibration: map['vibration'] as bool? ?? true,
      snooze: map['snooze'] as bool? ?? true,
      snoozeMinutes: map['snoozeMinutes'] as int? ?? 5,
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? ''),
    );
  }
}
