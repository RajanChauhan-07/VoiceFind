import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../services/auth_service.dart';
import '../services/permission_service.dart';
import 'home_screen.dart';
import 'permission_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _bgController;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bgController.dispose();
    super.dispose();
  }

  Future<void> _handleGoogleSignIn() async {
    final authService = context.read<AuthService>();
    final success = await authService.signInWithGoogle();

    if (!mounted) return;

    if (success) {
      // Check permissions before going to home
      final perms = await PermissionService.requestAllPermissions();

      if (!mounted) return;

      if (!perms.allGranted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => PermissionScreen(permissionsResult: perms),
          ),
        );
      } else {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => const HomeScreen(),
            transitionDuration: const Duration(milliseconds: 600),
            transitionsBuilder: (_, animation, __, child) =>
                FadeTransition(opacity: animation, child: child),
          ),
        );
      }
    } else if (authService.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Sign in failed. Please try again.'),
          backgroundColor: VoiceFindTheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<AuthService>();
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: VoiceFindTheme.background,
      body: Stack(
        children: [
          // ── Animated gradient orbs ──
          AnimatedBuilder(
            animation: _bgController,
            builder: (_, __) {
              return Stack(
                children: [
                  Positioned(
                    top: -80 + (_bgController.value * 40),
                    right: -60,
                    child: _GlowOrb(
                      size: 280,
                      color: VoiceFindTheme.accent.withOpacity(0.12),
                    ),
                  ),
                  Positioned(
                    bottom: 100 - (_bgController.value * 30),
                    left: -80,
                    child: _GlowOrb(
                      size: 320,
                      color: const Color(0xFFFF6B9D).withOpacity(0.08),
                    ),
                  ),
                ],
              );
            },
          ),

          // ── Main content ──
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 60),

                  // Logo
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: VoiceFindTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: VoiceFindTheme.glowShadow,
                    ),
                    child: const Icon(
                      Icons.graphic_eq_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 500.ms)
                      .slideX(begin: -0.2, end: 0, duration: 500.ms),

                  const SizedBox(height: 48),

                  // Headline
                  Text(
                    'Welcome to\nVoiceFind',
                    style: VoiceFindTheme.textTheme.displayMedium?.copyWith(
                      height: 1.1,
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 200.ms, duration: 600.ms)
                      .slideY(
                        begin: 0.3,
                        end: 0,
                        delay: 200.ms,
                        duration: 600.ms,
                        curve: Curves.easeOut,
                      ),

                  const SizedBox(height: 16),

                  Text(
                    'Your voice-powered AI assistant\nfor discovering the world around you.',
                    style: VoiceFindTheme.textTheme.bodyLarge?.copyWith(
                      color: VoiceFindTheme.textSecondary,
                      height: 1.6,
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 400.ms, duration: 500.ms),

                  const Spacer(),

                  // ── Feature pills ──
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _FeaturePill(icon: Icons.mic_rounded, label: 'Voice AI'),
                      _FeaturePill(
                          icon: Icons.map_rounded, label: 'Google Maps'),
                      _FeaturePill(
                          icon: Icons.headphones_rounded,
                          label: 'ElevenLabs'),
                      _FeaturePill(
                          icon: Icons.flash_on_rounded, label: 'Gemini AI'),
                    ],
                  )
                      .animate()
                      .fadeIn(delay: 600.ms, duration: 500.ms),

                  const SizedBox(height: 48),

                  // ── Google Sign In Button ──
                  _GoogleSignInButton(
                    isLoading: authService.isLoading,
                    onTap: _handleGoogleSignIn,
                  )
                      .animate()
                      .fadeIn(delay: 800.ms, duration: 500.ms)
                      .slideY(
                        begin: 0.3,
                        end: 0,
                        delay: 800.ms,
                        duration: 500.ms,
                      ),

                  const SizedBox(height: 20),

                  // Terms
                  Center(
                    child: Text(
                      'By continuing you agree to our Terms & Privacy Policy',
                      style: VoiceFindTheme.textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ).animate().fadeIn(delay: 1000.ms),

                  SizedBox(
                      height: MediaQuery.of(context).padding.bottom + 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Google Sign In Button ────────────────────────────────────────────────────
class _GoogleSignInButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onTap;

  const _GoogleSignInButton(
      {required this.isLoading, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: VoiceFindTheme.surfaceLight,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: VoiceFindTheme.border, width: 1),
          boxShadow: VoiceFindTheme.cardShadow,
        ),
        child: isLoading
            ? Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: VoiceFindTheme.textSecondary,
                  ),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Google "G" icon (manual draw)
                  _GoogleIcon(),
                  const SizedBox(width: 14),
                  Text(
                    'Continue with Google',
                    style: TextStyle(
                      color: VoiceFindTheme.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _GoogleIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: const BoxDecoration(shape: BoxShape.circle),
      child: const Icon(
        Icons.g_mobiledata_rounded,
        size: 28,
        color: Colors.white,
      ),
    );
  }
}

// ─── Feature Pill ─────────────────────────────────────────────────────────────
class _FeaturePill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _FeaturePill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: VoiceFindTheme.surfaceLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: VoiceFindTheme.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: VoiceFindTheme.accent),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: VoiceFindTheme.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Glow Orb ─────────────────────────────────────────────────────────────────
class _GlowOrb extends StatelessWidget {
  final double size;
  final Color color;

  const _GlowOrb({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}