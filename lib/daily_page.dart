import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'content.dart';
import 'state.dart';
import 'theme.dart';

/// Today's quote plus 5 English and 5 Hindi words, each with meaning and example.
class DailyPage extends StatefulWidget {
  final AppState s;
  const DailyPage({super.key, required this.s});

  @override
  State<DailyPage> createState() => _DailyPageState();
}

class _DailyPageState extends State<DailyPage> {
  final FlutterTts _tts = FlutterTts();

  Future<void> _speak(String lang, String text) async {
    try {
      await _tts.stop();
      await _tts.setLanguage(lang);
      await _tts.setSpeechRate(0.42);
      await _tts.speak(text);
    } catch (_) {}
  }

  @override
  void dispose() {
    try {
      _tts.stop();
    } catch (_) {}
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: ContentService.changed,
      builder: (context, _, __) {
        final d = ContentService.current();
        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              const Text('Daily boost ✨', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(color: kLilacSoft, borderRadius: BorderRadius.circular(20)),
                  child: Text("Today's theme: ${d.theme}",
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                ),
              ),
              const SizedBox(height: 16),
              SoftCard(
                color: kPinkSoft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(child: SectionLabel("Today's quote")),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () async {
                            await _speak('en-IN', d.quoteEn);
                            await _speak('hi-IN', d.quoteHi);
                          },
                          icon: const Icon(Icons.volume_up_rounded),
                        ),
                      ],
                    ),
                    Text(d.quoteEn, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Text(d.quoteHi, style: const TextStyle(fontSize: 15, color: kMuted)),
                  ],
                ),
              ),
              if (d.english.isNotEmpty) ...[
                const SizedBox(height: 22),
                const SectionLabel('5 English words'),
                const SizedBox(height: 10),
                for (final w in d.english) _card(w, english: true),
              ],
              if (d.hindi.isNotEmpty) ...[
                const SizedBox(height: 14),
                const SectionLabel('5 हिंदी शब्द'),
                const SizedBox(height: 10),
                for (final w in d.hindi) _card(w, english: false),
              ],
              const SizedBox(height: 8),
              const Text(
                'New words arrive automatically when you are online.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: kMuted),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _card(Word w, {required bool english}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SoftCard(
        color: english ? kBlueSoft : kGreenSoft,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(w.w, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                  if (!english && w.r.isNotEmpty)
                    Text(w.r, style: const TextStyle(fontSize: 12.5, color: kMuted, fontStyle: FontStyle.italic)),
                  const SizedBox(height: 6),
                  Text(w.m, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text('"${w.ex}"', style: const TextStyle(fontSize: 13.5, color: kMuted)),
                ],
              ),
            ),
            IconButton(
              onPressed: () => english
                  ? _speak('en-IN', '${w.w}. ${w.m}. For example: ${w.ex}')
                  : _speak('hi-IN', '${w.w}. ${w.ex}'),
              icon: const Icon(Icons.volume_up_rounded),
            ),
          ],
        ),
      ),
    );
  }
}
