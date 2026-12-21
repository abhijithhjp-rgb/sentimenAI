import 'package:material_ui/material_ui.dart';

import '../widgets/analysis_result_card.dart';
import '../database/database_helper.dart';
import '../models/analysis_record.dart';
import '../models/sentiment_result.dart';
import '../services/sentiment_api_service.dart';
import '../theme/app_theme.dart';

const List<String> _examples = [
  "I absolutely love this product. It exceeded all my expectations!",
  "The service was disappointing and the quality was terrible.",
];

class AnalyzeScreen extends StatefulWidget {
  const AnalyzeScreen({super.key});

  @override
  State<AnalyzeScreen> createState() => _AnalyzeScreenState();
}

class _AnalyzeScreenState extends State<AnalyzeScreen> {
  final TextEditingController _textController = TextEditingController();
  final SentimentApiService _api = SentimentApiService();
  int _resultReloadKey = 0;

  bool _isAnalyzing = false;

  SentimentResult? _result;

  String _analyzedText = '';
  String? _error;

  int _historyCount = 0;

  @override
  void initState() {
    super.initState();
    _loadHistoryCount();
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _loadHistoryCount() async {
    try {
      final count = await DatabaseHelper.instance.countAnalyses();

      if (!mounted) return;

      setState(() {
        _historyCount = count;
      });
    } catch (error) {
      debugPrint('Failed to load history count: $error');
    }
  }

  Future<void> _analyzeText() async {
    final submittedText = _textController.text.trim();

    if (submittedText.isEmpty) {
      setState(() {
        _error = 'Please enter some text to analyze.';
        _result = null;
        _analyzedText = '';
      });
      return;
    }
    // Reuse the previous result if the text hasn't changed.
    if (submittedText == _analyzedText && _result != null) {
      setState(() {
        _isAnalyzing = true;
      });

      setState(() {
        _resultReloadKey++;
        _isAnalyzing = false;
      });

      return;
    }

    setState(() {
      _isAnalyzing = true;
      _error = null;
      _result = null;
      _analyzedText = '';
    });

    try {
      final result = await _api.analyzeText(submittedText);

      if (!mounted) return;

      setState(() {
        _result = result;
        _analyzedText = submittedText;
      });

      try {
        final record = AnalysisRecord(
          text: submittedText,
          sentiment: result.sentiment,
          confidence: result.confidence,
          model: result.model,
          createdAt: DateTime.now().toUtc(),
        );
        await DatabaseHelper.instance.insertAnalysis(record);
        await _loadHistoryCount();
      } catch (databaseError) {
        debugPrint('Failed to save analysis: $databaseError');

        if (mounted) {
          _showMessage('Analysis completed, but could not save it to history.');
        }
      }
    } on ApiException catch (error) {
      if (!mounted) return;

      setState(() {
        _error = error.message;
      });
    } catch (error) {
      debugPrint('Analysis failed: $error');

      if (!mounted) return;

      setState(() {
        _error = 'Something went wrong. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isAnalyzing = false;
        });
      }
    }
  }

  void _useExample(String example) {
    setState(() {
      _textController.text = example;
      _error = null;
    });
  }

  void _clearText() {
    setState(() {
      _textController.clear();
      _result = null;
      _analyzedText = '';
      _error = null;
    });
  }

  Future<void> _openHistory() async {
    await Navigator.pushNamed(context, '/history');

    if (!mounted) return;

    await _loadHistoryCount();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.warmIvory,

      appBar: AppBar(
        backgroundColor: AppTheme.warmIvory,
        surfaceTintColor: AppTheme.warmIvory,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 62,

        // Use a smaller, predictable space for the back button.
        automaticallyImplyLeading: false,
        leadingWidth: 44,
        leading: IconButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppTheme.forestGreen,
            size: 25,
          ),
        ),

        titleSpacing: 0,

