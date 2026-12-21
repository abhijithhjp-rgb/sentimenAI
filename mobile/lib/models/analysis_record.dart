class AnalysisRecord {
  final int? id;
  final String text;
  final String sentiment;
  final double confidence;
  final String model;
  final DateTime createdAt;

  const AnalysisRecord({
    this.id,
    required this.text,
    required this.sentiment,
    required this.confidence,
    required this.model,
    required this.createdAt,
  });

  // Convert a SQLite row into an AnalysisRecord object.
  factory AnalysisRecord.fromMap(Map<String, Object?> map) {
    return AnalysisRecord(
      id: map['id'] as int,
      text: map['text'] as String,
      sentiment: map['sentiment'] as String,
      confidence: (map['confidence'] as num).toDouble(),
      model: map['model'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  // Convert an AnalysisRecord object into a SQLite-compatible map.
  Map<String, Object?> toMap({bool includeId = true}) {
    final map = <String, Object?>{
      'text': text,
      'sentiment': sentiment,
      'confidence': confidence,
      'model': model,
      'created_at': createdAt.toIso8601String(),
    };

    if (includeId && id != null) {
      map['id'] = id;
    }

    return map;
  }
}
