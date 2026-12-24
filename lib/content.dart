import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';

import 'state.dart';

/// Where the app looks for fresh daily content. Edit assets/daily.json in your
/// GitHub repo and every phone picks it up (when online). No rebuild needed.
const String kRemoteContentUrl =
    'https://raw.githubusercontent.com/Tushar2674/Pookie-habit-tracker-app/main/assets/daily.json';

class Word {
  final String w; // the word
  final String r; // romanised pronunciation (Hindi only)
  final String m; // meaning
  final String ex; // example sentence
  const Word(this.w, this.r, this.m, this.ex);

  factory Word.fromJson(Map<String, dynamic> j) => Word(
        (j['w'] ?? '').toString(),
        (j['r'] ?? '').toString(),
        (j['m'] ?? '').toString(),
        (j['ex'] ?? '').toString(),
      );
}

class DailyContent {
  final String theme;
  final String quoteEn;
  final String quoteHi;
  final List<Word> english;
  final List<Word> hindi;
  const DailyContent(this.theme, this.quoteEn, this.quoteHi, this.english, this.hindi);

  factory DailyContent.fromJson(Map<String, dynamic> j) {
    final q = Map<String, dynamic>.from((j['quote'] as Map?) ?? {});
    List<Word> words(String k) => ((j[k] as List?) ?? [])
        .map((e) => Word.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    return DailyContent(
      (j['theme'] ?? 'Daily boost').toString(),
      (q['en'] ?? '').toString(),
      (q['hi'] ?? '').toString(),
      words('english'),
      words('hindi'),
    );
  }
}

const DailyContent _fallback = DailyContent(
  'Daily boost',
  'Small steps every day build a big life.',
  'छोटे-छोटे कदम रोज़ मिलकर बड़ी ज़िंदगी बनाते हैं।',
  [],
  [],
);

/// Daily quote + 5 English and 5 Hindi words.
/// Order of preference: a dated entry, else the rotating pool; the online copy
/// (cached on the phone) wins over the copy bundled inside the app.
class ContentService {
  ContentService._();

  static List<DailyContent> _pool = [];
  static Map<String, DailyContent> _days = {};

  /// Changes whenever new content has been loaded, so screens can refresh.
  static final ValueNotifier<int> changed = ValueNotifier<int>(0);

  static bool _parse(String raw) {
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      final pool = ((m['pool'] as List?) ?? [])
          .map((e) => DailyContent.fromJson(Map<String, dynamic>.from(e as Map)))
          .where((c) => c.quoteEn.isNotEmpty)
          .toList();
      final days = <String, DailyContent>{};
      (m['days'] as Map?)?.forEach((k, v) {
        days[k as String] = DailyContent.fromJson(Map<String, dynamic>.from(v as Map));
      });
      if (pool.isEmpty && days.isEmpty) return false;
      _pool = pool;
      _days = days;
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Loads the bundled file, then the last online copy saved on the phone.
  static Future<void> load() async {
    try {
      _parse(await rootBundle.loadString('assets/daily.json'));
    } catch (_) {}
    try {
      final p = await SharedPreferences.getInstance();
      final cached = p.getString('remote_daily');
      if (cached != null) _parse(cached);
    } catch (_) {}
    changed.value++;
  }

  /// Quietly downloads the newest content. Any failure just keeps what we have.
  static Future<void> refreshOnline() async {
    try {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
      final req = await client.getUrl(Uri.parse(kRemoteContentUrl));
      final res = await req.close().timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) {
        client.close();
        return;
      }
      final body = await res.transform(utf8.decoder).join().timeout(const Duration(seconds: 10));
      client.close();
      if (_parse(body)) {
        final p = await SharedPreferences.getInstance();
        await p.setString('remote_daily', body);
        changed.value++;
      }
    } catch (_) {}
  }

  static DailyContent current() {
    final now = today();
    final exact = _days[dateKey(now)];
    if (exact != null) return exact;
    if (_pool.isEmpty) return _fallback;
    final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays;
    return _pool[dayOfYear % _pool.length];
  }
}

/// [english quote, hindi quote] for today.
List<String> todaysQuote() {
  final d = ContentService.current();
  return [d.quoteEn, d.quoteHi];
}
