import 'package:material_ui/material_ui.dart';
import 'package:plant_lover/app/theme/app_theme.dart';

/// Displays concise photo capture tips for both AI scans and manual selection.
class CaptureGuidanceCard extends StatelessWidget {
  const CaptureGuidanceCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: AppTokens.surfaceMuted,
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.spaceLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.lightbulb_outline,
                  color: AppTokens.forestPrimary,
                  size: 20,
                ),
                const SizedBox(width: AppTokens.spaceSm),
                Expanded(
                  child: Text(
                    'Photo tips & plant identification',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.spaceSm),
            const _TipRow(
              text: 'Use bright, even natural light and avoid strong window backlighting',
            ),
            const _TipRow(
              text: 'Capture clear leaf surfaces, stems, visible soil, or damaged spots',
            ),
            const _TipRow(
              text: 'Fill any known plant name, location light, or care notes below for sharper AI diagnosis',
            ),
            const _TipRow(
              text: 'If you don\'t know the species yet, leave it unknown and scan the photo alone',
            ),
            const SizedBox(height: AppTokens.spaceSm),
            Text(
              'After adding a photo, tap "Analyze photo with AI" (using your API key in Settings) to get identification, health observations, and maintenance suggestions.',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _TipRow extends StatelessWidget {
  const _TipRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(fontWeight: FontWeight.w600)),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}
