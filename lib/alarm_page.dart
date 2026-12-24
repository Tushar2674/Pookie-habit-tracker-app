import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'content.dart';
import 'notifier.dart';
import 'state.dart';
import 'theme.dart';

/// Full-screen wake-up alarm. Speaks the greeting and the quote, then repeats
/// until you press "I'm awake" or snooze.
class AlarmPage extends StatefulWidget {
  final AppState s;
  final bool test;
  const AlarmPage({super.key, required this.s, this.test = false});

  @override
  State<AlarmPage> createState() => _AlarmPageState();
}

class _AlarmPageState extends State<AlarmPage> {
  final FlutterTts _tts = FlutterTts();
  bool _stopped = false;
  Timer? _clock;
  late DateTime _now;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _clock = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
    if (!widget.test) {
      // silence the ringing notification and put tomorrow's alarm back
      Notifier.dismissWake(widget.s);
    }
    _speakLoop();
  }

  Future<bool> _hindiOk() async {
    try {
      final r = await _tts.isLanguageAvailable('hi-IN');
      return r == true || r == 1;
    } catch (_) {
      return false;
    }
  }

  Future<void> _say(String lang, String text) async {
    if (_stopped || !mounted) return;
    try {
      await _tts.setLanguage(lang);
      await _tts.speak(text);
    } catch (_) {}
  }

  Future<void> _speakLoop() async {
    try {
      await _tts.awaitSpeakCompletion(true);
      await _tts.setSpeechRate(0.45);
      await _tts.setPitch(1.05);
      await _tts.setVolume(1.0);
    } catch (_) {}
    final hindi = await _hindiOk();
    final name = widget.s.name;
    final q = todaysQuote();

    for (var round = 0; round < 12 && !_stopped && mounted; round++) {
      await _say(
        'en-IN',
        'Hey $name, good morning! This is your time to wake up. '
        'So come on, let us start working for today. Here is your quote for today.',
      );
      await _say('en-IN', q[0]);
      if (hindi) await _say('hi-IN', q[1]);
      // short pause before repeating
      for (var i = 0; i < 12 && !_stopped && mounted; i++) {
        await Future<void>.delayed(const Duration(seconds: 1));
      }
    }
  }

  Future<void> _stop() async {
    _stopped = true;
    try {
      await _tts.stop();
    } catch (_) {}
  }

  Future<void> _awake() async {
    await _stop();
    if (!widget.test) await Notifier.cancelSnooze();
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _snooze() async {
    await _stop();
    if (!widget.test) await Notifier.snooze(widget.s);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _stopped = true;
    _clock?.cancel();
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = todaysQuote();
    final minutes = _now.hour * 60 + _now.minute;

    return Scaffold(
      backgroundColor: kPinkSoft,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          child: Column(
            children: [
              if (widget.test)
                const Align(
                  alignment: Alignment.centerRight,
                  child: Text('Test mode', style: TextStyle(color: kMuted, fontWeight: FontWeight.w700)),
                ),
              const Spacer(),
              const Text('☀️', style: TextStyle(fontSize: 84)),
              const SizedBox(height: 8),
              Text(fmtTime(minutes), style: const TextStyle(fontSize: 46, fontWeight: FontWeight.w900)),
              const SizedBox(height: 6),
              Text('Good morning, ${widget.s.name}!',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              const Text("Come on, let's start today 💪", style: TextStyle(color: kMuted)),
              const SizedBox(height: 24),
              SoftCard(
                child: Column(
                  children: [
                    Text(q[0],
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 10),
                    Text(q[1],
                        textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, color: kMuted)),
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 60,
                child: FilledButton(
                  onPressed: _awake,
                  child: const Text("I'm awake ☀️", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: _snooze,
                  child: const Text('Snooze 5 minutes'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
