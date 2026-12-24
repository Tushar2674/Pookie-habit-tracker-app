import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'state.dart';
import 'theme.dart';

class _EyeStep {
  final String emoji;
  final String title;
  final String text;
  final int secs;
  const _EyeStep(this.emoji, this.title, this.text, this.secs);
}

// About 2.5 minutes in total.
const _steps = <_EyeStep>[
  _EyeStep('🪟', 'Look far away', 'Look at something about 20 feet (6 metres) away. Relax your face.', 20),
  _EyeStep('😌', 'Slow blinks', 'Blink slowly and gently, about 10 times.', 15),
  _EyeStep('🔄', 'Roll clockwise', 'Roll your eyes in a big, slow circle, clockwise.', 20),
  _EyeStep('🔁', 'Roll anti-clockwise', 'Now the other way, slow and smooth.', 20),
  _EyeStep('👆', 'Near and far', 'Hold a finger near your nose and focus on it. Then focus on something far. Repeat.', 30),
  _EyeStep('🙌', 'Palming', 'Rub your palms warm and cup them over your closed eyes. Breathe slowly.', 30),
  _EyeStep('🌿', 'Rest', 'Keep your eyes gently closed and let them relax.', 15),
];

class EyePage extends StatefulWidget {
  final AppState s;
  const EyePage({super.key, required this.s});

  @override
  State<EyePage> createState() => _EyePageState();
}

class _EyePageState extends State<EyePage> {
  final FlutterTts _tts = FlutterTts();
  Timer? _timer;
  int _i = 0;
  int _left = 0;
  int _tick = 0;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _begin(0, intro: true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _done) return;
      setState(() {
        _tick++;
        _left--;
        if (_left <= 0) _next();
      });
    });
  }

  void _say(String text) {
    if (!widget.s.voiceGuide) return;
    try {
      _tts.stop();
      _tts.setLanguage('en-IN');
      _tts.setSpeechRate(0.45);
      _tts.speak(text);
    } catch (_) {}
  }

  void _begin(int i, {bool intro = false}) {
    _i = i;
    _left = _steps[i].secs;
    final st = _steps[i];
    _say(intro
        ? "Hey ${widget.s.name}, let's rest your eyes. ${st.title}. ${st.text}"
        : '${st.title}. ${st.text}');
  }

  void _next() {
    if (_i >= _steps.length - 1) {
      _finish();
    } else {
      _begin(_i + 1);
    }
  }

  void _finish() {
    _done = true;
    _timer?.cancel();
    widget.s.addEyeBreak();
    _say('Well done ${widget.s.name}. Your eyes feel fresh.');
  }

  @override
  void dispose() {
    _timer?.cancel();
    try {
      _tts.stop();
    } catch (_) {}
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBlueSoft,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _done ? _doneView() : _stepView(),
        ),
      ),
    );
  }

  Widget _doneView() {
    final n = widget.s.eyeBreaks[dateKey(today())] ?? 0;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text('🎉', style: TextStyle(fontSize: 80)),
        const SizedBox(height: 12),
        const Text('Eye break done!', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
        const SizedBox(height: 6),
        Text('Eye breaks today: $n / ${widget.s.eyeGoal}', style: const TextStyle(color: kMuted)),
        const SizedBox(height: 28),
        SizedBox(
          width: double.infinity,
          height: 54,
          child: FilledButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Back to work')),
        ),
      ],
    );
  }

  Widget _stepView() {
    final st = _steps[_i];
    return Column(
      children: [
        Row(
          children: [
            IconButton(onPressed: () => Navigator.of(context).pop(), icon: const Icon(Icons.close_rounded)),
            const Spacer(),
            Text('Step ${_i + 1} of ${_steps.length}', style: const TextStyle(color: kMuted, fontWeight: FontWeight.w700)),
            const SizedBox(width: 12),
          ],
        ),
        const Spacer(),
        AnimatedScale(
          scale: _tick.isEven ? 1.0 : 1.12,
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeInOut,
          child: Text(st.emoji, style: const TextStyle(fontSize: 96)),
        ),
        const SizedBox(height: 18),
        Text(st.title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        Text(st.text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, color: kMuted)),
        const SizedBox(height: 28),
        SizedBox(
          width: 120,
          height: 120,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 120,
                height: 120,
                child: CircularProgressIndicator(
                  value: _left / st.secs,
                  strokeWidth: 10,
                  color: kBlue,
                  backgroundColor: Colors.white,
                ),
              ),
              Text('$_left', style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w900)),
            ],
          ),
        ),
        const Spacer(),
        TextButton(
          onPressed: () => setState(_next),
          child: const Text('Skip this step'),
        ),
      ],
    );
  }
}
