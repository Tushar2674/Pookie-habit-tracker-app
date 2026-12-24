import 'dart:async';

import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';

import 'state.dart';

/// Counts steps with the phone's built-in step sensor (no internet, no cost).
class StepService {
  StepService._();

  static StreamSubscription<StepCount>? _sub;

  /// [ask] false only checks the permission and never shows a prompt.
  static Future<bool> start(AppState s, {bool ask = true}) async {
    var status = await Permission.activityRecognition.status;
    if (!status.isGranted && ask) {
      status = await Permission.activityRecognition.request();
    }
    if (!status.isGranted) return false;
    await _sub?.cancel();
    _sub = Pedometer.stepCountStream.listen(
      (e) => s.onStepTotal(e.steps),
      onError: (Object _) {},
    );
    return true;
  }

  static Future<void> stop() async {
    await _sub?.cancel();
    _sub = null;
  }
}
