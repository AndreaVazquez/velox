import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quickcalc/app.dart';
import 'package:quickcalc/l10n/app_localizations.dart';
import 'package:quickcalc/l10n/lang.dart';
import 'package:quickcalc/state/app_state.dart';
import 'package:quickcalc/state/reminders.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Loads the real fonts so text renders as in the app instead of as boxes.
Future<void> loadAppFonts() async {
  Future<void> load(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final path in paths) {
      loader.addFont(File(path).readAsBytes().then((b) => ByteData.sublistView(b)));
    }
    await loader.load();
  }

  await load('Inter', [
    for (final w in ['Light', 'Regular', 'Medium', 'SemiBold', 'Bold']) 'assets/fonts/Inter-$w.ttf',
  ]);
  final flutterRoot = Platform.environment['FLUTTER_ROOT'] ??
      File(Platform.resolvedExecutable).parent.parent.parent.parent.parent.parent.path;
  final icons = File('$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (icons.existsSync()) await load('MaterialIcons', [icons.path]);
}

/// A state with no progress. The test device runs in English, so the
/// language is fixed explicitly; Spanish unless [lang] says otherwise.
Future<AppState> freshState({
  DateTime Function()? clock,
  Map<String, Object> prefs = const {},
  Lang lang = Lang.es,
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final state = AppState(await SharedPreferences.getInstance(), clock: clock)..language = lang;
  currentLang = lang;
  return state;
}

const shotKey = ValueKey('screenshot-root');

Future<void> pumpApp(WidgetTester tester, AppState state, {Size size = const Size(390, 844)}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(RepaintBoundary(key: shotKey, child: QuickCalcApp(state: state)));
  await tester.pump(const Duration(milliseconds: 600));
}

/// Writes a PNG of the current frame when SHOTS_DIR is set.
Future<void> capture(WidgetTester tester, String name) async {
  final dir = Platform.environment['SHOTS_DIR'];
  if (dir == null) return;
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(shotKey));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$dir/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

/// Records what the app asks the notification service to do.
class FakeReminders implements Reminders {
  FakeReminders({this.granted = true});

  final bool granted;
  List<DateTime> scheduled = [];
  String? firstTitle;
  int cancels = 0;

  @override
  Future<bool> requestPermission() async => granted;

  @override
  Future<void> replace(List<DateTime> times, AppLocalizations strings) async {
    scheduled = times;
    firstTitle = times.isEmpty ? null : reminderText(strings, times.first).$1;
  }

  @override
  Future<void> cancelAll() async {
    scheduled = [];
    cancels++;
  }
}
