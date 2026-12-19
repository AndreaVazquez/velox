import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/curriculum.dart';
import '../data/models.dart';
import '../data/sprint.dart';
import '../l10n/app_localizations.dart';
import '../l10n/lang.dart';
import 'reminders.dart';
import 'session.dart';
import 'session_builder.dart';

const _storageKey = 'velox.state.v1';

/// Days until the next review for each Leitner box.
const reviewIntervals = [0, 1, 2, 4, 7, 15, 30];

String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

DateTime parseDay(String key) {
  final p = key.split('-').map(int.parse).toList();
  return DateTime(p[0], p[1], p[2]);
}

/// Calendar arithmetic that is safe across daylight-saving changes.
DateTime addDays(DateTime d, int days) => DateTime(d.year, d.month, d.day + days);

/// Whole calendar days from [a] to [b]. Uses UTC so a 23- or 25-hour day
/// around a daylight-saving change still counts as one day.
int daysBetween(DateTime a, DateTime b) =>
    DateTime.utc(b.year, b.month, b.day).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

class LevelBest {
  const LevelBest({required this.accuracy, required this.avgMs, required this.day});

  factory LevelBest.fromJson(Map<String, dynamic> j) => LevelBest(
        accuracy: (j['a'] as num).toDouble(),
        avgMs: j['ms'] as int,
        day: j['d'] as String,
      );

  final double accuracy;
  final int avgMs;
  final String day;

  bool get passed => accuracy >= kPassAccuracy - 1e-9;

  bool betterThan(LevelBest o) =>
      accuracy > o.accuracy + 1e-9 ||
      ((accuracy - o.accuracy).abs() < 1e-9 && avgMs < o.avgMs);

  Map<String, dynamic> toJson() => {'a': accuracy, 'ms': avgMs, 'd': day};
}

class TechniqueProgress {
  TechniqueProgress();

  factory TechniqueProgress.fromJson(Map<String, dynamic> j) {
    final p = TechniqueProgress()
      ..box = j['box'] as int? ?? 0
      ..nextReview = j['next'] as String?
      ..lastPromotion = j['promo'] as String?
      ..lastPracticed = j['last'] as String?
      ..answered = j['n'] as int? ?? 0
      ..correct = j['ok'] as int? ?? 0
      ..correctMs = j['ms'] as int? ?? 0
      ..placed = j['placed'] as bool? ?? false;
    final best = j['best'] as Map<String, dynamic>? ?? const {};
    for (final e in best.entries) {
      p.best[int.parse(e.key)] = LevelBest.fromJson(e.value as Map<String, dynamic>);
    }
    return p;
  }

  final Map<int, LevelBest> best = {};
  int box = 0;
  String? nextReview;
  String? lastPromotion;
  String? lastPracticed;
  int answered = 0;
  int correct = 0;
  int correctMs = 0;

  /// Answered well in the placement test, so its lesson can be skipped.
  bool placed = false;

  bool passed(int level) => best[level]?.passed ?? false;
  int get stars => [1, 2, 3].where(passed).length;

  /// Highest level passed, or 0.
  int get masteredLevel => [3, 2, 1].firstWhere(passed, orElse: () => 0);

  /// The level we suggest practising next. The placement test asks at
  /// level 2, so a technique placed there starts at level 2.
  int get suggestedLevel {
    for (final l in [1, 2, 3]) {
      if (l == 1 && placed) continue;
      if (!passed(l)) return l;
    }
    return 3;
  }

  /// The level the user can already handle, for reviews and timed drills.
  int get workingLevel => max(masteredLevel, placed ? 2 : 1);

  bool get practiced => answered > 0;
  double get accuracy => answered == 0 ? 0 : correct / answered;
  int get avgMs => correct == 0 ? 0 : correctMs ~/ correct;

