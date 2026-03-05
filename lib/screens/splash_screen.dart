import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../services/auth_service.dart';
import 'onboarding_screen.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _navigate();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _navigate() async {
    // Wait for animations to complete
    await Future.delayed(const Duration(milliseconds: 2800));

    if (!mounted) return;

    final authService = context.read<AuthService>();

    if (authService.isLoggedIn) {
      Navigator.of(context).pushReplacement(
        _fadeRoute(const HomeScreen()),
      );
    } else {
      Navigator.of(context).pushReplacement(
        _fadeRoute(const OnboardingScreen()),
      );
    }
  }

  PageRoute _fadeRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (_, __, ___) => page,
      transitionDuration: const Duration(milliseconds: 600),
      transitionsBuilder: (_, animation, __, child) {
        return FadeTransition(opacity: animation, child: child);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VoiceFindTheme.background,
      body: Stack(
        children: [
          // ── Radial glow background ──
          Positioned(
            top: MediaQuery.of(context).size.height * 0.3,
            left: 0,
            right: 0,
            child: AnimatedBuilder(
              animation: _pulseController,
              builder: (_, __) {
                return Container(
                  height: 400,
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: [
                        VoiceFindTheme.accent.withOpacity(
                          0.15 + (_pulseController.value * 0.08),
                        ),
                        Colors.transparent,
                      ],
                      radius: 0.6 + (_pulseController.value * 0.1),
                    ),
                  ),
                );
              },
            ),
          ),

          // ── Center content ──
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo mark
                _LogoMark(pulseController: _pulseController)
                    .animate()
                    .scale(
                      begin: const Offset(0.6, 0.6),
                      end: const Offset(1.0, 1.0),
                      duration: 800.ms,
                      curve: Curves.easeOutBack,
                    )
                    .fadeIn(duration: 600.ms),

                const SizedBox(height: 28),

                // App name
                Text(
                  'VoiceFind',
                  style: VoiceFindTheme.textTheme.displaySmall?.copyWith(
                    color: VoiceFindTheme.textPrimary,
                    letterSpacing: -1.0,
                    fontWeight: FontWeight.w700,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 400.ms, duration: 600.ms)
                    .slideY(
                      begin: 0.3,
                      end: 0,
                      delay: 400.ms,
                      duration: 600.ms,
                      curve: Curves.easeOut,
                    ),

                const SizedBox(height: 8),

                // Tagline
                Text(
                  'Speak. Discover. Navigate.',
                  style: VoiceFindTheme.textTheme.bodyMedium?.copyWith(
                    color: VoiceFindTheme.textSecondary,
                    letterSpacing: 0.5,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 700.ms, duration: 600.ms),
              ],
            ),
          ),

          // ── Bottom loading indicator ──
          Positioned(
            bottom: 60,
            left: 0,
            right: 0,
            child: Column(
              children: [
                SizedBox(
                  width: 32,
                  height: 32,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: VoiceFindTheme.accent.withOpacity(0.6),
                  ),
                )
                    .animate()
                    .fadeIn(delay: 1200.ms, duration: 400.ms),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Logo Mark Widget ──────────────────────────────────────────────────────────
class _LogoMark extends StatelessWidget {
  final AnimationController pulseController;

  const _LogoMark({required this.pulseController});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: pulseController,
      builder: (_, __) {
        return Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: VoiceFindTheme.primaryGradient,
            boxShadow: [
              BoxShadow(
                color: VoiceFindTheme.accent.withOpacity(
                  0.3 + (pulseController.value * 0.2),
                ),
                blurRadius: 30 + (pulseController.value * 20),
                spreadRadius: 0,
              ),
            ],
          ),
          child: const Icon(
            Icons.graphic_eq_rounded,
            color: Colors.white,
            size: 44,
          ),
        );
      },
    );
  }
}