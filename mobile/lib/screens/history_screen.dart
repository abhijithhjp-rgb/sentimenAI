import 'package:material_ui/material_ui.dart';

import '../database/database_helper.dart';
import '../models/analysis_record.dart';
import '../theme/app_theme.dart';
import '../widgets/history_record_tile.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final ScrollController _scrollController = ScrollController();

  final List<AnalysisRecord> _records = [];

  static const int _pageSize = 10;

  int _totalCount = 0;
  int? _lastId;

  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _isClearing = false;
  bool _hasMore = false;

  String? _error;

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(_onScroll);

    _loadHistory();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();

    super.dispose();
  }

  // Load the first page of history.
  Future<void> _loadHistory({bool showLoading = true}) async {
    if (showLoading) {
      setState(() {
        _isLoading = true;
        _records.clear();
        _lastId = null;
        _hasMore = false;
        _error = null;
      });
    } else {
      setState(() {
        _error = null;
      });
    }

    try {
      final pageFuture = DatabaseHelper.instance.getHistoryPage(
        limit: _pageSize,
      );

      final countFuture = DatabaseHelper.instance.countAnalyses();

      final page = await pageFuture;
      final count = await countFuture;

      if (!mounted) return;

      setState(() {
        _records
          ..clear()
          ..addAll(page.records);

        _totalCount = count;
        _hasMore = page.hasMore;

        _lastId = page.records.isNotEmpty ? page.records.last.id : null;
      });
    } catch (error) {
      debugPrint('Failed to load history: $error');

      if (!mounted) return;

      setState(() {
        _error = 'Unable to load your analysis history.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Detect when the user reaches the bottom.
  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;

    if (position.extentAfter < 250 &&
        !_isLoading &&
        !_isLoadingMore &&
        !_isClearing &&
        _hasMore) {
      _loadMoreHistory();
    }
  }

  // Load the next 10 records.
  Future<void> _loadMoreHistory() async {
    if (_isLoadingMore ||
        _isLoading ||
        _isClearing ||
        !_hasMore ||
        _lastId == null) {
      return;
    }

    setState(() {
      _isLoadingMore = true;
      _error = null;
    });

    try {
      final page = await DatabaseHelper.instance.getHistoryPage(
        limit: _pageSize,
        lastId: _lastId,
      );

      if (!mounted) return;

      setState(() {
        _records.addAll(page.records);

        _hasMore = page.hasMore;

        if (page.records.isNotEmpty) {
          _lastId = page.records.last.id;
        } else {
          _hasMore = false;
        }
      });
    } catch (error) {
      debugPrint('Failed to load more history: $error');

      if (!mounted) return;

      setState(() {
        _error = 'Unable to load more records.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingMore = false;
        });
      }
    }
  }

  // Delete one record from SQLite.
  Future<void> _deleteHistoryRecord(int id) async {
    final deletedCount = await DatabaseHelper.instance.deleteAnalysis(id);

    if (deletedCount == 0) {
      throw StateError('Analysis record was not found.');
    }

    if (!mounted) return;

    setState(() {
      _records.removeWhere((record) => record.id == id);

      _totalCount = (_totalCount - 1).clamp(0, _totalCount);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Analysis deleted successfully.')),
    );

    // Load another page if the displayed list becomes empty.
    if (_records.isEmpty && _hasMore) {
      await _loadMoreHistory();
    }
  }

  // Confirm before clearing all records.
  Future<void> _clearAllHistory() async {
    if (_totalCount == 0 || _isClearing) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Clear all history?'),
          content: const Text(
            'This will permanently delete all your saved '
            'sentiment analyses. This action cannot be undone.',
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
              child: const Text('Clear all'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _isClearing = true;
    });

    try {
      await DatabaseHelper.instance.clearHistory();

      if (!mounted) return;

      setState(() {
        _records.clear();
        _totalCount = 0;
        _lastId = null;
        _hasMore = false;
        _error = null;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('All history cleared.')));
    } catch (error) {
      debugPrint('Failed to clear history: $error');

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Unable to clear history.')));
    } finally {
      if (mounted) {
        setState(() {
          _isClearing = false;
        });
      }
    }
  }

  // Group records under their respective dates.
  List<Object> _buildGroupedItems() {
    final items = <Object>[];

    DateTime? previousDay;

    for (final record in _records) {
      final date = record.createdAt.toLocal();

      final currentDay = DateTime(date.year, date.month, date.day);

      if (previousDay == null || !currentDay.isAtSameMomentAs(previousDay)) {
        items.add(currentDay);
        previousDay = currentDay;
      }

      items.add(record);
    }

    return items;
  }

  // Format the date heading.
  String _formatGroupDate(DateTime date) {
    final now = DateTime.now();

    final today = DateTime(now.year, now.month, now.day);

    final yesterday = today.subtract(const Duration(days: 1));

    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    final formattedDay = '${date.day} ${months[date.month - 1]}';

    if (date.isAtSameMomentAs(today)) {
      return 'Today · $formattedDay';
    }

    if (date.isAtSameMomentAs(yesterday)) {
      return 'Yesterday · $formattedDay';
    }

    return '$formattedDay ${date.year}';
  }

  // Build a date heading.
  Widget _buildDateHeading(DateTime date) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 10),
      child: Row(
        children: [
          Text(
            _formatGroupDate(date),
            style: const TextStyle(
              color: AppTheme.forestGreen,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(child: Divider(color: AppTheme.borderColor, thickness: 1)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.warmIvory,

      appBar: AppBar(title: const Text('Analysis history')),

      body: SafeArea(
        child: Column(
          children: [
            // History heading and actions.
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'YOUR ACTIVITY',
                          style: TextStyle(
                            color: AppTheme.teal,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.3,
                          ),
                        ),

                        const SizedBox(height: 5),

                        Text(
                          '$_totalCount saved '
                          '${_totalCount == 1 ? "analysis" : "analyses"}',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),

                  TextButton.icon(
                    onPressed:
                        _totalCount == 0 ||
                            _isLoading ||
                            _isLoadingMore ||
                            _isClearing
                        ? null
                        : _clearAllHistory,
                    icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                    label: const Text('Clear all'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.negativeRed,
                    ),
                  ),
                ],
              ),
            ),

            // History records.
            Expanded(child: _buildHistoryContent()),
          ],
        ),
      ),
    );
  }

  // Select the correct history display state.
  Widget _buildHistoryContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.teal),
      );
    }

    if (_records.isEmpty && _error != null) {
      return _buildErrorState();
    }

    if (_records.isEmpty) {
      return _buildEmptyState();
    }

    final groupedItems = _buildGroupedItems();

    return RefreshIndicator(
      color: AppTheme.teal,
      onRefresh: () => _loadHistory(showLoading: false),

      child: ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),

        itemCount: groupedItems.length + 1,

        itemBuilder: (context, index) {
          // Pagination footer.
          if (index == groupedItems.length) {
            return _buildPaginationFooter();
          }

          final item = groupedItems[index];

          // Date heading.
          if (item is DateTime) {
            return _buildDateHeading(item);
          }

          // Individual history record.
          final record = item as AnalysisRecord;

          return HistoryRecordTile(
            key: ValueKey(record.id),
            record: record,
            onDelete: _deleteHistoryRecord,
          );
        },
      ),
    );
  }

  // Empty history state.
  Widget _buildEmptyState() {
    return RefreshIndicator(
      color: AppTheme.teal,
      onRefresh: () => _loadHistory(showLoading: false),

      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.45,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(30),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 75,
                      height: 75,
                      decoration: const BoxDecoration(
                        color: AppTheme.softGreen,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.history_rounded,
                        color: AppTheme.teal,
                        size: 35,
                      ),
                    ),

                    const SizedBox(height: 17),

                    Text(
                      'No analysis history yet',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),

                    const SizedBox(height: 7),

                    Text(
                      'Your previous sentiment analyses will '
                      'appear here once you start analyzing text.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Error state with retry.
  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: AppTheme.negativeRed,
              size: 36,
            ),

            const SizedBox(height: 12),

            Text(
              _error!,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),

            const SizedBox(height: 12),

            ElevatedButton(
              onPressed: _loadHistory,
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }

  // Pagination and error footer.
  Widget _buildPaginationFooter() {
    if (_isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 18),
        child: Center(child: CircularProgressIndicator(color: AppTheme.teal)),
      );
    }

    if (_error != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            Text(
              _error!,
              style: const TextStyle(color: AppTheme.negativeRed, fontSize: 11),
            ),

            TextButton(
              onPressed: _hasMore ? _loadMoreHistory : _loadHistory,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (!_hasMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: Text(
            "You've reached the end of your history.",
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 10),
          ),
        ),
      );
    }

    return const SizedBox(height: 15);
  }
}
