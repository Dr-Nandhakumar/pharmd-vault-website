import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/app_actions.dart';

class LatestArticles extends StatelessWidget {
  const LatestArticles({super.key});

  static const _articles = [
    _Article(
      'Artificial Intelligence in Clinical Pharmacy Practice',
      'Evidence Based Review Draft',
      'assets/documents/publications/review-drafts/AI_in_Clinical_Pharmacy_Practice_Review_Draft.pdf',
    ),
    _Article(
      'Recent Advances in Pharmacovigilance',
      'Evidence Based Review Draft',
      'assets/documents/publications/review-drafts/Recent_Advances_in_Pharmacovigilance_Review_Draft.pdf',
    ),
    _Article(
      'Role of Clinical Pharmacists in ICU',
      'Evidence Based Review Draft',
      'assets/documents/publications/review-drafts/Role_of_Clinical_Pharmacists_in_ICU_Review_Draft.pdf',
    ),
    _Article(
      'Clinical Case Report on Heart Failure',
      'Demo Training Only',
      'assets/documents/publications/demo-training/Simulated_Heart_Failure_Case_Report_Demo.pdf',
    ),
    _Article(
      'Clinical Case Report on Organophosphate Poisoning',
      'Demo Training Only',
      'assets/documents/publications/demo-training/Simulated_Organophosphate_Poisoning_Case_Report_Demo.pdf',
    ),
    _Article(
      'Medication Safety and Pharmacovigilance in Hospitals',
      'Demo Training Only',
      'assets/documents/publications/demo-training/Simulated_Medication_Safety_and_Pharmacovigilance_Demo.pdf',
    ),
    _Article(
      'Clinical Pharmacy Research at Hospital Discharge',
      'Demo Training Only',
      'assets/documents/publications/demo-training/Simulated_Clinical_Pharmacy_Research_Demo.pdf',
    ),
    _Article(
      'Pharmacology Concentration Response Research',
      'Demo Training Only',
      'assets/documents/publications/demo-training/Simulated_Pharmacology_Research_Demo.pdf',
    ),
    _Article(
      'Pharmaceutical Chemistry Analytical Method Validation',
      'Demo Training Only',
      'assets/documents/publications/demo-training/Simulated_Pharmaceutical_Chemistry_Research_Demo.pdf',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 80),
      child: Column(
        children: [
          Text(
            'Publication Library',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 42),
          const _IndustrialPharmacyNotesCard(),
          const SizedBox(height: 28),
          ..._articles.map(
            (article) => Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: _ArticleCard(article: article),
            ),
          ),
        ],
      ),
    );
  }
}

class _IndustrialPharmacyNotesCard extends StatelessWidget {
  const _IndustrialPharmacyNotesCard();

  static const _units = [
    _StudyUnit(
      'IP I · Unit I: Preformulation (Word notes)',
      'assets/documents/publications/industrial-pharmacy/Industrial_Pharmacy_I_Unit_I_Preformulation.docx',
    ),
    _StudyUnit(
      'IP I · Unit I: Preformulation (Slides)',
      'assets/documents/publications/industrial-pharmacy/Industrial_Pharmacy_I_Unit_I_Preformulation_Presentation.pptx',
    ),
    _StudyUnit(
      'IP I · Unit II: Tablets and Liquid Orals (Word notes)',
      'assets/documents/publications/industrial-pharmacy/Industrial_Pharmacy_I_Unit_II_Tablets_Liquid_Orals.docx',
    ),
    _StudyUnit(
      'IP I · Unit II: Tablets and Liquid Orals (Slides)',
      'assets/documents/publications/industrial-pharmacy/Industrial_Pharmacy_I_Unit_II_Tablets_Liquid_Orals_Presentation.pptx',
    ),
    _StudyUnit(
      'IP I · Unit III: Capsules (Word notes)',
      'assets/documents/publications/industrial-pharmacy/Industrial_Pharmacy_I_Unit_III_Capsules_Notes.docx',
    ),
    _StudyUnit(
      'IP I · Unit III: Capsules (Slides)',
      'assets/documents/publications/industrial-pharmacy/Industrial_Pharmacy_I_Unit_III_Capsules_Presentation.pptx',
    ),
    _StudyUnit(
      'IP II · Unit I: Pilot Plant Scale-Up (Word notes)',
      'assets/documents/publications/industrial-pharmacy/Industrial_Pharmacy_II_Unit_I_Pilot_Plant_Scale_Up.docx',
    ),
    _StudyUnit(
      'IP II · Unit I: Pilot Plant Scale-Up (Slides)',
      'assets/documents/publications/industrial-pharmacy/Industrial_Pharmacy_II_Unit_I_Pilot_Plant_Scale_Up_Presentation.pptx',
    ),
    _StudyUnit(
      'IP II · Unit II: Technology Transfer (Word notes)',
      'assets/documents/publications/industrial-pharmacy/Industrial_Pharmacy_II_Unit_II_Technology_Transfer.docx',
    ),
    _StudyUnit(
      'IP II · Unit II: Technology Transfer (Slides)',
      'assets/documents/publications/industrial-pharmacy/Industrial_Pharmacy_II_Unit_II_Technology_Transfer_Presentation.pptx',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'INDUSTRIAL PHARMACY · STUDY NOTES',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Industrial Pharmacy I & II: Unit Notes and Presentations',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              'Author: Dr. Hudson Philip',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            Text(
              'Five Word note files and five slide decks covering preformulation, tablets and liquid orals, capsules, pilot plant scale-up, and technology transfer.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 20),
            LayoutBuilder(
              builder: (context, constraints) {
                final buttonWidth = constraints.maxWidth < 680
                    ? constraints.maxWidth
                    : (constraints.maxWidth - 12) / 2;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: _units
                      .map(
                        (unit) => SizedBox(
                          width: buttonWidth,
                          child: _StudyUnitButton(unit: unit),
                        ),
                      )
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StudyUnitButton extends StatelessWidget {
  const _StudyUnitButton({required this.unit});

  final _StudyUnit unit;

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonalIcon(
      onPressed: () => AppActions.previewWebsiteAsset(context, unit.assetPath),
      icon: const Icon(Icons.visibility_outlined),
      label: Text(
        'Preview ${unit.title}',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      style: FilledButton.styleFrom(alignment: Alignment.centerLeft),
    );
  }
}

class _ArticleCard extends StatelessWidget {
  const _ArticleCard({required this.article});

  final _Article article;

  @override
  Widget build(BuildContext context) {
    final isDemo = article.category == 'Demo Training Only';
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: (isDemo ? Colors.orange : AppColors.primary)
                    .withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                article.category,
                style: TextStyle(
                  color: isDemo ? Colors.deepOrange : AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              article.title,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text('Author: Dr. K. Nandhakumar'),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: () =>
                  AppActions.openWebsiteAsset(context, article.assetPath),
              icon: const Icon(Icons.download),
              label: const Text('Open PDF'),
            ),
          ],
        ),
      ),
    );
  }
}

class _StudyUnit {
  const _StudyUnit(this.title, this.assetPath);

  final String title;
  final String assetPath;
}

class _Article {
  const _Article(this.title, this.category, this.assetPath);

  final String title;
  final String category;
  final String assetPath;
}

