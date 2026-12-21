import 'package:material_ui/material_ui.dart';

import '../models/analysis_record.dart';
import '../theme/app_theme.dart';

class HistoryRecordTile extends StatelessWidget {
  final AnalysisRecord record;
  final Future<void> Function(int id) onDelete;

  const HistoryRecordTile({
    super.key,
    required this.record,
    required this.onDelete,
  });

  // Ask for confirmation when the delete icon is tapped.
  Future<bool> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete this analysis?'),
          content: const Text(
            'Are you sure you want to delete this analysis '
            'from your history? This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.negativeRed,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    return confirmed ?? false;
  }

  // Perform deletion and handle possible database errors.
  Future<bool> _deleteRecord(BuildContext context) async {
    final id = record.id;

    if (id == null) return false;

    try {
      await onDelete(id);
      return true;
    } catch (error) {
      debugPrint('Failed to delete history record: $error');

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to delete this analysis.')),
        );
      }

      return false;
    }
  }

  // Used only when the delete icon is tapped.
  Future<void> _handleDelete(BuildContext context) async {
    final confirmed = await _confirmDelete(context);

    if (!confirmed || !context.mounted) return;

    await _deleteRecord(context);
  }

  // Display only the local time.
  String _formatTime(DateTime dateTime) {
    final localTime = dateTime.toLocal();

    final hour = localTime.hour % 12 == 0 ? 12 : localTime.hour % 12;

    final minute = localTime.minute.toString().padLeft(2, '0');
    final period = localTime.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    final isPositive = record.sentiment == 'POSITIVE';

    final sentimentColor = isPositive
        ? AppTheme.positiveGreen
        : AppTheme.negativeRed;

    final sentimentBackground = isPositive
        ? AppTheme.positiveBackground
        : AppTheme.negativeBackground;

    final rawConfidence = record.confidence;

    final confidence = rawConfidence.isFinite
        ? rawConfidence.clamp(0.0, 1.0).toDouble()
        : 0.0;

    return Dismissible(
      key: ValueKey(record.id),
      direction: DismissDirection.endToStart,

      // Swiping left deletes immediately without confirmation.
      confirmDismiss: (_) => _deleteRecord(context),

      background: Container(),

      secondaryBackground: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.only(right: 22),
        decoration: BoxDecoration(
          color: AppTheme.negativeRed,
          borderRadius: BorderRadius.circular(14),
        ),
        alignment: Alignment.centerRight,
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.delete_outline_rounded, color: Colors.white, size: 26),
            SizedBox(height: 4),
            Text(
              'Delete',
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),

      child: Container(
        // Reduced outer spacing and card padding.
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),

        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.borderColor),
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sentiment badge, time and delete button.
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: sentimentBackground,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: sentimentColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        record.sentiment,
                        style: TextStyle(
                          color: sentimentColor,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // Time stays immediately before the delete button.
                Text(
                  _formatTime(record.createdAt),
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 9,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(width: 4),

                // Delete icon stays at the far right.
                IconButton(
                  onPressed: () => _handleDelete(context),
                  icon: const Icon(Icons.delete_outline_rounded),
                  color: AppTheme.textSecondary,
                  iconSize: 18,
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(
                    width: 34,
                    height: 34,
                  ),
                  tooltip: 'Delete analysis',
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Original analyzed text.
            Text(
              record.text,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 12,
                height: 1.45,
              ),
            ),

            const SizedBox(height: 10),

            // Confidence score.
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'CONFIDENCE',
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
                Text(
                  '${(confidence * 100).toStringAsFixed(2)}%',
                  style: TextStyle(
                    color: sentimentColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 5),

            // Confidence progress bar.
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: confidence,
                minHeight: 4,
                backgroundColor: AppTheme.borderColor,
                color: sentimentColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
