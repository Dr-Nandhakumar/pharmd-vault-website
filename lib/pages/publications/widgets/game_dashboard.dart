import 'package:flutter/material.dart';
import '../../../core/utils/app_actions.dart';

class GameDashboard extends StatelessWidget {
  const GameDashboard({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
    child: Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 1120),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Game Dashboard', style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('Explore, investigate and challenge your knowledge.'),
        const SizedBox(height: 16),
        LayoutBuilder(builder: (context, constraints) {
          final width = constraints.maxWidth >= 880 ? (constraints.maxWidth - 32) / 3 :
              constraints.maxWidth >= 550 ? (constraints.maxWidth - 16) / 2 : constraints.maxWidth;
          return Wrap(spacing: 16, runSpacing: 16, children: [
            _game(context, width, Icons.lock_open, 'Research Escape Room', 'Seven investigations · 35 challenges', 'Enter Escape Room', '/research-escape/', const Color(0xFF673A7B)),
            _game(context, width, Icons.bolt, 'Neuro Rush', 'Eight memory, focus and logic challenges', 'Play Neuro Rush', '/neuro-rush/', const Color(0xFF1C4C84)),
            _game(context, width, Icons.search, 'Rx Detective', '36 fictional prescription safety cases', 'Play Rx Detective', '/rx-detective/', const Color(0xFF153A35)),
          ]);
        }),
        const SizedBox(height: 8),
        Text('Educational simulations only; scores are not medical or accredited assessments.',
          style: Theme.of(context).textTheme.bodySmall),
      ]),
    )),
  );

  Widget _game(BuildContext context, double width, IconData icon, String name, String subtitle,
      String button, String path, Color background) => SizedBox(
        width: width,
        child: Card(
          margin: EdgeInsets.zero,
          color: background,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              CircleAvatar(backgroundColor: const Color(0xFFE3C87E), foregroundColor: const Color(0xFF18372E), child: Icon(icon)),
              const SizedBox(height: 12),
              Text(name, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(subtitle, style: const TextStyle(color: Color(0xFFE3E8E6), fontSize: 13)),
              const SizedBox(height: 18),
              SizedBox(width: double.infinity, child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: const Color(0xFFE3C87E), foregroundColor: const Color(0xFF18372E)),
                onPressed: () => AppActions.openUrl(context, Uri.base.resolve(path).toString()),
                child: Text(button, textAlign: TextAlign.center),
              )),
            ]),
          ),
        ),
      );
}
