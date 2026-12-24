import 'package:flutter/material.dart';

import 'extras.dart';
import 'state.dart';
import 'theme.dart';

class InsightsPage extends StatelessWidget {
  final AppState s;
  const InsightsPage({super.key, required this.s});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        final now = today();
        final days = [for (var i = 6; i >= 0; i--) addDays(now, -i)];

        final sleepDays = days.where((d) => s.sleep.containsKey(dateKey(d))).toList();
        final avgSleep = sleepDays.isEmpty
            ? 0
            : (sleepDays.map((d) => s.sleep[dateKey(d)]!.minutes).reduce((a, b) => a + b) / sleepDays.length).round();
        final avgWater = (days.map((d) => s.water[dateKey(d)] ?? 0).reduce((a, b) => a + b) / 7).toStringAsFixed(1);
        final avgPct = (days.map((d) => s.percent(dateKey(d))).reduce((a, b) => a + b) / 7).round();

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              const Text('Insights ✨', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
              const SizedBox(height: 4),
              Text('Your habits, ${s.name}', style: const TextStyle(color: kMuted)),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(child: _Stat(icon: '🔥', value: '${s.streak}', label: 'Current streak', color: kPinkSoft)),
                  const SizedBox(width: 12),
                  Expanded(child: _Stat(icon: '⭐', value: '${s.bestStreak}', label: 'Best streak', color: kGreenSoft)),
                  const SizedBox(width: 12),
                  Expanded(child: _Stat(icon: '📅', value: '${s.totalActiveDays}', label: 'Active days', color: kBlueSoft)),
                ],
              ),
              const SizedBox(height: 22),
              const SectionLabel('This week, goals reached'),
              const SizedBox(height: 10),
              SoftCard(
                child: Column(
                  children: [
                    SizedBox(
                      height: 150,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (final d in days) _bar(s.percent(dateKey(d)), d, d == now),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text('Average: $avgPct%', style: const TextStyle(fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const SectionLabel('7-day averages'),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: SoftCard(
                      color: kLilacSoft,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('🌙 Sleep', style: TextStyle(fontWeight: FontWeight.w800)),
                          const SizedBox(height: 6),
                          Text(avgSleep == 0 ? '-' : fmtDur(avgSleep),
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SoftCard(
                      color: kBlueSoft,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('💧 Water', style: TextStyle(fontWeight: FontWeight.w800)),
                          const SizedBox(height: 6),
                          Text('$avgWater glasses',
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              const SectionLabel('Mood this week'),
              const SizedBox(height: 10),
              MoodStrip(s: s),
              const SizedBox(height: 22),
              WeeklyRecapCard(s: s),
              const SizedBox(height: 22),
              BadgesGrid(s: s),
              const SizedBox(height: 16),
              SoftCard(
                color: kPinkSoft,
                child: Text(_cheer(s), style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        );
      },
    );
  }

  String _cheer(AppState s) {
    final st = s.streak;
    if (st == 0) return 'Log one thing today to start your streak 🌱';
    if (st < 3) return 'Nice start, ${s.name}! Keep the streak alive 🔥';
    if (st < 7) return '$st days in a row! You are building something real 💪';
    return '$st day streak! Absolute legend, ${s.name} 👑';
  }

  Widget _bar(int pct, DateTime d, bool isToday) {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text('$pct', style: const TextStyle(fontSize: 11, color: kMuted)),
          const SizedBox(height: 3),
          Container(
            height: 6 + 90 * pct / 100,
            margin: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              color: isToday ? kGreen : kGreenSoft,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(height: 5),
          Text('MTWTFSS'[d.weekday - 1], style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String icon;
  final String value;
  final String label;
  final Color color;
  const _Stat({required this.icon, required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      color: color,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
      child: Column(
        children: [
          Text(icon, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
          Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: kMuted)),
        ],
      ),
    );
  }
}
