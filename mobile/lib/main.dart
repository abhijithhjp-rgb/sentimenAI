import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'screens/analyze_screen.dart';
import 'screens/history_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const SentimentAIMobileApp());
}

class SentimentAIMobileApp extends StatelessWidget {
  const SentimentAIMobileApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SentimentAI',

      debugShowCheckedModeBanner: false,

      theme: AppTheme.lightTheme,

      // Initial screen.
      home: const HomeScreen(),

      // Application navigation routes.
      routes: {
        '/analyze': (context) => const AnalyzeScreen(),
        '/history': (context) => const HistoryScreen(),
      },
    );
  }
}
