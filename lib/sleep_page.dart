import 'package:flutter/material.dart';

import 'state.dart';
import 'theme.dart';

const _faces = ['😴', '😕', '😐', '🙂', '🤩'];
const _labels = ['Terrible', 'Poor', 'Okay', 'Good', 'Great'];

class SleepPage extends StatefulWidget {
  final AppState s;
  const SleepPage({super.key, required this.s});

  @override
  State<SleepPage> createState() => _SleepPageState();
}

class _SleepPageState extends State<SleepPage> {
  late int _bed;
  late int _wake;
  late int _quality;

  @override
  void initState() {
    super.initState();
    final e = widget.s.sleep[dateKey(today())];
    _bed = e?.bedMin ?? widget.s.bedMin;
    _wake = e?.wakeMin ?? widget.s.wakeMin;
    _quality = e?.quality ?? 4;
  }

  Future<void> _pick(bool bed) async {
    final cur = bed ? _bed : _wake;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: cur ~/ 60, minute: cur % 60),
    );
    if (t == null) return;
    setState(() {
      final v = t.hour * 60 + t.minute;
      if (bed) {
        _bed = v;
      } else {
        _wake = v;
      }
    });
  }

  void _save() {
    widget.s.setSleep(dateKey(today()), SleepEntry(_bed, _wake, _quality));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saved. Sweet dreams logged 🌙')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final minutes = SleepEntry(_bed, _wake, _quality).minutes;
    final goalMin = (s.sleepGoalHours * 60).round();

    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        final now = today();
        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              const Text('Sleep 🌙', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
              const SizedBox(height: 4),
              const Text('How did you sleep last night?', style: TextStyle(color: kMuted)),
              const SizedBox(height: 18),
              SoftCard(
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: _TimeBox(label: 'Bedtime', value: fmtTime(_bed), icon: '🛏️', onTap: () => _pick(true))),
                        const SizedBox(width: 12),
                        Expanded(child: _TimeBox(label: 'Wake up', value: fmtTime(_wake), icon: '☀️', onTap: () => _pick(false))),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(fmtDur(minutes), style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900)),
                    Text(
                      minutes >= goalMin
                          ? 'You met your ${s.sleepGoalHours.toStringAsFixed(s.sleepGoalHours % 1 == 0 ? 0 : 1)}h goal ✨'
                          : '${fmtDur(goalMin - minutes)} short of your goal',
                      style: const TextStyle(color: kMuted),
                    ),
                    const SizedBox(height: 18),
                    const SectionLabel('Sleep quality'),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (var i = 1; i <= 5; i++)
                          GestureDetector(
                            onTap: () => setState(() => _quality = i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 54,
                              height: 54,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: _quality == i ? kLilacSoft : const Color(0xFFF6F3F7),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: _quality == i ? kLilac : Colors.transparent,
                                  width: 2.5,
                                ),
                              ),
                              child: Text(_faces[i - 1], style: const TextStyle(fontSize: 26)),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(_labels[_quality - 1], style: const TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton(onPressed: _save, child: const Text('Save last night')),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const SectionLabel('Recent nights'),
              const SizedBox(height: 10),
              for (var i = 0; i < 7; i++) _nightRow(s, addDays(now, -i)),
            ],
          ),
        );
      },
    );
  }

  Widget _nightRow(AppState s, DateTime d) {
    final e = s.sleep[dateKey(d)];
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SoftCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            SizedBox(width: 44, child: Text(days[d.weekday - 1], style: const TextStyle(fontWeight: FontWeight.w800))),
            Expanded(
              child: Text(
                e == null ? 'Not logged' : '${fmtTime(e.bedMin)} to ${fmtTime(e.wakeMin)}',
                style: const TextStyle(color: kMuted, fontSize: 13),
              ),
            ),
            Text(e == null ? '-' : '${fmtDur(e.minutes)}  ${_faces[e.quality - 1]}',
                style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

class _TimeBox extends StatelessWidget {
  final String label;
  final String value;
  final String icon;
  final VoidCallback onTap;
  const _TimeBox({required this.label, required this.value, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(color: kLilacSoft, borderRadius: BorderRadius.circular(20)),
        child: Column(
          children: [
            Text(icon, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 12, color: kMuted)),
            Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }
}
