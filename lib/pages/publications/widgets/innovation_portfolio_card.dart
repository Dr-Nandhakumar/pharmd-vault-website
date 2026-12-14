import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/app_actions.dart';

class InnovationPortfolioCard extends StatelessWidget {
  const InnovationPortfolioCard({super.key});

  @override
  Widget build(BuildContext context) {
    final bool compact = MediaQuery.sizeOf(context).width < 760;

    final Widget icon = Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Icon(
        Icons.workspace_premium_outlined,
        color: AppColors.primary,
        size: 38,
      ),
    );

    final Widget details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Founder-led project showcase',
          style: TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Pharmacy Innovation Portfolio',
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'Explore the live learning tools, course, and creative projects built by Pharm.D Vault Organization. Share the portfolio or print a concise overview.',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.6),
        ),
      ],
    );

    final Widget action = FilledButton.icon(
      onPressed: () => AppActions.openUrl(
        context,
        Uri.base.resolve('/innovation-portfolio/').toString(),
      ),
      icon: const Icon(Icons.arrow_outward),
      label: const Text('View portfolio'),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Card(
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
            child: Padding(
              padding: const EdgeInsets.all(30),
              child: compact
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        icon,
                        const SizedBox(height: 20),
                        details,
                        const SizedBox(height: 20),
                        SizedBox(width: double.infinity, child: action),
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        icon,
                        const SizedBox(width: 22),
                        Expanded(child: details),
                        const SizedBox(width: 20),
                        action,
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
