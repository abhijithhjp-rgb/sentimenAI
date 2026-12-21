import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openAnalyzeScreen(BuildContext context) {
    Navigator.pushNamed(context, '/analyze');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.warmIvory,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compactWidth = constraints.maxWidth < 380;
            final shortHeight = constraints.maxHeight < 720;

            return SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: 560,
                    minHeight: constraints.maxHeight,
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: compactWidth ? 18 : 26,
                      vertical: compactWidth ? 16 : 20,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildBrand(compact: compactWidth),

                        SizedBox(height: shortHeight ? 24 : 55),

                        _buildIntroduction(context, compact: compactWidth),

                        SizedBox(height: shortHeight ? 24 : 45),

                        _buildStartButton(context),

                        SizedBox(height: shortHeight ? 20 : 30),

                        _buildFooter(),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // Brand header and responsive model badge.
  Widget _buildBrand({required bool compact}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // SentimentAI logo.
        Container(
          width: compact ? 40 : 43,
          height: compact ? 40 : 43,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppTheme.forestGreen,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            'S',
            style: TextStyle(
              color: Colors.white,
              fontSize: compact ? 21 : 23,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),

        const SizedBox(width: 9),

        // Brand name and subtitle.
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'SentimentAI',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppTheme.forestGreen,
                  fontSize: compact ? 16 : 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),

              const SizedBox(height: 2),

              Text(
                'INTELLIGENCE WORKSPACE',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: compact ? 7 : 8,
                  fontWeight: FontWeight.w700,
                  letterSpacing: compact ? 0.7 : 1.1,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 8),

        // Compact model badge, vertically centered with the logo.
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 7 : 9,
            vertical: compact ? 8 : 9,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
            border: Border.all(color: AppTheme.borderColor),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  color: AppTheme.positiveGreen,
                  shape: BoxShape.circle,
                ),
              ),

              const SizedBox(width: 5),

              Text(
                'DISTILBERT · SST-2',
                maxLines: 1,
                style: TextStyle(
                  color: AppTheme.forestGreen,
                  fontSize: compact ? 7 : 8,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Main introductory content.
  Widget _buildIntroduction(BuildContext context, {required bool compact}) {
    return Column(
      children: [
        // Eyebrow label.
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          decoration: BoxDecoration(
            color: AppTheme.softGreen,
            borderRadius: BorderRadius.circular(30),
          ),
          child: const Text(
            'AI-POWERED SENTIMENT ANALYSIS',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppTheme.teal,
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
        ),

        SizedBox(height: compact ? 22 : 28),

        // Decorative illustration.
        Container(
          width: compact ? 92 : 105,
          height: compact ? 92 : 105,
          decoration: BoxDecoration(
            color: AppTheme.softGreen,
            shape: BoxShape.circle,
            border: Border.all(
              color: AppTheme.teal.withValues(alpha: 0.15),
              width: 1.5,
            ),
          ),
          child: Icon(
            Icons.auto_awesome_rounded,
            size: compact ? 42 : 48,
            color: AppTheme.teal,
          ),
        ),

        SizedBox(height: compact ? 24 : 28),

        // Main heading.
        Text(
          'Understand the feeling\nbehind the words.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
            fontSize: compact ? 28 : 32,
            height: 1.2,
            letterSpacing: -1.1,
          ),
        ),

        const SizedBox(height: 16),

        // Description.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            'Transform text into meaningful insights. '
            'Discover whether the sentiment is positive or negative '
            'with AI-powered analysis.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: compact ? 12 : 13,
              height: 1.8,
            ),
          ),
        ),

        SizedBox(height: compact ? 23 : 27),

        // Supported sentiment indicators.
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 10,
          children: [
            _buildSentimentTag(
              'POSITIVE',
              AppTheme.positiveBackground,
              AppTheme.positiveGreen,
              Icons.trending_up_rounded,
            ),
            _buildSentimentTag(
              'NEGATIVE',
              AppTheme.negativeBackground,
              AppTheme.negativeRed,
              Icons.trending_down_rounded,
            ),
          ],
        ),
      ],
    );
  }

  // Reusable sentiment indicator.
  Widget _buildSentimentTag(
    String label,
    Color background,
    Color foreground,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: foreground),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: foreground,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  // Navigate to the Analyze screen.
  Widget _buildStartButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: () => _openAnalyzeScreen(context),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Start analyzing'),
            SizedBox(width: 10),
            Icon(Icons.arrow_forward_rounded, size: 19),
          ],
        ),
      ),
    );
  }

  // Footer information.
  Widget _buildFooter() {
    return Column(
      children: [
        Text(
          'POWERED BY',
          style: TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 8,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
          ),
        ),

        const SizedBox(height: 6),

        const Text(
          'DistilBERT · Hugging Face · PyTorch',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppTheme.forestGreen,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 13),

        const Text(
          'SentimentAI © 2026',
          style: TextStyle(color: AppTheme.textSecondary, fontSize: 9),
        ),
      ],
    );
  }
}
