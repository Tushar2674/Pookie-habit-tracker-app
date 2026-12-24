import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime today() {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day);
}

DateTime addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

String fmtTime(int m) {
  final h = m ~/ 60;
  final mm = m % 60;
  final ap = h >= 12 ? 'PM' : 'AM';
  final h12 = h % 12 == 0 ? 12 : h % 12;
  return '$h12:${mm.toString().padLeft(2, '0')} $ap';
}

String fmtDur(int minutes) => '${minutes ~/ 60}h ${minutes % 60}m';

class SleepEntry {
  final int bedMin;
  final int wakeMin;
  final int quality; // 1..5

  const SleepEntry(this.bedMin, this.wakeMin, this.quality);

  int get minutes => (wakeMin - bedMin) % 1440;

  Map<String, dynamic> toJson() => {'b': bedMin, 'w': wakeMin, 'q': quality};

  factory SleepEntry.fromJson(Map<String, dynamic> j) =>
      SleepEntry((j['b'] as num).toInt(), (j['w'] as num).toInt(), (j['q'] as num).toInt());
}

/// All app data lives on the phone (SharedPreferences, one JSON blob).
class AppState extends ChangeNotifier {
  // profile + goals
  String name = 'Tushar';
  int waterGoal = 8; // glasses
  int stepGoal = 10000;
  double sleepGoalHours = 8;
  int eyeGoal = 4; // eye breaks per day
  int bedMin = 23 * 60;
  int wakeMin = 6 * 60;

  // wake-up alarm
  bool alarmOn = false;
  int alarmMin = 6 * 60;

  // reminders
  bool waterOn = true;
  int waterStart = 9 * 60;
  int waterEnd = 21 * 60;
  int waterEvery = 120;

  bool eyeOn = true;
  int eyeStart = 10 * 60;
  int eyeEnd = 18 * 60;
  int eyeEvery = 60;
  bool voiceGuide = true;

  bool bedOn = true;
  int bedLead = 30; // minutes before bedtime

  bool stepsOn = true;
  bool askedPerms = false;

  // step counter bookkeeping
  int stepsLastTotal = -1;
  String stepsLastDate = '';

  // logs
  final Map<String, int> water = {};
  final Map<String, int> steps = {};
  final Map<String, int> eyeBreaks = {};
  final Map<String, SleepEntry> sleep = {};
  final Map<String, int> mood = {}; // 1..5
  final Map<String, String> gratitude = {};

