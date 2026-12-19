import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'app.dart';
import 'state/app_state.dart';
import 'state/reminders.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(const ['Inter'], text);
  });
  final state = await AppState.load();
  runApp(QuickCalcApp(state: state));
  // Notifications are set up after the first frame so they never delay it.
  state.attachReminders(await LocalNotificationReminders.create());
}
