import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Ensure background color matches app theme foundation
      backgroundColor: Colors.white,
      body: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Left Circle (Orange-ish)
            Container(
                  width: 140,
                  height: 140,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF59E0B),
                    shape: BoxShape.circle,
                  ),
                )
                .animate()
                .moveX(
                  begin: -200,
                  end: 0,
                  duration: 2000.ms,
                  curve: Curves.easeInOut,
                )
                .fadeOut(delay: 2000.ms, duration: 500.ms),

            // Right Circle (Yellow-ish)
            Container(
                  width: 140,
                  height: 140,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFBBF24),
                    shape: BoxShape.circle,
                  ),
                )
                .animate()
                .moveX(
                  begin: 200,
                  end: 0,
                  duration: 2000.ms,
                  curve: Curves.easeInOut,
                )
                .fadeOut(delay: 2000.ms, duration: 500.ms),

            // Logo Reveal
            // Using a builder to handle fade/scale properly if needed, but chaining works.
            Image.asset('assets/images/Logo.png', width: 280, height: 280)
                .animate()
                .fadeIn(delay: 2500.ms, duration: 500.ms)
                .scale(
                  begin: const Offset(0.5, 0.5),
                  end: const Offset(1, 1),
                  delay: 2500.ms,
                  duration: 500.ms,
                )
                .then(delay: 1500.ms) // Display logo for 1.5s
                .callback(
                  callback: (_) {
                    // Navigate to Login after animation
                    Navigator.of(context).pushReplacementNamed('/login');
                  },
                ),
          ],
        ),
      ),
    );
  }
}
