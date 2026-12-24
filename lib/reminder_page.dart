import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'state.dart';
import 'theme.dart';

/// Shown when you tap a water or bedtime reminder. Speaks the reminder aloud.
class ReminderPage extends StatefulWidget {
  final AppState s;
  final bool water; // false = bedtime
  const ReminderPage({super.key, required this.s, required this.water});

  @override
  State<ReminderPage> createState() => _ReminderPageState();
}

class _ReminderPageState extends State<ReminderPage> {
  final FlutterTts _tts = FlutterTts();

  String get _message => widget.water
      ? 'Hey ${widget.s.name}, water time! Drink a glass of water and stay fresh.'
      : 'Hey ${widget.s.name}, it is almost bedtime. Put your phone away and wind down. Good sleep makes tomorrow better.';

  @override
  void initState() {
    super.initState();
    _speak();
  }

  Future<void> _speak() async {
    try {
      await _tts.setLanguage('en-IN');
      await _tts.setSpeechRate(0.45);
      await _tts.speak(_message);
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
    final water = widget.water;
    return Scaffold(
      backgroundColor: water ? kBlueSoft : kLilacSoft,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Text(water ? '💧' : '🌙', style: const TextStyle(fontSize: 96)),
              const SizedBox(height: 16),
              Text(
                water ? 'Water time, ${widget.s.name}!' : 'Wind-down time, ${widget.s.name}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 10),
              Text(
                water
                    ? 'Drink a glass of water, then log it.'
                    : 'Screens away, lights low. Sleep well tonight.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: kMuted, fontSize: 16),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  onPressed: () {
                    if (water) widget.s.addWater(1);
                    Navigator.of(context).pop();
                  },
                  child: Text(water ? 'I drank a glass 💧' : 'Okay, winding down 🌙'),
                ),
              ),
              if (water)
                TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Later')),
            ],
          ),
        ),
      ),
    );
  }
}
