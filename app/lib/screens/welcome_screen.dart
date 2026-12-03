import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../ui/components.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
    required this.onStart,
    required this.onLogin,
    required this.onRecover,
  });
  final VoidCallback onStart;
  final VoidCallback onLogin;
  final VoidCallback onRecover;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, viewport) => SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (viewport.maxHeight - 48).clamp(0, double.infinity),
              ),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          CupertinoIcons.waveform,
                          color: colors.primary,
                          size: 23,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Connect',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),
                    const Spacer(),
                    Center(
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(30),
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFF49A5FF), Color(0xFF007AFF)],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: colors.primary.withValues(alpha: .14),
                              blurRadius: 28,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: const Icon(
                          CupertinoIcons.phone_fill,
                          size: 52,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 44),
                    Text(
                      'A little closer.\nOne call away.',
                      style: Theme.of(context).textTheme.headlineLarge
                          ?.copyWith(fontSize: 36),
                    ),
                    const SizedBox(height: 16),
                    const SupportingText('Your account. Your permanent CIDN.'),
                    const SizedBox(height: 8),
                    Text(
                      'Keep your people close. No phone number needed.',
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: 36),
                    const Spacer(),
                    FilledButton(
                      key: const ValueKey('get-started'),
                      onPressed: onStart,
                      child: const Text('Create account'),
                    ),
                    TextButton(
                      key: const ValueKey('open-login'),
                      onPressed: onLogin,
                      child: const Text('Log in'),
                    ),
                    TextButton(
                      onPressed: onRecover,
                      child: const Text('Forgot CIDN or password?'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
