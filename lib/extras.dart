import 'package:flutter/material.dart';

import 'state.dart';
import 'theme.dart';

const moodFaces = ['😣', '😕', '😐', '🙂', '😄'];
const _moodWords = ['Rough', 'Low', 'Okay', 'Good', 'Great'];
const _dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// Daily mood check-in and one-line gratitude note (on the Home tab).
class MoodCard extends StatefulWidget {
  final AppState s;
  const MoodCard({super.key, required this.s});

  @override
  State<MoodCard> createState() => _MoodCardState();
}

class _MoodCardState extends State<MoodCard> {
  late final TextEditingController _c =
      TextEditingController(text: widget.s.gratitude[dateKey(today())] ?? '');

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final mood = s.mood[dateKey(today())];
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel('How are you feeling?'),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 1; i <= 5; i++)
                GestureDetector(
                  onTap: () => s.setMood(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 52,
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: mood == i ? kPinkSoft : const Color(0xFFF6F3F7),
                      shape: BoxShape.circle,
                      border: Border.all(color: mood == i ? kPink : Colors.transparent, width: 2.5),
                    ),
                    child: Text(moodFaces[i - 1], style: const TextStyle(fontSize: 24)),
                  ),
                ),
            ],
          ),
          if (mood != null) ...[
            const SizedBox(height: 8),
            Text('Feeling ${_moodWords[mood - 1].toLowerCase()} today',
                style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
          const SizedBox(height: 12),
          TextField(
            controller: _c,
            maxLength: 120,
            onChanged: (v) => s.setGratitude(v),
            decoration: const InputDecoration(
              hintText: "One thing I'm grateful for today 🙏",
              counterText: '',
              border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
            ),
          ),
        ],
      ),
    );
  }
}

/// Seven mood faces for the last 7 days (Insights tab).
class MoodStrip extends StatelessWidget {
  final AppState s;
  const MoodStrip({super.key, required this.s});

  @override
  Widget build(BuildContext context) {
    final now = today();
    return SoftCard(
      child: Row(
        children: [
          for (var i = 6; i >= 0; i--) _cell(addDays(now, -i)),
        ],
      ),
    );
  }

  Widget _cell(DateTime d) {
    final m = s.mood[dateKey(d)];
    return Expanded(
      child: Column(
        children: [
          Text(m == null ? '·' : moodFaces[m - 1], style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 4),
          Text(_dayNames[d.weekday - 1], style: const TextStyle(fontSize: 11, color: kMuted)),
        ],
      ),
    );
  }
}

/// "Your week" summary (Insights tab).
class WeeklyRecapCard extends StatelessWidget {
  final AppState s;
  const WeeklyRecapCard({super.key, required this.s});

  @override
  Widget build(BuildContext context) {
    final now = today();
    final days = [for (var i = 6; i >= 0; i--) addDays(now, -i)];

    var glasses = 0, steps = 0, eyes = 0;
    var sleepSum = 0, sleepN = 0, moodSum = 0, moodN = 0;
    var bestPct = -1;
    DateTime? bestDay;
    for (final d in days) {
      final k = dateKey(d);
      glasses += s.water[k] ?? 0;
      steps += s.steps[k] ?? 0;
      eyes += s.eyeBreaks[k] ?? 0;
      final e = s.sleep[k];
      if (e != null) {
        sleepSum += e.minutes;
        sleepN++;
      }
      final m = s.mood[k];
      if (m != null) {
        moodSum += m;
        moodN++;
      }
      final p = s.percent(k);
      if (p > bestPct) {
        bestPct = p;
        bestDay = d;
      }
    }

    String line(String emoji, String text) => '$emoji  $text';
    final lines = <String>[
      line('💧', '$glasses glasses of water'),
      line('👟', '$steps steps'),
      line('🌙', sleepN == 0 ? 'No sleep logged yet' : 'Average sleep ${fmtDur((sleepSum / sleepN).round())}'),
      line('👀', '$eyes eye breaks'),
      line('😊', moodN == 0 ? 'No mood logged yet' : 'Average mood ${(moodSum / moodN).toStringAsFixed(1)} / 5'),
      if (bestDay != null && bestPct > 0) line('🏆', 'Best day: ${_dayNames[bestDay.weekday - 1]} ($bestPct%)'),
    ];

    return SoftCard(
      color: kLilacSoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Your week ✨', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          for (final l in lines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Text(l, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600)),
            ),
        ],
      ),
    );
  }
}

class BadgeInfo {
  final String emoji;
  final String title;
  final String desc;
  final bool earned;
  const BadgeInfo(this.emoji, this.title, this.desc, this.earned);
}

List<BadgeInfo> badgesFor(AppState s) {
  final best = s.bestStreak;
  return [
    BadgeInfo('🌱', 'First steps', 'Keep a 3-day streak', best >= 3),
    BadgeInfo('🔥', 'On fire', 'Keep a 7-day streak', best >= 7),
    BadgeInfo('👑', 'Legend', 'Keep a 30-day streak', best >= 30),
    BadgeInfo('💧', 'Hydration hero', 'Reach your water goal in a day', s.water.values.any((v) => v >= s.waterGoal)),
    BadgeInfo('🌙', 'Sleep champ', 'Reach your sleep goal in a night',
        s.sleep.values.any((e) => e.minutes / 60 >= s.sleepGoalHours)),
    BadgeInfo('👟', 'Step star', 'Reach your step goal in a day', s.steps.values.any((v) => v >= s.stepGoal)),
    BadgeInfo('👀', 'Eye saver', 'Finish your eye breaks in a day', s.eyeBreaks.values.any((v) => v >= s.eyeGoal)),
    BadgeInfo('😊', 'Mood tracker', 'Log your mood 7 times', s.mood.length >= 7),
    BadgeInfo('🏆', 'All-rounder', 'Reach 80% of goals in a day', s.activeKeys.any((k) => s.percent(k) >= 80)),
  ];
}

class BadgesGrid extends StatelessWidget {
  final AppState s;
  const BadgesGrid({super.key, required this.s});

  @override
  Widget build(BuildContext context) {
    final badges = badgesFor(s);
    final earned = badges.where((b) => b.earned).length;
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Badges  $earned / ${badges.length}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [for (final b in badges) _badge(b)],
          ),
        ],
      ),
    );
  }

  Widget _badge(BadgeInfo b) {
    return SizedBox(
      width: 96,
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: b.earned ? kPinkSoft : const Color(0xFFF1EFF3),
              shape: BoxShape.circle,
            ),
            child: Opacity(opacity: b.earned ? 1 : 0.3, child: Text(b.emoji, style: const TextStyle(fontSize: 28))),
          ),
          const SizedBox(height: 6),
          Text(b.title,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: b.earned ? kInk : kMuted)),
          Text(b.desc, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, color: kMuted)),
        ],
      ),
    );
  }
}
