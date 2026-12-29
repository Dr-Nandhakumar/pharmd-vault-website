import '../publications/widgets/game_dashboard.dart';
import '../publications/widgets/batch_print_card.dart';
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/app_actions.dart';
import '../../core/widgets/footer.dart';
import '../../core/widgets/navbar.dart';
import 'widgets/about_section.dart';
import 'widgets/hero_section.dart';
import 'widgets/publication_section.dart';
import 'widgets/statistics_section.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: const Navbar(),

      endDrawer: Navbar.buildMobileDrawer(context),

      body: ListView(
        children: const [
            HeroSection(),
            GameDashboard(),
            BatchPrintCard(),

            AboutSection(),
            _LearningLibraryCard(),

            PublicationSection(),

            StatisticsSection(),

            Footer(),
        ],
      ),
    );
  }
}

class _LearningLibraryCard extends StatelessWidget {
  const _LearningLibraryCard();
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
    child: Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 1120),
      child: Card(child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Pharmacy Learning Library', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          const Text('Read accessible study guides on prescription review, research appraisal, anatomy revision and responsible digital learning.'),
          const SizedBox(height: 16),
          Wrap(spacing: 12, runSpacing: 8, children: [
            FilledButton.icon(onPressed: () => AppActions.openUrl(context, Uri.base.resolve('/learning-library/').toString()), icon: const Icon(Icons.menu_book_outlined), label: const Text('Open Learning Library')),
            TextButton(onPressed: () => AppActions.openUrl(context, Uri.base.resolve('/privacy-policy.html').toString()), child: const Text('Website privacy policy')),
          ]),
        ]),
      )),
    )),
  );
}
