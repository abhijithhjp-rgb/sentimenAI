import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/analysis_record.dart';

class HistoryPage {
  final List<AnalysisRecord> records;
  final bool hasMore;

  const HistoryPage({required this.records, required this.hasMore});
}

class DatabaseHelper {
  DatabaseHelper._privateConstructor();

  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static const String _databaseName = 'sentimentai.db';
  static const int _databaseVersion = 1;

  static const String _tableName = 'analyses';

  Future<Database>? _database;

  // Get the database instance.
  Future<Database> get database async {
    final existingDatabase = _database;

    if (existingDatabase != null) {
      return existingDatabase;
    }

    final databaseFuture = _initDatabase();
    _database = databaseFuture;

    try {
      return await databaseFuture;
    } catch (error) {
      _database = null;
      rethrow;
    }
  }

  // Initialize and open the database.
  Future<Database> _initDatabase() async {
    final databaseDirectory = await getDatabasesPath();

    final databasePath = join(databaseDirectory, _databaseName);

    return openDatabase(
      databasePath,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  // Create the analyses table.
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableName (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        text TEXT NOT NULL,
        sentiment TEXT NOT NULL
          CHECK (sentiment IN ('POSITIVE', 'NEGATIVE')),
        confidence REAL NOT NULL
          CHECK (confidence >= 0 AND confidence <= 1),
        model TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  // Insert a new analysis.
  Future<int> insertAnalysis(AnalysisRecord record) async {
    if (record.text.trim().isEmpty) {
      throw ArgumentError('Analysis text cannot be empty');
    }

    if (!['POSITIVE', 'NEGATIVE'].contains(record.sentiment)) {
      throw ArgumentError('Invalid sentiment value');
    }

    if (!record.confidence.isFinite ||
        record.confidence < 0 ||
        record.confidence > 1) {
      throw ArgumentError('Invalid confidence value');
    }

    final db = await database;

    return db.insert(_tableName, record.toMap(includeId: false));
  }

  // Retrieve a single analysis by its ID.
  Future<AnalysisRecord?> getAnalysisById(int id) async {
    final db = await database;

    final results = await db.query(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (results.isEmpty) {
      return null;
    }

    return AnalysisRecord.fromMap(results.first);
  }

  // Retrieve history in pages, newest first.
  Future<HistoryPage> getHistoryPage({int limit = 10, int? lastId}) async {
    if (limit <= 0) {
      throw ArgumentError.value(limit, 'limit');
    }

    final db = await database;

    final results = await db.query(
      _tableName,
      where: lastId == null ? null : 'id < ?',
      whereArgs: lastId == null ? null : [lastId],
      orderBy: 'id DESC',
      limit: limit + 1,
    );

    final hasMore = results.length > limit;

    final pageResults = results.take(limit);

    final records = pageResults
        .map((row) => AnalysisRecord.fromMap(row))
        .toList();

    return HistoryPage(records: records, hasMore: hasMore);
  }

  // Count all saved analyses.
  Future<int> countAnalyses() async {
    final db = await database;

    final result = await db.rawQuery('SELECT COUNT(*) FROM $_tableName');

    return Sqflite.firstIntValue(result) ?? 0;
  }

  // Delete one analysis.
  Future<int> deleteAnalysis(int id) async {
    final db = await database;

    return db.delete(_tableName, where: 'id = ?', whereArgs: [id]);
  }

  // Delete all analyses.
  Future<int> clearHistory() async {
    final db = await database;

    return db.delete(_tableName);
  }

  // Close the database connection.
  Future<void> closeDatabase() async {
    final databaseFuture = _database;

    if (databaseFuture != null) {
      final db = await databaseFuture;

      await db.close();

      _database = null;
    }
  }
}
