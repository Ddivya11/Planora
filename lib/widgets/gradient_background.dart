import 'package:flutter/material.dart';

class GradientBackground extends StatelessWidget {
  final Widget child;

  const GradientBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFE8D5FF), // Soft Lavender
            Color(0xFFD9F3FF), // Pastel Blue
            Color(0xFFFDE2FF), // Soft Pink
          ],
        ),
      ),
      child: SafeArea(child: child),
    );
  }
}
