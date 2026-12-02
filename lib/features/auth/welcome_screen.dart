import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/widgets/mountain_scene.dart';
import 'register_screen.dart';

/// First screen people see when logged out.
/// Whoever builds Log in replaces the "Log in" button's onPressed.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: CairnColors.sand,
        body: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: CustomPaint(painter: MountainPainter()),
                  ),
                  Positioned(
                    top: top + 40,
                    left: 0,
                    right: 0,
                    child: const Column(
                      children: [
                        CairnLogo(size: 48),
                        SizedBox(height: 12),
                        Text(
                          'CAIRN',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 40,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 10,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Every summit starts with a single step',
                          style:
                          TextStyle(color: Colors.white70, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _Feature(
                        Icons.map_outlined, 'Discover trails near you'),
                    const _Feature(Icons.emoji_events_outlined,
                        'Complete quests and earn badges'),
                    const _Feature(
                        Icons.groups_outlined, 'Hike together with friends'),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const RegisterScreen()),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: CairnColors.forest,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(54),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Create account',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () =>
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Log in is coming soon')),
                          ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: CairnColors.forest,
                        side: const BorderSide(
                            color: CairnColors.forest, width: 1.5),
                        minimumSize: const Size.fromHeight(54),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Log in',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: CairnColors.moss.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: CairnColors.moss, size: 20),
          ),
          const SizedBox(width: 14),
          Text(
            text,
            style: const TextStyle(fontSize: 15, color: CairnColors.ink),
          ),
        ],
      ),
    );
  }
}