  Map<String, dynamic> toJson() => {
        'box': box,
        'next': nextReview,
        'promo': lastPromotion,
        'last': lastPracticed,
        'n': answered,
        'ok': correct,
        'ms': correctMs,
        if (placed) 'placed': true,
        'best': {for (final e in best.entries) '${e.key}': e.value.toJson()},
      };
}

class HistoryEntry {
  const HistoryEntry({
    required this.at,
    required this.mode,
    required this.total,
    required this.correct,
    required this.avgMs,
    this.techniqueId,
    this.level,
    this.sprintKey,
  });

  factory HistoryEntry.fromJson(Map<String, dynamic> j) => HistoryEntry(
        at: DateTime.parse(j['at'] as String),
        mode: SessionMode.values.byName(j['mode'] as String),
        total: j['n'] as int,
        correct: j['ok'] as int,
        avgMs: j['ms'] as int,
        techniqueId: j['t'] as String?,
        level: j['l'] as int?,
        sprintKey: j['s'] as String?,
      );

  final DateTime at;
  final SessionMode mode;
  final int total;
  final int correct;
  final int avgMs;
  final String? techniqueId;
  final int? level;
  final String? sprintKey;

  Map<String, dynamic> toJson() => {
        'at': at.toIso8601String(),
        'mode': mode.name,
        'n': total,
        'ok': correct,
        'ms': avgMs,
        't': techniqueId,
        'l': level,
        's': sprintKey,
      };
}

class AppState extends ChangeNotifier {
  AppState(this._prefs, {DateTime Function()? clock, this.reminders}) : _clock = clock ?? DateTime.now {
    _load();
  }

  static Future<AppState> load() async => AppState(await SharedPreferences.getInstance());

  final SharedPreferences _prefs;
  final DateTime Function() _clock;

  ThemeMode themeMode = ThemeMode.system;
  bool haptics = true;
  int dailyGoal = 20;

  /// Language chosen in the settings; null follows the device.
  Lang? language;

  /// Daily reminder, at [reminderMinutes] past midnight.
  bool remindersOn = false;
  int reminderMinutes = 19 * 60;

  /// Null where notifications are not available, as in tests.
  Reminders? reminders;
  SprintConfig lastSprint = const SprintConfig();

  /// Day the placement test was last completed, if ever.
  String? placementDay;

  final Map<String, TechniqueProgress> _progress = {};
  final List<HistoryEntry> history = [];

  /// Correct answers per day.
  final Map<String, int> dailyCorrect = {};

  /// Days with at least one finished session.
  final Set<String> activeDays = {};
  final Map<String, int> sprintBest = {};

  DateTime get now => _clock();
  String get today => dayKey(now);

  /// The language in use: the chosen one or the device's.
  Lang get lang => language ?? langForLocales(PlatformDispatcher.instance.locales);

  // ── Queries ───────────────────────────────────────────────────────────────

  TechniqueProgress progressOf(String id) => _progress[id] ?? TechniqueProgress();

  int starsFor(String id) => _progress[id]?.stars ?? 0;

  int get totalStars => allTechniques.fold(0, (s, t) => s + starsFor(t.id));

  int get todayCorrect => dailyCorrect[today] ?? 0;

  int get totalCorrect => _progress.values.fold(0, (s, p) => s + p.correct);

  int get totalAnswered => _progress.values.fold(0, (s, p) => s + p.answered);

  int get averageMs {
    final ok = totalCorrect;
    if (ok == 0) return 0;
    return _progress.values.fold<int>(0, (s, p) => s + p.correctMs) ~/ ok;
  }

  bool get hasPracticed => _progress.values.any((p) => p.practiced);

  int get currentStreak {
    var d = parseDay(today);
    if (!activeDays.contains(dayKey(d))) d = addDays(d, -1);
    var n = 0;
    while (activeDays.contains(dayKey(d))) {
      n++;
      d = addDays(d, -1);
    }
    return n;
  }

