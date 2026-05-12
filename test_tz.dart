import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

void main() {
  tz.initializeTimeZones();
  tz.setLocalLocation(tz.getLocation('UTC'));

  DateTime localNow = DateTime.now(); // dart local time
  print('Local now: $localNow');
  
  DateTime future = localNow.add(Duration(minutes: 10));
  print('Dart future: $future');

  tz.TZDateTime tzFuture = tz.TZDateTime.from(future, tz.local);
  print('TZDateTime: $tzFuture');
  print('TZDateTime timezone: ${tzFuture.location.name}');
}
