import 'package:flutter_test/flutter_test.dart';
import 'package:my_new_project/models/alarm_model.dart';

void main() {
  test('nextTrigger returns a future date for one-shot alarms', () {
    final now = DateTime(2026, 5, 7, 8);
    const alarm = AlarmModel(
      id: 'test',
      name: 'Morning',
      hour: 7,
      minute: 30,
      repeatDays: [],
      tone: 'Default',
      volume: 0.8,
    );

    expect(alarm.nextTrigger(now), DateTime(2026, 5, 8, 7, 30));
  });
}
