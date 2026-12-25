import 'package:flutter/material.dart';
import '../../../core/utils/app_actions.dart';

class BatchPrintCard extends StatelessWidget {
  const BatchPrintCard({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1120),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('BatchPrint — Print multiple PDFs',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                const Text('Select multiple PDF files, arrange their order, and send the selected pages to one print job. The tool processes documents in your browser, without uploads.'),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () => AppActions.openUrl(context,
                      Uri.base.resolve('/batch-print/').toString()),
                  icon: const Icon(Icons.print_outlined),
                  label: const Text('Open BatchPrint'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
