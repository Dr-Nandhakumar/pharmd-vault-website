import 'package:flutter/material.dart';

import '../../core/widgets/footer.dart';
import '../../core/widgets/navbar.dart';

import 'widgets/publications_hero.dart';
import 'widgets/featured_publications.dart';
import 'widgets/publication_categories.dart';
import 'widgets/latest_articles.dart';
import 'widgets/submission_process.dart';
import 'widgets/publication_guidelines_card.dart';
import 'widgets/indexing_section.dart';
import 'widgets/certificates_section.dart';
import 'widgets/faq_section.dart';
import 'widgets/submit_article_cta.dart';
import 'widgets/anatomy_atlas_card.dart';
import 'widgets/hap_course_card.dart';
import 'widgets/slides_studio_card.dart';
import 'widgets/research_escape_card.dart';
import 'widgets/rx_detective_card.dart';
import 'widgets/game_dashboard.dart';
import 'widgets/neuro_rush_card.dart';
import 'widgets/batch_print_card.dart';
import 'widgets/animation_studio_card.dart';
import 'widgets/knowledge_galaxy_card.dart';
import 'widgets/innovation_portfolio_card.dart';

class PublicationsPage extends StatelessWidget {
  const PublicationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const Navbar(currentIndex: 2),

      endDrawer: Navbar.buildMobileDrawer(context, currentIndex: 2),

      body: const SingleChildScrollView(
        child: Column(
          children: [
            // Hero
            PublicationsHero(),
            GameDashboard(),

            // Featured Publications
            FeaturedPublications(),
            InnovationPortfolioCard(),
            HapCourseCard(),

            // Interactive educational tool
            AnatomyAtlasCard(),
            SlidesStudioCard(),
            NeuroRushCard(),
            BatchPrintCard(),
            ResearchEscapeCard(),
            RxDetectiveCard(),
            AnimationStudioCard(),
            KnowledgeGalaxyCard(),

            // Categories
            PublicationCategories(),

            // Latest Articles
            LatestArticles(),

            // Submission Process
            SubmissionProcess(),

            // Publication Guidelines
            PublicationGuidelinesCard(),

            // Indexing
            IndexingSection(),

            // Certificates
            CertificatesSection(),

            // FAQ
            FAQSection(),

            // Submit CTA
            SubmitArticleCTA(),

            // Footer
            Footer(),
          ],
        ),
      ),
    );
  }
}
