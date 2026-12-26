import 'package:flutter/material.dart';
import '../../../core/utils/app_actions.dart';

class RxDetectiveCard extends StatelessWidget {
  const RxDetectiveCard({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1120),
        child: Card(
          color: const Color(0xFF153A35),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Rx Detective — Prescription Safety Case Lab',
                    style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold, color: Color(0xFFE3C87E))),
                const SizedBox(height: 12),
                const Text('Investigate 36 fictional case files across 22 medication safety categories. Find errors, clarify missing information, earn points and learn from each explanation.',
                    style: TextStyle(color: Color(0xFFE8F2EF))),
                const SizedBox(height: 10),
                const Text('Educational simulation only. Not clinical advice or a validated assessment.',
                    style: TextStyle(color: Color(0xFFB8D1C7), fontSize: 12)),
                const SizedBox(height: 20),
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFFE3C87E), foregroundColor: const Color(0xFF18372E)),
                  onPressed: () => AppActions.openUrl(context, Uri.base.resolve('/rx-detective/').toString()),
                  icon: const Icon(Icons.search),
                  label: const Text('Play Rx Detective'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