  int get bestStreak {
    final days = activeDays.toList()..sort();
    var best = 0, run = 0;
    DateTime? prev;
    for (final k in days) {
      final d = parseDay(k);
      run = prev != null && dayKey(addDays(prev, 1)) == k ? run + 1 : 1;
      best = max(best, run);
      prev = d;
    }
    return best;
  }

  /// Techniques whose review date has arrived, most overdue first.
  List<Technique> get dueTechniques {
    final t = today;
    final due = allTechniques.where((x) {
      final p = _progress[x.id];
      return p != null && p.box > 0 && p.nextReview != null && p.nextReview!.compareTo(t) <= 0;
    }).toList()
      ..sort((a, b) => _progress[a.id]!.nextReview!.compareTo(_progress[b.id]!.nextReview!));
    return due;
  }

  List<Technique> get practicedTechniques =>
      allTechniques.where((t) => _progress[t.id]?.practiced ?? false).toList();

  /// Days until the next review, or null if the technique has no schedule.
  int? daysUntilReview(String id) {
    final p = _progress[id];
    if (p == null || p.nextReview == null || p.box == 0) return null;
    return daysBetween(parseDay(today), parseDay(p.nextReview!)).clamp(0, 999);
  }

  bool get placementDone => placementDay != null;

  /// First technique without stars that the placement test did not cover;
  /// then the first one not fully mastered.
  Technique? get nextLesson {
    for (final t in allTechniques) {
      if (starsFor(t.id) == 0 && !progressOf(t.id).placed) return t;
    }
    for (final t in allTechniques) {
      if (starsFor(t.id) < 3) return t;
    }
    return null;
  }

  int? sprintRecord(SprintConfig c) => sprintBest[c.key];

  /// The techniques of a technique drill, each at the level the user handles.
  /// With nothing practised yet, the drill uses the first module.
  List<(Technique, int)> sprintTechniques(SprintConfig c) {
    final practiced = practicedTechniques;
    final list = c.source == kPracticedSource
        ? (practiced.isEmpty ? modules.first.techniques : practiced)
        : (maybeModule(c.source) ?? modules.first).techniques;
    return [for (final t in list) (t, progressOf(t.id).workingLevel)];
  }

  List<HistoryEntry> sprintHistory(String key) =>
      history.where((h) => h.mode == SessionMode.sprint && h.sprintKey == key).toList();

  // ── Sessions ──────────────────────────────────────────────────────────────

  List<Problem> buildReview(Random r, {int count = kReviewLength}) {
    final pool = <Technique>[...dueTechniques.take(4)];
    if (pool.length < 3) {
      final extra = practicedTechniques.where((t) => !pool.contains(t)).toList()
        ..sort((a, b) {
          final pa = _progress[a.id]!, pb = _progress[b.id]!;
          final byBox = pa.box.compareTo(pb.box);
          return byBox != 0 ? byBox : pa.accuracy.compareTo(pb.accuracy);
        });
      pool.addAll(extra.take(3 - pool.length));
    }
    return buildMixedSession(r, [
      for (final t in pool) (t, progressOf(t.id).workingLevel),
    ], count);
  }

