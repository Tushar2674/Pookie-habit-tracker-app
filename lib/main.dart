import 'package:flutter/material.dart';

import 'alarm_page.dart';
import 'eye_page.dart';
import 'home_page.dart';
import 'insights_page.dart';
import 'notifier.dart';
import 'sleep_page.dart';
import 'state.dart';
import 'steps.dart';
import 'theme.dart';
import 'water_page.dart';

final GlobalKey<NavigatorState> navKey = GlobalKey<NavigatorState>();
bool _alarmOpen = false;

/// Opens the right screen when a notification is tapped (or the alarm fires).
void handlePayload(AppState s, String? payload) {
  final nav = navKey.currentState;
  if (nav == null || payload == null) return;
  if (payload == 'wake') {
    if (_alarmOpen) return;
    _alarmOpen = true;
    nav.push(MaterialPageRoute<void>(builder: (_) => AlarmPage(s: s))).then((_) {
      _alarmOpen = false;
    });
  } else if (payload == 'eye') {
    nav.push(MaterialPageRoute<void>(builder: (_) => EyePage(s: s)));
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  await state.load();
  await Notifier.init((p) => handlePayload(state, p));
  final launch = await Notifier.launchPayload();
  runApp(PookieApp(state: state, launchPayload: launch));
}

class PookieApp extends StatelessWidget {
  final AppState state;
  final String? launchPayload;
  const PookieApp({super.key, required this.state, this.launchPayload});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pookie Habits',
      debugShowCheckedModeBanner: false,
      navigatorKey: navKey,
      theme: buildTheme(),
      home: Shell(state: state, launchPayload: launchPayload),
    );
  }
}

class Shell extends StatefulWidget {
  final AppState state;
  final String? launchPayload;
  const Shell({super.key, required this.state, this.launchPayload});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startup());
  }

  Future<void> _startup() async {
    final s = widget.state;
    // opened by the alarm or a reminder
    handlePayload(s, widget.launchPayload);

    // ask for permissions only the very first time
    if (!s.askedPerms) {
      await Notifier.requestBasicPermissions();
      if (s.stepsOn) await StepService.start(s);
      s.change(() => s.askedPerms = true);
    } else if (s.stepsOn) {
      await StepService.start(s, ask: false);
    }
    await Notifier.rescheduleAll(s);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final pages = <Widget>[
      HomePage(s: s, goTo: (i) => setState(() => _index = i)),
      WaterPage(s: s),
      SleepPage(s: s),
      InsightsPage(s: s),
    ];
    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.water_drop_rounded), label: 'Water'),
          NavigationDestination(icon: Icon(Icons.bedtime_rounded), label: 'Sleep'),
          NavigationDestination(icon: Icon(Icons.insights_rounded), label: 'Insights'),
        ],
      ),
    );
  }
}
