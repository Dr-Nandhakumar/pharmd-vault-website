import 'package:flutter/material.dart';
import '../../../core/utils/app_actions.dart';

class AnimationStudioCard extends StatelessWidget {
  const AnimationStudioCard({super.key});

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
                const Text('Animation Studio',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                const Text('Build cinematic 2.5D science teaching animations with layered lighting, richer cell and vessel illustrations, receptor scenes, and a new depth-orbit motion path. Add captions, then export PNG, silent WebM video or interactive HTML. Free; no login required.'),
                const SizedBox(height: 12),
                const Text('Cinematic shading adds visual depth; these remain explanatory 2.5D illustrations, not true 3D anatomical models, measured depictions or clinical simulations. Video export requires a compatible browser. Download a project backup to keep your work.'),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () => AppActions.openUrl(context,
                      Uri.base.resolve('/animation-studio/').toString()),
                  icon: const Icon(Icons.animation),
                  label: const Text('Open Animation Studio'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
