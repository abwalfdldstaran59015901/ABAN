import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';
import 'login_screen.dart';

/// Opening sequence: the logo rises in, the name follows, a ring draws around a
/// progress arc, then the screen fades into the login page. About 2.6 seconds.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));

  late final Animation<double> _logo =
      CurvedAnimation(parent: _c, curve: const Interval(0.0, 0.42, curve: Curves.easeOutBack));
  late final Animation<double> _title =
      CurvedAnimation(parent: _c, curve: const Interval(0.25, 0.6, curve: Curves.easeOutCubic));
  late final Animation<double> _progress =
      CurvedAnimation(parent: _c, curve: const Interval(0.4, 0.94, curve: Curves.easeInOut));
  late final Animation<double> _exit =
      CurvedAnimation(parent: _c, curve: const Interval(0.93, 1.0, curve: Curves.easeIn));

  @override
  void initState() {
    super.initState();
    _c.forward().whenComplete(_goToLogin);
  }

  void _goToLogin() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const LoginScreen(),
        transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final logoOpacity = _logo.value.clamp(0.0, 1.0).toDouble();
          return Opacity(
            opacity: 1 - _exit.value,
            child: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.deep, AppColors.ink],
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Opacity(
                    opacity: logoOpacity,
                    child: Transform.scale(
                      scale: 0.55 + 0.45 * _logo.value,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: Image.asset('assets/logo.png', width: 120, height: 120),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Opacity(
                    opacity: _title.value,
                    child: Transform.translate(
                      offset: Offset(0, 14 * (1 - _title.value)),
                      child: const Column(
                        children: [
                          Text('aban AS',
                              style: TextStyle(
                                  color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                          SizedBox(height: 6),
                          Text('صدور قبض آب، سریع و آسان',
                              style: TextStyle(color: AppColors.aqua2, fontSize: 13)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 46),
                  SizedBox(
                    width: 56,
                    height: 56,
                    child: CustomPaint(painter: _RingPainter(_progress.value)),
                  ),
                  const SizedBox(height: 14),
                  Opacity(
                    opacity: _title.value,
                    child: const Text('در حال آماده‌سازی',
                        style: TextStyle(color: AppColors.aqua2, fontSize: 12)),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double t;
  const _RingPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 4;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = const Color(0x335CB8E6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    final sweep = (0.2 + 0.8 * t) * math.pi * 1.5;
    canvas.drawArc(
      rect,
      -math.pi / 2 + t * math.pi * 2,
      sweep,
      false,
      Paint()
        ..color = AppColors.signal
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.t != t;
}