  SharedPreferences? _prefs;
  Timer? _saveTimer;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    _prefs = p;
    final raw = p.getString('data');
    if (raw != null) {
      try {
        final m = jsonDecode(raw) as Map<String, dynamic>;
        int i(String k, int d) => (m[k] as num?)?.toInt() ?? d;
        bool b(String k, bool d) => (m[k] as bool?) ?? d;
        name = (m['name'] as String?) ?? name;
        waterGoal = i('waterGoal', waterGoal);
        stepGoal = i('stepGoal', stepGoal);
        sleepGoalHours = (m['sleepGoal'] as num?)?.toDouble() ?? sleepGoalHours;
        eyeGoal = i('eyeGoal', eyeGoal);
        bedMin = i('bedMin', bedMin);
        wakeMin = i('wakeMin', wakeMin);
        alarmOn = b('alarmOn', alarmOn);
        alarmMin = i('alarmMin', alarmMin);
        waterOn = b('waterOn', waterOn);
        waterStart = i('waterStart', waterStart);
        waterEnd = i('waterEnd', waterEnd);
        waterEvery = i('waterEvery', waterEvery);
        eyeOn = b('eyeOn', eyeOn);
        eyeStart = i('eyeStart', eyeStart);
        eyeEnd = i('eyeEnd', eyeEnd);
        eyeEvery = i('eyeEvery', eyeEvery);
        voiceGuide = b('voiceGuide', voiceGuide);
        bedOn = b('bedOn', bedOn);
        bedLead = i('bedLead', bedLead);
        stepsOn = b('stepsOn', stepsOn);
        askedPerms = b('askedPerms', askedPerms);
        stepsLastTotal = i('stepsLastTotal', stepsLastTotal);
        stepsLastDate = (m['stepsLastDate'] as String?) ?? stepsLastDate;
        (m['water'] as Map?)?.forEach((k, v) => water[k as String] = (v as num).toInt());
        (m['steps'] as Map?)?.forEach((k, v) => steps[k as String] = (v as num).toInt());
        (m['eyeBreaks'] as Map?)?.forEach((k, v) => eyeBreaks[k as String] = (v as num).toInt());
        (m['mood'] as Map?)?.forEach((k, v) => mood[k as String] = (v as num).toInt());
        (m['gratitude'] as Map?)?.forEach((k, v) => gratitude[k as String] = v.toString());
        (m['sleep'] as Map?)?.forEach(
            (k, v) => sleep[k as String] = SleepEntry.fromJson(Map<String, dynamic>.from(v as Map)));
      } catch (_) {
        // corrupted data: start fresh rather than crash
      }
    }
    notifyListeners();
  }

  Future<void> _save() async {
    final p = _prefs ?? await SharedPreferences.getInstance();
    _prefs = p;
    await p.setString(
      'data',
      jsonEncode({
        'name': name,
        'waterGoal': waterGoal,
        'stepGoal': stepGoal,
        'sleepGoal': sleepGoalHours,
        'eyeGoal': eyeGoal,
        'bedMin': bedMin,
        'wakeMin': wakeMin,
        'alarmOn': alarmOn,
        'alarmMin': alarmMin,
        'waterOn': waterOn,
        'waterStart': waterStart,
        'waterEnd': waterEnd,
        'waterEvery': waterEvery,
        'eyeOn': eyeOn,
        'eyeStart': eyeStart,
        'eyeEnd': eyeEnd,
        'eyeEvery': eyeEvery,
        'voiceGuide': voiceGuide,
        'bedOn': bedOn,
        'bedLead': bedLead,
        'stepsOn': stepsOn,
        'askedPerms': askedPerms,
        'stepsLastTotal': stepsLastTotal,
        'stepsLastDate': stepsLastDate,
        'water': water,
        'steps': steps,
        'eyeBreaks': eyeBreaks,
        'mood': mood,
        'gratitude': gratitude,
        'sleep': sleep.map((k, v) => MapEntry(k, v.toJson())),
      }),
    );
  }

  /// Run any change, then save and refresh the UI.
  void change(VoidCallback f) {
    f();
    _save();
    notifyListeners();
  }

  // ---- changes ----
  void addWater(int delta) {
    final k = dateKey(today());
    final next = (water[k] ?? 0) + delta;
    change(() => water[k] = next < 0 ? 0 : next);
  }

  void addEyeBreak() {
    final k = dateKey(today());
    change(() => eyeBreaks[k] = (eyeBreaks[k] ?? 0) + 1);
  }

  void setMood(int value) {
    final k = dateKey(today());
    change(() => mood[k] = value);
  }

  void setGratitude(String text) {
    final k = dateKey(today());
    change(() {
      if (text.trim().isEmpty) {
        gratitude.remove(k);
      } else {
        gratitude[k] = text;
      }
    });
  }

  void setSleep(String key, SleepEntry e) {
    change(() {
      sleep[key] = e;
      bedMin = e.bedMin;
      wakeMin = e.wakeMin;
    });
  }

  void updateSettings({String? name, int? waterGoal, int? stepGoal, double? sleepGoalHours}) {
    change(() {
      if (name != null && name.trim().isNotEmpty) this.name = name.trim();
      if (waterGoal != null) this.waterGoal = waterGoal;
      if (stepGoal != null) this.stepGoal = stepGoal;
      if (sleepGoalHours != null) this.sleepGoalHours = sleepGoalHours;
    });
  }

  /// Called with the phone's total step count since boot.
  /// Steps are added to today from the first reading of the day onward.
  void onStepTotal(int total) {
    final k = dateKey(today());
    if (stepsLastTotal < 0 || stepsLastDate != k) {
      stepsLastTotal = total;
      stepsLastDate = k;
      steps.putIfAbsent(k, () => 0);
    } else {
      var d = total - stepsLastTotal;
      if (d < 0) d = total; // phone was restarted
      if (d > 0) steps[k] = (steps[k] ?? 0) + d;
      stepsLastTotal = total;
    }
    notifyListeners();
    // save at most every few seconds while walking
    _saveTimer ??= Timer(const Duration(seconds: 5), () {
      _saveTimer = null;
      _save();
    });
  }

  // ---- progress ----
  double waterP(String k) => ((water[k] ?? 0) / waterGoal).clamp(0.0, 1.0);

  double sleepP(String k) {
    final e = sleep[k];
    if (e == null) return 0;
    return (e.minutes / 60 / sleepGoalHours).clamp(0.0, 1.0);
  }

  double stepsP(String k) => ((steps[k] ?? 0) / stepGoal).clamp(0.0, 1.0);

  double eyeP(String k) => ((eyeBreaks[k] ?? 0) / eyeGoal).clamp(0.0, 1.0);

  /// Goals reached for a day, 0..100 (average of water, sleep, steps and eye breaks).
  int percent(String k) => ((waterP(k) + sleepP(k) + stepsP(k) + eyeP(k)) / 4 * 100).round();

  bool active(String k) =>
      (water[k] ?? 0) > 0 ||
      sleep.containsKey(k) ||
      (steps[k] ?? 0) > 0 ||
      (eyeBreaks[k] ?? 0) > 0 ||
      mood.containsKey(k);

  int get streak {
    var d = today();
    if (!active(dateKey(d))) d = addDays(d, -1);
    var c = 0;
    while (active(dateKey(d))) {
      c++;
      d = addDays(d, -1);
    }
    return c;
  }

  Set<String> get activeKeys => {
        ...water.keys.where((k) => (water[k] ?? 0) > 0),
        ...sleep.keys,
        ...steps.keys.where((k) => (steps[k] ?? 0) > 0),
        ...eyeBreaks.keys.where((k) => (eyeBreaks[k] ?? 0) > 0),
        ...mood.keys,
      };

  int get totalActiveDays => activeKeys.length;

  int get bestStreak {
    final keys = activeKeys;
    if (keys.isEmpty) return 0;
    final sorted = keys.toList()..sort();
    var d = DateTime.parse(sorted.first);
    final end = today();
    var best = 0;
    var run = 0;
    while (!d.isAfter(end)) {
      if (keys.contains(dateKey(d))) {
        run++;
        if (run > best) best = run;
      } else {
        run = 0;
      }
      d = addDays(d, 1);
    }
    return best;
  }
}
