import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/l10n.dart';

const onboardingDoneKey = 'onboarding_done';

/// The router is rebuilt on every auth change; once the splash has played it
/// must not restart from `/splash`.
bool splashPlayed = false;

/// Animated brand splash (Figma "01 Splash"): slow-zoom hero photo, logo that
/// rises in, and a progress bar. Routes to onboarding on first launch.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..forward();

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((s) async {
      if (s != AnimationStatus.completed || !mounted) return;
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      splashPlayed = true;
      context.go(
        prefs.getBool(onboardingDoneKey) == true ? '/' : '/onboarding',
      );
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fade = CurvedAnimation(
      parent: _c,
      curve: const Interval(0.1, 0.5, curve: Curves.easeOut),
    );
    return Scaffold(
      backgroundColor: AppColors.chrome,
      body: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => Stack(
          fit: StackFit.expand,
          children: [
            Transform.scale(
              scale: 1 + 0.08 * _c.value,
              child: Image.asset(
                'assets/images/splash_bg.webp',
                fit: BoxFit.cover,
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x590E0E0E),
                    Color(0x8C0E0E0E),
                    Color(0xF50E0E0E),
                  ],
                  stops: [0, .55, 1],
                ),
              ),
            ),
            SafeArea(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Opacity(
                    opacity: fade.value,
                    child: Transform.translate(
                      offset: Offset(0, 24 * (1 - fade.value)),
                      child: Column(
                        children: [
                          Container(
                            width: 168,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x40000000),
                                  blurRadius: 24,
                                  offset: Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Image.asset(
                              'assets/images/logo.jpg',
                              semanticLabel: 'TireMax',
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            context.l10n.splashTagline,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: 120,
                    height: 4,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        value: _c.value,
                        backgroundColor: AppColors.gray3,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 72),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
