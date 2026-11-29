import 'package:flutter/material.dart';
import '../../../core/utils/app_actions.dart';

class NeuroRushCard extends StatelessWidget {
  const NeuroRushCard({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1120),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Neuro Rush - Think Before Time Dies',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                const Text('Eight fast arcade challenges in memory, focus, logic and reflexes. Explore practice mode, beat your personal best and download a score card. Free to play, with no account required.'),
                const SizedBox(height: 12),
                const Text('For recreation. Scores reflect gameplay, not clinical or validated cognitive measurements. Records are saved in this browser.'),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () => AppActions.openUrl(context,
                      Uri.base.resolve('/neuro-rush/').toString()),
                  icon: const Icon(Icons.sports_esports),
                  label: const Text('Play Neuro Rush'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

