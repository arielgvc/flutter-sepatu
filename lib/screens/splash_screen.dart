import 'package:flutter/material.dart';

import '../main.dart';
import '../widgets/app_logo.dart';
import '../widgets/blob.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  static const routeName = '/';
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 2500), () {
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, LoginScreen.routeName);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: MyApp.heroGradient),
        child: Stack(
          children: [
            Positioned(
              right: -60,
              top: -60,
              child: Blob(size: 260, color: Colors.white.withOpacity(0.10)),
            ),
            Positioned(
              left: -80,
              bottom: -80,
              child: Blob(size: 300, color: Colors.white.withOpacity(0.08)),
            ),
            Center(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutBack,
                builder: (context, v, child) => Opacity(
                  opacity: v.clamp(0.0, 1.0).toDouble(),
                  child: Transform.scale(scale: 0.6 + 0.4 * v, child: child),
                ),
                child: const AppLogo(size: 120, light: true),
              ),
            ),
            const Positioned(
              bottom: 48,
              left: 0,
              right: 0,
              child: Center(
                child: SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
