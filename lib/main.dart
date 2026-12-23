import 'package:flutter/material.dart';

import 'home_page.dart';
import 'insights_page.dart';
import 'sleep_page.dart';
import 'state.dart';
import 'theme.dart';
import 'water_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  await state.load();
  runApp(PookieApp(state: state));
}

class PookieApp extends StatelessWidget {
  final AppState state;
  const PookieApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pookie Habits',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: Shell(state: state),
    );
  }
}

class Shell extends StatefulWidget {
  final AppState state;
  const Shell({super.key, required this.state});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _index = 0;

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
