import 'package:home_widget/home_widget.dart';

import '../models/alarm_model.dart';

class HomeWidgetService {
  HomeWidgetService._();

  static Future<void> updateNextAlarm(AlarmModel? alarm) async {
    await HomeWidget.saveWidgetData<String>(
      'next_alarm_title',
      alarm?.name ?? 'No alarm',
    );
    await HomeWidget.saveWidgetData<String>(
      'next_alarm_time',
      alarm == null
          ? '--:--'
          : '${alarm.hour.toString().padLeft(2, '0')}:${alarm.minute.toString().padLeft(2, '0')}',
    );
    await HomeWidget.updateWidget(
      androidName: 'NextAlarmWidget',
      iOSName: 'NextAlarmWidget',
    );
  }
}
