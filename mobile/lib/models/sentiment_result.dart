class SentimentResult {
  final String sentiment;
  final double confidence;
  final String model;

  const SentimentResult({
    required this.sentiment,
    required this.confidence,
    required this.model,
  });

  // Convert the JSON response into a Dart object.
  factory SentimentResult.fromJson(Map<String, dynamic> json) {
    return SentimentResult(
      sentiment: json['sentiment'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      model: json['model'] as String,
    );
  }

  // Convenience getter for the UI.
  bool get isPositive => sentiment == 'POSITIVE';

  // Convert the model confidence into a percentage.
  double get confidencePercentage => confidence * 100;
}
