import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/callout_banner.dart';
import '../../../core/widgets/code_block.dart';
import '../../../data/models/content.dart';
import '../../visualizer/visualizer.dart';

/// Renders one [ConceptCard]: heading + body, plus any embedded animated
/// visualizer, code sample, and callout banner.
class ConceptCardView extends StatelessWidget {
  const ConceptCardView({super.key, required this.card});

  final ConceptCard card;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(card.heading, style: AppType.headingLg),
          const SizedBox(height: AppSpacing.md),
          Text(card.body, style: AppType.bodyMd),
          if (card.visualizer != null) ...[
            const SizedBox(height: AppSpacing.xl),
            AppCard(
              color: AppColors.surfaceDoc,
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Visualizer(id: card.visualizer!),
            ),
          ],
          if (card.code != null) ...[
            const SizedBox(height: AppSpacing.lg),
            CodeBlock(snippet: card.code!),
          ],
          if (card.callout != null) ...[
            const SizedBox(height: AppSpacing.lg),
            CalloutBanner(callout: card.callout!),
          ],
        ],
      ),
    );
  }
}