  RecordOutcome recordSession(SessionResult r) {
    final day = today;
    activeDays.add(day);
    if (r.correct > 0) dailyCorrect[day] = (dailyCorrect[day] ?? 0) + r.correct;

    var outcome = const RecordOutcome();
    if (r.mode == SessionMode.sprint) {
      final key = r.sprint!.key;
      final previous = sprintBest[key];
      if (r.correct > (previous ?? 0)) sprintBest[key] = r.correct;
      lastSprint = r.sprint!;
      outcome = RecordOutcome(previousBest: previous);
    } else {
      final byTechnique = <String, List<Attempt>>{};
      for (final a in r.attempts) {
        byTechnique.putIfAbsent(a.problem.techniqueId, () => []).add(a);
      }
      final before = r.techniqueId == null ? 0 : starsFor(r.techniqueId!);
      for (final e in byTechnique.entries) {
        final p = _progress.putIfAbsent(e.key, TechniqueProgress.new);
        final ok = e.value.where((a) => a.correct);
        p
          ..answered += e.value.length
          ..correct += ok.length
          ..correctMs += ok.fold<int>(0, (s, a) => s + a.ms)
          ..lastPracticed = day;
        _schedule(p, e.value.where((a) => a.clean).length / e.value.length);
      }
      var firstPass = false;
      if (r.mode == SessionMode.lesson && r.techniqueId != null && r.level != null) {
        final p = _progress.putIfAbsent(r.techniqueId!, TechniqueProgress.new);
        final candidate = LevelBest(accuracy: r.accuracy, avgMs: r.avgMs, day: day);
        final prev = p.best[r.level!];
        firstPass = candidate.passed && !(prev?.passed ?? false);
        if (prev == null || candidate.betterThan(prev)) p.best[r.level!] = candidate;
      }
      outcome = RecordOutcome(
        previousStars: before,
        stars: r.techniqueId == null ? 0 : starsFor(r.techniqueId!),
        firstPass: firstPass,
      );
    }

    history.add(HistoryEntry(
      at: now,
      mode: r.mode,
      total: r.total,
      correct: r.correct,
      avgMs: r.avgMs,
      techniqueId: r.techniqueId,
      level: r.level,
      sprintKey: r.sprint?.key,
    ));
    if (history.length > 500) history.removeRange(0, history.length - 500);
    _save();
    notifyListeners();
    unawaited(syncReminders());
    return outcome;
  }

  /// Applies the placement test. Each technique in [knownMs] (with the time
  /// of its correct answer) skips its lesson and enters the review schedule
  /// two days out; techniques that were missed are left untouched.
  void recordPlacement(Map<String, int> knownMs) {
    final day = today;
    placementDay = day;
    for (final e in knownMs.entries) {
      final p = _progress.putIfAbsent(e.key, TechniqueProgress.new)
        ..placed = true
        ..answered += 1
        ..correct += 1
        ..correctMs += e.value
        ..lastPracticed = day;
      if (p.box < 2) {
        p.box = 2;
        p.nextReview = dayKey(addDays(parseDay(day), reviewIntervals[2]));
      }
    }
    if (knownMs.isNotEmpty) {
      activeDays.add(day);
      dailyCorrect[day] = (dailyCorrect[day] ?? 0) + knownMs.length;
    }
    _save();
    notifyListeners();
    unawaited(syncReminders());
  }

  /// Leitner scheduling: a good session moves the technique to the next box
  /// (at most once per day), a poor one sends it back to the first.
  void _schedule(TechniqueProgress p, double accuracy) {
    final day = today;
    if (accuracy >= kPassAccuracy) {
      if (p.lastPromotion != day) {
        p.box = min(p.box + 1, reviewIntervals.length - 1);
        p.lastPromotion = day;
      } else if (p.box == 0) {
        p.box = 1;
      }
    } else if (accuracy < 0.5) {
      p.box = 1;
    } else {
      p.box = max(p.box, 1);
    }
    p.nextReview = dayKey(addDays(parseDay(day), reviewIntervals[p.box]));
  }

  // ── Settings ──────────────────────────────────────────────────────────────

  void setThemeMode(ThemeMode mode) {
    themeMode = mode;
    _save();
    notifyListeners();
  }

  void setHaptics(bool value) {
    haptics = value;
    _save();
    notifyListeners();
  }

  void setDailyGoal(int value) {
    dailyGoal = value;
    _save();
    notifyListeners();
  }

  void setLanguage(Lang? value) {
    language = value;
    _save();
    notifyListeners();
    unawaited(syncReminders());
  }

  /// Turns the daily reminder on or off. Returns false when the system does
  /// not allow notifications, in which case the reminder stays off.
  Future<bool> setRemindersOn(bool value) async {
    if (value && !(await reminders?.requestPermission() ?? false)) return false;
    remindersOn = value;
    _save();
    notifyListeners();
    await syncReminders();
    return true;
  }