        // Brand and History now share one compact horizontal row.
        title: Row(
          children: [
            Container(
              width: 35,
              height: 35,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppTheme.forestGreen,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'S',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),

            const SizedBox(width: 8),

            // The brand name gets the remaining available space.
            const Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SentimentAI',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppTheme.forestGreen,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                  SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'INTELLIGENCE WORKSPACE',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 7,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.7,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 7),

            // Compact History button.
            InkWell(
              onTap: _openHistory,
              borderRadius: BorderRadius.circular(25),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: AppTheme.borderColor),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.history_rounded,
                      color: AppTheme.forestGreen,
                      size: 16,
                    ),
                    const SizedBox(width: 5),
                    const Text(
                      'History',
                      style: TextStyle(
                        color: AppTheme.forestGreen,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (_historyCount > 0) ...[
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.softGreen,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _historyCount > 99 ? '99+' : '$_historyCount',
                          style: const TextStyle(
                            color: AppTheme.positiveGreen,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
        ),
      ),

      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650),
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Use less horizontal padding on narrow phones.
                final horizontalPadding = constraints.maxWidth < 380
                    ? 14.0
                    : 20.0;

                return SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: 16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 8),

                      const Text(
                        'AI-POWERED SENTIMENT ANALYSIS',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppTheme.teal,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.5,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        'Analyze your text',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),

                      const SizedBox(height: 7),

                      Text(
                        'Discover the feeling behind your words.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),

                      const SizedBox(height: 25),

                      _buildInputPanel(),

                      const SizedBox(height: 20),

                      _buildResultPanel(),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputPanel() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppTheme.borderColor),
        boxShadow: [
          BoxShadow(
            color: AppTheme.forestGreen.withValues(alpha: 0.035),
            blurRadius: 18,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '01 / INPUT',
            style: TextStyle(
              color: AppTheme.teal,
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.3,
            ),
          ),

          const SizedBox(height: 7),

          Text('Your text', style: Theme.of(context).textTheme.titleLarge),

          const SizedBox(height: 5),

          Text(
            'Enter a review, thought or feedback.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),

          const SizedBox(height: 18),

          TextField(
            controller: _textController,
            enabled: !_isAnalyzing,
            minLines: 5,
            maxLines: 7,
            keyboardType: TextInputType.multiline,
            onChanged: (_) {
              // Rebuild on every change so the character count stays current.
              setState(() {
                _error = null;
              });
            },
            decoration: const InputDecoration(
              hintText: 'Start typing or paste your text here...',
              alignLabelWithHint: true,
            ),
          ),

          const SizedBox(height: 8),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${_textController.text.length} characters',
                style: Theme.of(context).textTheme.bodySmall,
              ),

              if (_textController.text.isNotEmpty)
                TextButton(
                  onPressed: _isAnalyzing ? null : _clearText,
                  child: const Text('Clear text'),
                ),
            ],
          ),

          if (_error != null) ...[
            const SizedBox(height: 8),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: AppTheme.negativeBackground,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    color: AppTheme.negativeRed,
                    size: 17,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _error!,
                      style: const TextStyle(
                        color: AppTheme.negativeRed,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 15),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isAnalyzing ? null : _analyzeText,
              icon: _isAnalyzing
                  ? const SizedBox(
                      width: 17,
                      height: 17,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.auto_awesome_rounded),
              label: Text(
                _isAnalyzing ? 'Analyzing text...' : 'Analyze sentiment',
              ),
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'TRY AN EXAMPLE',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),

          const SizedBox(height: 9),

          // Keep both examples on one line with equal widths.
          Row(
            children: [
              Expanded(
                child: _buildExampleButton(
                  label: 'Positive review',
                  example: _examples[0],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildExampleButton(
                  label: 'Negative review',
                  example: _examples[1],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildExampleButton({required String label, required String example}) {
    return OutlinedButton(
      onPressed: _isAnalyzing ? null : () => _useExample(example),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
        textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(label, maxLines: 1, softWrap: false),
      ),
    );
  }

  Widget _buildResultPanel() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '02 / INSIGHTS',
            style: TextStyle(
              color: AppTheme.teal,
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.3,
            ),
          ),

          const SizedBox(height: 7),

          Text(
            'Analysis result',
            style: Theme.of(context).textTheme.titleLarge,
          ),

          const SizedBox(height: 5),

          Text(
            'Your sentiment prediction will appear here.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),

          const SizedBox(height: 22),

          if (_isAnalyzing)
            _buildLoadingState()
          else if (_result != null)
            AnalysisResultCard(
              result: _result!,
              key: ValueKey(_resultReloadKey),
              analyzedText: _analyzedText,
            )
          else
            _buildEmptyState(),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 35),
      child: Center(
        child: Column(
          children: [
            CircularProgressIndicator(color: AppTheme.teal),
            SizedBox(height: 18),
            Text(
              'Analyzing your text',
              style: TextStyle(
                color: AppTheme.forestGreen,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 6),
            Text(
              'Our AI model is examining your words.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 30),
      child: Center(
        child: Column(
          children: [
            Container(
              width: 76,
              height: 76,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppTheme.softGreen,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                size: 34,
                color: AppTheme.teal,
              ),
            ),

            const SizedBox(height: 17),

            const Text(
              'Insights start here.',
              style: TextStyle(
                color: AppTheme.forestGreen,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Enter your text and run an analysis. '
              'Your AI-powered results will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 11,
                height: 1.6,
              ),
            ),

            const SizedBox(height: 16),

            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: [
                _sentimentTag(
                  'POSITIVE',
                  AppTheme.positiveBackground,
                  AppTheme.positiveGreen,
                ),
                _sentimentTag(
                  'NEGATIVE',
                  AppTheme.negativeBackground,
                  AppTheme.negativeRed,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _sentimentTag(String label, Color background, Color foreground) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: 9,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
