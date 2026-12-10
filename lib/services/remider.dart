import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

class AlarmManager{
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin;
  AlarmManager(this._flutterLocalNotificationsPlugin);
  Future<void> scheduleAlarm(String title,String body,DateTime scheduledTime) async{
    var androidPlatformChannelSpecifies=const AndroidNotificationDetails(
      'alarm_notification',
      'This channel is used for alarm notification',
      importance: Importance.max,
      priority: Priority.high
    );
    //var iOSPlatformChannelSpecifics=IOSNotificationDetails();
    var platformChannelSpecifics=NotificationDetails(
      android:androidPlatformChannelSpecifies,
    );
    await _flutterLocalNotificationsPlugin.zonedSchedule(
   id: 0, // The 'id' parameter (int)
   title: title,
   body: body,
    scheduledDate: tz.TZDateTime.from(scheduledTime,tz.local),// The 'scheduledDate'
    notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails('aflaosi_general', 'aflaosi',importance: Importance.max,
            priority: Priority.high,),
    ), // The 'notificationDetails'
    androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle, // The 'androidScheduleMode'

);

  }
}