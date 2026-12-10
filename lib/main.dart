import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/dragon_ball_provider.dart';
import 'screens/home_screen.dart';
import 'utils/text_utils.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => DragonBallProvider(),
      child: const DragonBallApp(),
    ),
  );
}

class DragonBallApp extends StatelessWidget {
  const DragonBallApp({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = context.watch<DragonBallProvider>().isDarkMode;

    final lightScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFFE67E22),
      brightness: Brightness.light,
      surface: const Color(0xFFF7F8FC),
      surfaceContainerLow: Colors.white,
      surfaceContainerHighest: const Color(0xFFECEFF6),
    );

    final darkScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFFF59E0B),
      brightness: Brightness.dark,
      surface: const Color(0xFF0D1117),
      surfaceContainerLow: const Color(0xFF161D2A),
      surfaceContainer: const Color(0xFF1B2434),
      surfaceContainerHighest: const Color(0xFF243044),
      primary: const Color(0xFFFBBF24),
      onPrimary: const Color(0xFF1A1300),
      secondary: const Color(0xFF38BDF8),
      onSecondary: const Color(0xFF062033),
      outlineVariant: const Color(0xFF2D3A4F),
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: kAppTitle,
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: lightScheme,
        scaffoldBackgroundColor: lightScheme.surface,
        appBarTheme: AppBarTheme(
          backgroundColor: lightScheme.surface,
          surfaceTintColor: Colors.transparent,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: darkScheme,
        scaffoldBackgroundColor: darkScheme.surface,
        appBarTheme: AppBarTheme(
          backgroundColor: darkScheme.surface,
          surfaceTintColor: Colors.transparent,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
