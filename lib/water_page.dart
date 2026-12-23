import 'package:flutter/material.dart';

import 'state.dart';
import 'theme.dart';

const _mlPerGlass = 250;

class WaterPage extends StatelessWidget {
  final AppState s;
  const WaterPage({super.key, required this.s});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        final now = today();
        final key = dateKey(now);
        final count = s.water[key] ?? 0;
        final p = s.waterP(key);

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              const Text('Water 💧', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
              const SizedBox(height: 4),
              Text(
                p >= 1 ? 'Goal reached, ${s.name}! So proud of you 🎉' : 'Sip sip, ${s.name}. You can do it!',
                style: const TextStyle(color: kMuted),
              ),
              const SizedBox(height: 18),
              SoftCard(
                child: Column(
                  children: [
                    SizedBox(
                      width: 150,
                      height: 190,
                      child: Stack(
                        alignment: Alignment.bottomCenter,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: kBlueSoft,
                              borderRadius: BorderRadius.circular(34),
                              border: Border.all(color: kBlue, width: 3),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(3),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(30),
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: TweenAnimationBuilder<double>(
                                  tween: Tween<double>(begin: 0, end: p),
                                  duration: const Duration(milliseconds: 700),
                                  curve: Curves.easeOutCubic,
                                  builder: (context, v, _) => FractionallySizedBox(
                                    heightFactor: v,
                                    widthFactor: 1,
                                    child: Container(color: kBlue),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Center(
                            child: Text(
                              '${(p * 100).round()}%',
                              style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text('$count / ${s.waterGoal} glasses',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                    Text('${count * _mlPerGlass} ml today', style: const TextStyle(color: kMuted)),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _RoundBtn(icon: Icons.remove_rounded, color: kPinkSoft, onTap: () => s.addWater(-1)),
                        const SizedBox(width: 18),
                        SizedBox(
                          height: 56,
                          child: FilledButton.icon(
                            onPressed: () => s.addWater(1),
                            icon: const Icon(Icons.water_drop_rounded),
                            label: const Text('I drank a glass'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const SectionLabel('Last 7 days'),
              const SizedBox(height: 10),
              SoftCard(
                child: SizedBox(
                  height: 130,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (var i = 6; i >= 0; i--) _dayBar(s, addDays(now, -i), i == 0),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SoftCard(
                color: kBlueSoft,
                child: Text(
                  '🔔 Water reminders ("Hey ${s.name}, water time!") arrive in the next stage along with the alarm.',
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _dayBar(AppState s, DateTime d, bool isToday) {
    final k = dateKey(d);
    final glasses = s.water[k] ?? 0;
    final p = s.waterP(k);
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text('$glasses', style: const TextStyle(fontSize: 11, color: kMuted)),
          const SizedBox(height: 3),
          Container(
            height: 6 + 74 * p,
            margin: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              color: isToday ? kBlue : kBlueSoft,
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

class _RoundBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _RoundBtn({required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: Icon(icon, color: kInk),
        ),
      );
}