  void setReminderMinutes(int value) {
    reminderMinutes = value;
    _save();
    notifyListeners();
    unawaited(syncReminders());
  }

  /// Connects the notification service once it is ready.
  void attachReminders(Reminders? value) {
    reminders = value;
    unawaited(syncReminders());
  }

  /// Schedules the coming reminders again, so a day with practice is skipped
  /// and the texts follow the current language.
  Future<void> syncReminders() async {
    final r = reminders;
    if (r == null) return;
    try {
      if (!remindersOn) {
        await r.cancelAll();
        return;
      }
      final times = planReminders(
        now: now,
        minutes: reminderMinutes,
        practicedToday: activeDays.contains(today),
      );
      await r.replace(times, lookupAppLocalizations(Locale(lang.name)));
    } catch (e) {
      debugPrint('Velox: could not schedule reminders ($e)');
    }
  }

  void setLastSprint(SprintConfig config) {
    lastSprint = config;
    _save();
    notifyListeners();
  }

  Future<void> resetProgress() async {
    _progress.clear();
    history.clear();
    dailyCorrect.clear();
    activeDays.clear();
    sprintBest.clear();
    placementDay = null;
    _save();
    notifyListeners();
    await syncReminders();
  }

  void tap() {
    if (haptics) HapticFeedback.selectionClick();
  }

  void success() {
    if (haptics) HapticFeedback.lightImpact();
  }

  void failure() {
    if (haptics) HapticFeedback.mediumImpact();
  }

  // ── Persistence ───────────────────────────────────────────────────────────

  void _load() {
    final raw = _prefs.getString(_storageKey);
    if (raw == null) return;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      themeMode = ThemeMode.values.byName(j['theme'] as String? ?? 'system');
      haptics = j['haptics'] as bool? ?? true;
      dailyGoal = j['goal'] as int? ?? 20;
      language = Lang.values.where((l) => l.name == j['lang']).firstOrNull;
      remindersOn = j['remind'] as bool? ?? false;
      placementDay = j['placement'] as String?;
      reminderMinutes = j['remindAt'] as int? ?? 19 * 60;
      final sprint = SprintConfig.fromKey(j['sprint'] as String? ?? '');
      if (sprint != null) lastSprint = sprint;
      for (final e in (j['progress'] as Map<String, dynamic>? ?? const {}).entries) {
        if (maybeTechnique(e.key) == null) continue;
        _progress[e.key] = TechniqueProgress.fromJson(e.value as Map<String, dynamic>);
      }
      history.addAll([
        for (final h in j['history'] as List<dynamic>? ?? const [])
          HistoryEntry.fromJson(h as Map<String, dynamic>),
      ]);
      dailyCorrect.addAll((j['daily'] as Map<String, dynamic>? ?? const {}).cast<String, int>());
      activeDays.addAll((j['days'] as List<dynamic>? ?? const []).cast<String>());
      sprintBest.addAll((j['best'] as Map<String, dynamic>? ?? const {}).cast<String, int>());
    } catch (e) {
      debugPrint('Velox: could not read saved progress ($e)');
    }
  }

  void _save() {
    final j = {
      'theme': themeMode.name,
      'haptics': haptics,
      'goal': dailyGoal,
      'lang': language?.name,
      'remind': remindersOn,
      'remindAt': reminderMinutes,
      'placement': placementDay,
      'sprint': lastSprint.key,
      'progress': {for (final e in _progress.entries) e.key: e.value.toJson()},
      'history': [for (final h in history) h.toJson()],
      'daily': dailyCorrect,
      'days': activeDays.toList()..sort(),
      'best': sprintBest,
    };
    _prefs.setString(_storageKey, jsonEncode(j));
  }
}

/// Makes [AppState] available to the widget tree.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  /// Reads the state and rebuilds the caller when it changes.
  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Reads the state without subscribing to changes, for callbacks.
  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
