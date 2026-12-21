import 'package:material_ui/material_ui.dart';

import '../models/sentiment_result.dart';
import '../theme/app_theme.dart';

class AnalysisResultCard extends StatelessWidget {
  final SentimentResult result;
  final String analyzedText;

  const AnalysisResultCard({
    super.key,
    required this.result,
    required this.analyzedText,
  });

  @override
  Widget build(BuildContext context) {
    final isPositive = result.isPositive;

    final sentimentColor = isPositive
        ? AppTheme.positiveGreen
        : AppTheme.negativeRed;

    final sentimentBackground = isPositive
        ? AppTheme.positiveBackground
        : AppTheme.negativeBackground;

    final rawConfidence = result.confidence;

    final confidence = rawConfidence.isFinite
        ? rawConfidence.clamp(0.0, 1.0).toDouble()
        : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Analysis status.
        const Row(
          children: [
            Icon(
              Icons.check_circle_rounded,
              color: AppTheme.positiveGreen,
              size: 15,
            ),
            SizedBox(width: 6),
            Text(
              'ANALYSIS COMPLETE',
              style: TextStyle(
                color: AppTheme.positiveGreen,
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
              ),
            ),
          ],
        ),

        const SizedBox(height: 17),

        // Sentiment prediction.
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            color: sentimentBackground,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Row(
            children: [
              Icon(
                isPositive
                    ? Icons.trending_up_rounded
                    : Icons.trending_down_rounded,
                color: sentimentColor,
                size: 30,
              ),

              const SizedBox(width: 12),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'DETECTED SENTIMENT',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 3),

                  Text(
                    result.sentiment,
                    style: TextStyle(
                      color: sentimentColor,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Confidence score.
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0.0, end: confidence),
          duration: const Duration(milliseconds: 1200),
          curve: Curves.easeOutCubic,
          builder: (context, animatedConfidence, child) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'MODEL CONFIDENCE',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),

                    Text(
                      '${(animatedConfidence * 100).toStringAsFixed(2)}%',
                      style: TextStyle(
                        color: sentimentColor,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 9),

                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: animatedConfidence,
                    minHeight: 8,
                    backgroundColor: AppTheme.borderColor,
                    color: sentimentColor,
                  ),
                ),
              ],
            );
          },
        ),

        const Text(
          "The confidence score represents the model's output, "
          "not a guarantee of correctness.",
          style: TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 10,
            height: 1.5,
          ),
        ),

        const SizedBox(height: 20),

        const Divider(color: AppTheme.borderColor),

        const SizedBox(height: 14),

        // Original analyzed text.
        const Text(
          'ANALYZED TEXT',
          style: TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 9,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
          ),
        ),

        const SizedBox(height: 7),

        Text(
          analyzedText,
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 12,
            height: 1.6,
          ),
        ),

        const SizedBox(height: 18),

        // Model information.
        const Text(
          'POWERED BY',
          style: TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 9,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
          ),
        ),

        const SizedBox(height: 6),

        Text(
          result.model,
          style: const TextStyle(
            color: AppTheme.forestGreen,
            fontSize: 10,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}
