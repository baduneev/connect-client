import 'package:flutter/material.dart';

import '../ui/components.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.username, required this.cidn});
  final String username;
  final String cidn;

  @override
  Widget build(BuildContext context) => PageContent(
    key: const ValueKey('account-home'),
    children: [
      const PageHeading('Home'),
      SurfaceCard(
        child: Column(
          children: [
            PersonAvatar(username, radius: 40),
            const SizedBox(height: 16),
            Text('@$username', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 24),
            const SectionLabel('Your CIDN'),
            SelectableText(
              cidn,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
    ],
  );
}
