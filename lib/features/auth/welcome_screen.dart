import 'package:flutter/material.dart';

import 'register_screen.dart';

/// Temporary entry screen. Whoever builds Log in replaces the
/// "Log in" button's onPressed with their LoginScreen.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Icon(Icons.terrain, size: 96, color: theme.colorScheme.primary),
              const SizedBox(height: 16),
              Text('CAIRN',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium),
              const Spacer(),
              FilledButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const RegisterScreen()),
                ),
                child: const Text('Create account'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Log in is coming soon')),
                ),
                child: const Text('Log in'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}