import 'package:flutter/material.dart';

const kBg = Color(0xFFFFF8FA);
const kGreen = Color(0xFF22C07A);
const kGreenSoft = Color(0xFFD9F5E8);
const kPink = Color(0xFFFF8DB3);
const kPinkSoft = Color(0xFFFFE3EC);
const kBlue = Color(0xFF5BBFF5);
const kBlueSoft = Color(0xFFDDF1FD);
const kLilac = Color(0xFFB9A3FF);
const kLilacSoft = Color(0xFFECE5FF);
const kInk = Color(0xFF2A2A3C);
const kMuted = Color(0xFF8C8CA1);

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: kGreen, brightness: Brightness.light);
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: kBg,
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: kGreenSoft,
    ),
    textTheme: Typography.blackMountainView.apply(bodyColor: kInk, displayColor: kInk),
  );
}

/// A soft rounded white card used everywhere for the "pookie" look.
class SoftCard extends StatelessWidget {
  final Widget child;
  final Color color;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  const SoftCard({
    super.key,
    required this.child,
    this.color = Colors.white,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final box = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [
          BoxShadow(color: Color(0x14FF8DB3), blurRadius: 18, offset: Offset(0, 6)),
        ],
      ),
      child: child,
    );
    if (onTap == null) return box;
    return GestureDetector(onTap: onTap, behavior: HitTestBehavior.opaque, child: box);
  }
}

class SectionLabel extends StatelessWidget {
  final String text;
  const SectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          letterSpacing: 2,
          fontWeight: FontWeight.w700,
          color: kMuted,
        ),
      );
}

class SoftBar extends StatelessWidget {
  final double value;
  final Color color;
  final Color track;
  const SoftBar({super.key, required this.value, required this.color, required this.track});

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: LinearProgressIndicator(
          value: value,
          minHeight: 9,
          color: color,
          backgroundColor: track,
        ),
      );
}
