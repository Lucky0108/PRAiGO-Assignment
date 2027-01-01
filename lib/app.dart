import 'package:material_ui/material_ui.dart';

import 'screens/feed_screen.dart';

class CampusHangoutsApp extends StatelessWidget {
  const CampusHangoutsApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Campus Hangouts',
    debugShowCheckedModeBanner: false,
    theme: _theme(Brightness.light),
    darkTheme: _theme(Brightness.dark),
    home: const FeedScreen(),
  );

  ThemeData _theme(Brightness brightness) {
    final colors = ColorScheme.fromSeed(
      seedColor: const Color(0xFF1B7F5F),
      tertiary: brightness == Brightness.light
          ? const Color(0xFFB3470B)
          : const Color(0xFFFFB68F),
      brightness: brightness,
    );
    return ThemeData(
      colorScheme: colors,
      scaffoldBackgroundColor: colors.surfaceContainerLow,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surfaceContainerLow,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colors.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: colors.surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
