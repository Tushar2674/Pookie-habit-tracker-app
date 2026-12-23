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
  String name = 'Tushar';
  int waterGoal = 8; // glasses
  int stepGoal = 10000;
  double sleepGoalHours = 8;
  int bedMin = 23 * 60;
  int wakeMin = 6 * 60;

  final Map<String, int> water = {};
  final Map<String, int> steps = {};
  final Map<String, SleepEntry> sleep = {};

  SharedPreferences? _prefs;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    _prefs = p;
    final raw = p.getString('data');
    if (raw != null) {
      try {
        final m = jsonDecode(raw) as Map<String, dynamic>;
        name = (m['name'] as String?) ?? name;
        waterGoal = (m['waterGoal'] as num?)?.toInt() ?? waterGoal;
        stepGoal = (m['stepGoal'] as num?)?.toInt() ?? stepGoal;
        sleepGoalHours = (m['sleepGoal'] as num?)?.toDouble() ?? sleepGoalHours;
        bedMin = (m['bedMin'] as num?)?.toInt() ?? bedMin;
        wakeMin = (m['wakeMin'] as num?)?.toInt() ?? wakeMin;
        (m['water'] as Map?)?.forEach((k, v) => water[k as String] = (v as num).toInt());
        (m['steps'] as Map?)?.forEach((k, v) => steps[k as String] = (v as num).toInt());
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
        'bedMin': bedMin,
        'wakeMin': wakeMin,
        'water': water,
        'steps': steps,
        'sleep': sleep.map((k, v) => MapEntry(k, v.toJson())),
      }),
    );
  }

  // ---- changes ----
  void addWater(int delta) {
    final k = dateKey(today());
    final next = (water[k] ?? 0) + delta;
    water[k] = next < 0 ? 0 : next;
    _save();
    notifyListeners();
  }

  void setSleep(String key, SleepEntry e) {
    sleep[key] = e;
    bedMin = e.bedMin;
    wakeMin = e.wakeMin;
    _save();
    notifyListeners();
  }

  void setSteps(String key, int count) {
    steps[key] = count;
    _save();
    notifyListeners();
  }

  void updateSettings({String? name, int? waterGoal, int? stepGoal, double? sleepGoalHours}) {
    if (name != null && name.trim().isNotEmpty) this.name = name.trim();
    if (waterGoal != null) this.waterGoal = waterGoal;
    if (stepGoal != null) this.stepGoal = stepGoal;
    if (sleepGoalHours != null) this.sleepGoalHours = sleepGoalHours;
    _save();
    notifyListeners();
  }

  // ---- progress ----
  double waterP(String k) => ((water[k] ?? 0) / waterGoal).clamp(0.0, 1.0);

  double sleepP(String k) {
    final e = sleep[k];
    if (e == null) return 0;
    return (e.minutes / 60 / sleepGoalHours).clamp(0.0, 1.0);
  }

  double stepsP(String k) => ((steps[k] ?? 0) / stepGoal).clamp(0.0, 1.0);

  /// Goals reached for a day, 0..100 (average of water, sleep and steps).
  int percent(String k) => ((waterP(k) + sleepP(k) + stepsP(k)) / 3 * 100).round();

  bool active(String k) => (water[k] ?? 0) > 0 || sleep.containsKey(k) || (steps[k] ?? 0) > 0;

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

  Set<String> get _activeKeys => {
        ...water.keys.where((k) => (water[k] ?? 0) > 0),
        ...sleep.keys,
        ...steps.keys.where((k) => (steps[k] ?? 0) > 0),
      };

  int get totalActiveDays => _activeKeys.length;

  int get bestStreak {
    final keys = _activeKeys;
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
