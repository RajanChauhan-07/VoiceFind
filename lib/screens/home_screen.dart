import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../services/auth_service.dart';

/// HomeScreen — Phase 1 stub.
/// Full mic recording, maps, and AI reply UI built in Phases 3–5.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<AuthService>();
    final user = authService.user;

    return Scaffold(
      backgroundColor: VoiceFindTheme.background,
      body: Stack(
        children: [
          // ── Background glow ──
          Positioned(
            top: -100,
            left: 0,
            right: 0,
            child: Container(
              height: 400,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    VoiceFindTheme.accent.withOpacity(0.12),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // ── App Bar ──
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24, vertical: 16),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          gradient: VoiceFindTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.graphic_eq_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'VoiceFind',
                        style: VoiceFindTheme.textTheme.headlineMedium,
                      ),
                      const Spacer(),
                      // User avatar
                      if (user?.photoURL != null)
                        CircleAvatar(
                          radius: 20,
                          backgroundImage: NetworkImage(user!.photoURL!),
                        )
                      else
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: VoiceFindTheme.surfaceLight,
                          child: Text(
                            user?.displayName?.substring(0, 1) ?? 'U',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                    ],
                  ),
                ).animate().fadeIn(duration: 500.ms),

                const Spacer(),

                // ── Center mic placeholder ──
                Column(
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: VoiceFindTheme.primaryGradient,
                        boxShadow: [
                          BoxShadow(
                            color: VoiceFindTheme.accent.withOpacity(0.4),
                            blurRadius: 40,
                            spreadRadius: 0,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.mic_rounded,
                        color: Colors.white,
                        size: 54,
                      ),
                    )
                        .animate(
                          onPlay: (c) => c.repeat(reverse: true),
                        )
                        .scale(
                          begin: const Offset(1.0, 1.0),
                          end: const Offset(1.06, 1.06),
                          duration: 1500.ms,
                          curve: Curves.easeInOut,
                        ),

                    const SizedBox(height: 32),

                    Text(
                      'Hold to Speak',
                      style: VoiceFindTheme.textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Ask anything — find places, get info,\nor just have a conversation.',
                      textAlign: TextAlign.center,
                      style: VoiceFindTheme.textTheme.bodyMedium,
                    ),

                    const SizedBox(height: 32),

                    // Phase label
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: VoiceFindTheme.gold.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: VoiceFindTheme.gold.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.construction_rounded,
                            color: VoiceFindTheme.gold,
                            size: 14,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Phase 1 Complete — Voice coming in Phase 3',
                            style: TextStyle(
                              color: VoiceFindTheme.gold,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ).animate().fadeIn(delay: 300.ms, duration: 600.ms).scale(
                      begin: const Offset(0.9, 0.9),
                      end: const Offset(1.0, 1.0),
                      delay: 300.ms,
                      duration: 600.ms,
                    ),

                const Spacer(),

                // ── Bottom nav placeholder ──
                Container(
                  margin: const EdgeInsets.symmetric(
                      horizontal: 24, vertical: 16),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24, vertical: 16),
                  decoration: BoxDecoration(
                    color: VoiceFindTheme.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: VoiceFindTheme.border),
                    boxShadow: VoiceFindTheme.cardShadow,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _NavItem(
                          icon: Icons.home_rounded, label: 'Home', active: true),
                      _NavItem(icon: Icons.history_rounded, label: 'History'),
                      _NavItem(icon: Icons.map_rounded, label: 'Map'),
                      _NavItem(
                          icon: Icons.settings_rounded, label: 'Settings'),
                    ],
                  ),
                ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.3, end: 0),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;

  const _NavItem({
    required this.icon,
    required this.label,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          color: active ? VoiceFindTheme.accent : VoiceFindTheme.textMuted,
          size: 24,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: active ? VoiceFindTheme.accent : VoiceFindTheme.textMuted,
            fontSize: 11,
            fontWeight: active ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ],
    );
  }
}