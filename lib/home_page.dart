import 'package:flutter/material.dart';

import 'dot_arc.dart';
import 'state.dart';
import 'theme.dart';

// A small built-in preview of the daily quote card. Stage 3 replaces this with
// the full daily quote + 5 words (English and Hindi).
const _quotes = <List<String>>[
  ['Small steps every day build a big life.', 'छोटे-छोटे कदम रोज़ मिलकर बड़ी ज़िंदगी बनाते हैं।'],
  ['Discipline is a gift you give your future self.', 'अनुशासन वह तोहफ़ा है जो तुम अपने भविष्य को देते हो।'],
  ['Start now. Perfect can wait.', 'अभी शुरू करो, परफ़ेक्ट बाद में देख लेना।'],
  ['Be consistent, not perfect.', 'परफ़ेक्ट नहीं, निरंतर बनो।'],
  ['Your habits are quietly writing your story.', 'तुम्हारी आदतें चुपचाप तुम्हारी कहानी लिख रही हैं।'],
  ['Rest well, then rise stronger.', 'अच्छे से आराम करो, फिर और मज़बूत होकर उठो।'],
  ['Today is a fresh page. Make it count.', 'आज एक नया पन्ना है, इसे यादगार बनाओ।'],
];

class HomePage extends StatelessWidget {
  final AppState s;
  final void Function(int) goTo;

  const HomePage({super.key, required this.s, required this.goTo});

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        final now = today();
        final key = dateKey(now);
        final pct = s.percent(key);
        final yPct = s.percent(dateKey(addDays(now, -1)));
        final q = _quotes[now.weekday - 1];
        final sleepEntry = s.sleep[key];

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(color: kPinkSoft, shape: BoxShape.circle),
                    child: const Text('🐻', style: TextStyle(fontSize: 26)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_greeting(), style: const TextStyle(color: kMuted, fontSize: 13)),
                        Text('Hey ${s.name} 🌸',
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                    child: Text('🔥 ${s.streak}', style: const TextStyle(fontWeight: FontWeight.w800)),
                  ),
                  IconButton(
                    onPressed: () => showSettingsSheet(context, s),
                    icon: const Icon(Icons.tune_rounded, color: kMuted),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SoftCard(
                child: Column(
                  children: [
                    const SectionLabel('Goals reached today'),
                    const SizedBox(height: 6),
                    DotArc(progress: pct / 100, percent: pct),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(color: kPinkSoft, borderRadius: BorderRadius.circular(20)),
                      child: Text(
                        '$yPct% yesterday ${pct >= yPct ? '↗' : '↘'}',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const SectionLabel("Today's progress"),
              const SizedBox(height: 10),
              _Tile(
                icon: '💧',
                title: 'Water',
                value: '${s.water[key] ?? 0} / ${s.waterGoal} glasses',
                progress: s.waterP(key),
                color: kBlue,
                track: kBlueSoft,
                onTap: () => goTo(1),
              ),
              const SizedBox(height: 12),
              _Tile(
                icon: '🌙',
                title: 'Sleep',
                value: sleepEntry == null
                    ? 'Tap to log last night'
                    : '${fmtDur(sleepEntry.minutes)} of ${s.sleepGoalHours.toStringAsFixed(s.sleepGoalHours % 1 == 0 ? 0 : 1)}h',
                progress: s.sleepP(key),
                color: kLilac,
                track: kLilacSoft,
                onTap: () => goTo(2),
              ),
              const SizedBox(height: 12),
              _Tile(
                icon: '👟',
                title: 'Steps',
                value: '${s.steps[key] ?? 0} / ${s.stepGoal}',
                progress: s.stepsP(key),
                color: kGreen,
                track: kGreenSoft,
                onTap: () {},
              ),
              const SizedBox(height: 22),
              SoftCard(
                color: kPinkSoft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionLabel("✨ Today's quote"),
                    const SizedBox(height: 10),
                    Text(q[0], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Text(q[1], style: const TextStyle(fontSize: 15, color: kMuted)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Tile extends StatelessWidget {
  final String icon;
  final String title;
  final String value;
  final double progress;
  final Color color;
  final Color track;
  final VoidCallback onTap;

  const _Tile({
    required this.icon,
    required this.title,
    required this.value,
    required this.progress,
    required this.color,
    required this.track,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: track, borderRadius: BorderRadius.circular(16)),
            child: Text(icon, style: const TextStyle(fontSize: 24)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                    Flexible(
                      child: Text(value,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: kMuted, fontSize: 12.5)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SoftBar(value: progress, color: color, track: track),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Settings: name (used in greetings and the alarm voice) and daily goals.
Future<void> showSettingsSheet(BuildContext context, AppState s) async {
  final nameCtrl = TextEditingController(text: s.name);
  var water = s.waterGoal.toDouble();
  var steps = s.stepGoal.toDouble();
  var sleep = s.sleepGoalHours;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setSheet) {
          return Padding(
            padding: EdgeInsets.fromLTRB(22, 22, 22, 22 + MediaQuery.of(ctx).viewInsets.bottom),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Your settings 🌸', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Your name (used in greetings)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Water goal: ${water.round()} glasses', style: const TextStyle(fontWeight: FontWeight.w700)),
                  Slider(
                    value: water,
                    min: 4,
                    max: 16,
                    divisions: 12,
                    onChanged: (v) => setSheet(() => water = v),
                  ),
                  Text('Step goal: ${steps.round()}', style: const TextStyle(fontWeight: FontWeight.w700)),
                  Slider(
                    value: steps,
                    min: 4000,
                    max: 20000,
                    divisions: 16,
                    onChanged: (v) => setSheet(() => steps = v),
                  ),
                  Text('Sleep goal: ${sleep.toStringAsFixed(1)} hours',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  Slider(
                    value: sleep,
                    min: 5,
                    max: 10,
                    divisions: 10,
                    onChanged: (v) => setSheet(() => sleep = v),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        s.updateSettings(
                          name: nameCtrl.text,
                          waterGoal: water.round(),
                          stepGoal: steps.round(),
                          sleepGoalHours: sleep,
                        );
                        Navigator.pop(ctx);
                      },
                      child: const Text('Save'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
  nameCtrl.dispose();
}
