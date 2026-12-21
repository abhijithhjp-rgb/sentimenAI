import 'package:flutter_test/flutter_test.dart';
import 'package:sentimentai_mobile/main.dart';

void main() {
  testWidgets('SentimentAI home screen launches', (tester) async {
    await tester.pumpWidget(const SentimentAIMobileApp());

    expect(find.text('SentimentAI'), findsOneWidget);

    expect(find.text('Start analyzing'), findsOneWidget);
  });
}
