import 'dart:async';

import 'package:flutter/material.dart';

import 'core/constants.dart';
import 'main_screen.dart';

/// Splash screen (Day 10 polish): logo + app name for ~2 seconds,
/// then it replaces itself with the main shell.
///
/// Two details that matter:
/// - `pushReplacement`, not `push`: the splash must not stay in
///   the back stack. With push, pressing Back from Home would
///   return to the splash — every real app replaces it.
/// - The `mounted` check after the delay: if this widget was
///   removed from the tree during the 2 seconds (app closed,
///   hot restart), `context` is no longer valid and navigating
///   with it would throw. Checking `mounted` is the standard
///   guard after any `await` in a State class.
///
/// The products fetch does NOT wait for this screen: ProductsCubit
/// is created above MaterialApp in main.dart and starts loading
/// immediately, so by the time the splash finishes the grid is
/// usually already there. The splash is branding, not a gate.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 2), _goHome);
  }

  void _goHome() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const MainScreen()),
    );
  }

  @override
  void dispose() {
    // If the screen goes away before 2 seconds, cancel the timer
    // so it never fires into a dead State.
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.shopping_bag,
                color: Colors.white,
                size: 52,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'ShopEasy',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Shop smart, live easy',
              style: TextStyle(fontSize: 15, color: Colors.black54),
            ),
            const SizedBox(height: 32),
            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
