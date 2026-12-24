import 'package:flutter/material.dart';

import 'alarm_page.dart';
import 'notifier.dart';
import 'state.dart';
import 'steps.dart';
import 'theme.dart';

Future<int?> _pickTime(BuildContext context, int current) async {
  final t = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
  );
  if (t == null) return null;
  return t.hour * 60 + t.minute;
}

class SettingsPage extends StatefulWidget {
  final AppState s;
  const SettingsPage({super.key, required this.s});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final TextEditingController _name = TextEditingController(text: widget.s.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  AppState get s => widget.s;

  /// Change a setting, then rebuild the reminders so they match.
  void _set(VoidCallback f) {
    s.change(f);
    Notifier.rescheduleAll(s);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings 🌸'), backgroundColor: kBg),
      body: ListenableBuilder(
        listenable: s,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              _section('You'),
              TextField(
                controller: _name,
                onChanged: (v) {
                  s.updateSettings(name: v);
                },
                onSubmitted: (_) => Notifier.rescheduleAll(s),
                decoration: const InputDecoration(
                  labelText: 'Your name (used in greetings and the alarm voice)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
                ),
              ),
              const SizedBox(height: 8),
              Text('Water goal: ${s.waterGoal} glasses', style: const TextStyle(fontWeight: FontWeight.w700)),
              Slider(
                value: s.waterGoal.toDouble(),
                min: 4,
                max: 16,
                divisions: 12,
                onChanged: (v) => s.updateSettings(waterGoal: v.round()),
              ),
              Text('Step goal: ${s.stepGoal}', style: const TextStyle(fontWeight: FontWeight.w700)),
              Slider(
                value: s.stepGoal.toDouble(),
                min: 4000,
                max: 20000,
                divisions: 16,
                onChanged: (v) => s.updateSettings(stepGoal: v.round()),
              ),
              Text('Sleep goal: ${s.sleepGoalHours.toStringAsFixed(1)} hours',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              Slider(
                value: s.sleepGoalHours,
                min: 5,
                max: 10,
                divisions: 10,
                onChanged: (v) => s.updateSettings(sleepGoalHours: v),
              ),
              _section('Wake-up alarm ☀️'),
              _switch('Voice alarm', s.alarmOn, (v) => _set(() => s.alarmOn = v)),
              _timeRow('Wake-up time', s.alarmMin, (m) => _set(() => s.alarmMin = m)),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context)
                          .push(MaterialPageRoute<void>(builder: (_) => AlarmPage(s: s, test: true))),
                      child: const Text('Test alarm voice'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: Notifier.requestAlarmPermissions,
                      child: const Text('Allow over lock screen'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    Notifier.testAlarmIn(s);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Lock your phone now. The alarm rings in 10 seconds.')),
                    );
                  },
                  child: const Text('Ring the real alarm in 10 seconds'),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tips: keep your media volume up (the voice uses it). In phone Settings, set this app\'s '
                'battery use to "Unrestricted" so the alarm is never delayed.',
                style: TextStyle(fontSize: 12.5, color: kMuted),
              ),
              _section('Water reminders 💧'),
              _switch('Remind me to drink water', s.waterOn, (v) => _set(() => s.waterOn = v)),
              _timeRow('From', s.waterStart, (m) => _set(() => s.waterStart = m)),
              _timeRow('Until', s.waterEnd, (m) => _set(() => s.waterEnd = m)),
              _chips('Every', const [60, 90, 120, 180], s.waterEvery, (v) => _set(() => s.waterEvery = v)),
              _testBtn('Test water reminder', 'water'),
              _section('Eye breaks 👀'),
              _switch('Remind me to rest my eyes', s.eyeOn, (v) => _set(() => s.eyeOn = v)),
              _timeRow('From', s.eyeStart, (m) => _set(() => s.eyeStart = m)),
              _timeRow('Until', s.eyeEnd, (m) => _set(() => s.eyeEnd = m)),
              _chips('Every', const [30, 45, 60, 90], s.eyeEvery, (v) => _set(() => s.eyeEvery = v)),
              _switch('Voice guide during eye exercise', s.voiceGuide, (v) => s.change(() => s.voiceGuide = v)),
              _testBtn('Test eye reminder', 'eye'),
              _section('Bedtime 🌙'),
              _switch('Wind-down reminder', s.bedOn, (v) => _set(() => s.bedOn = v)),
              _testBtn('Test bedtime reminder', 'bed'),
              Text(
                'Reminds you ${s.bedLead} minutes before your usual bedtime (${fmtTime(s.bedMin)}). '
                'It follows the bedtime you log on the Sleep tab.',
                style: const TextStyle(fontSize: 12.5, color: kMuted),
              ),
              _section('Steps 👟'),
              _switch('Count my steps', s.stepsOn, (v) async {
                s.change(() => s.stepsOn = v);
                if (v) {
                  final ok = await StepService.start(s);
                  if (!ok && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please allow "Physical activity" for this app in phone settings.')),
                    );
                  }
                } else {
                  await StepService.stop();
                }
              }),
              const Text(
                'Steps are counted by your phone\'s step sensor and added whenever the app is running. '
                'Opening the app (or your morning alarm) starts the day\'s count.',
                style: TextStyle(fontSize: 12.5, color: kMuted),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _testBtn(String label, String kind) => Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: () => Notifier.testNow(s, kind),
          icon: const Icon(Icons.notifications_active_rounded, size: 18),
          label: Text(label),
        ),
      );

  Widget _section(String t) => Padding(
        padding: const EdgeInsets.only(top: 26, bottom: 10),
        child: Text(t, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
      );

  Widget _switch(String label, bool value, void Function(bool) onChanged) => SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(label),
        value: value,
        onChanged: onChanged,
      );

  Widget _timeRow(String label, int minutes, void Function(int) onPick) => ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(label),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(color: kGreenSoft, borderRadius: BorderRadius.circular(14)),
          child: Text(fmtTime(minutes), style: const TextStyle(fontWeight: FontWeight.w800)),
        ),
        onTap: () async {
          final m = await _pickTime(context, minutes);
          if (m != null) onPick(m);
        },
      );

  Widget _chips(String label, List<int> options, int current, void Function(int) onPick) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Text(label),
            const SizedBox(width: 12),
            Wrap(
              spacing: 8,
              children: [
                for (final o in options)
                  ChoiceChip(
                    label: Text('$o min'),
                    selected: current == o,
                    onSelected: (_) => onPick(o),
                  ),
              ],
            ),
          ],
        ),
      );
}
