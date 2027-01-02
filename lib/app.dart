import 'package:material_ui/material_ui.dart';

import 'models/vibe.dart';
import 'screens/home_screen.dart';
import 'widgets/look.dart';

class CampusHangoutsApp extends StatelessWidget {
  const CampusHangoutsApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Campus Hangouts',
    debugShowCheckedModeBanner: false,
    theme: _theme(Brightness.light),
    darkTheme: _theme(Brightness.dark),
    home: const HomeScreen(),
  );

  ThemeData _theme(Brightness brightness) {
    final light = brightness == Brightness.light;
    final accent = light ? ink : Vibe.food.color;
    final onAccent = light ? Colors.white : ink;
    final background = light
        ? const Color(0xFFF5F4FA)
        : const Color(0xFF13101F);

    final colors =
        ColorScheme.fromSeed(
          seedColor: const Color(0xFF6B5BD2),
          brightness: brightness,
        ).copyWith(
          primary: accent,
          onPrimary: onAccent,
          surface: background,
          onSurface: light ? ink : const Color(0xFFF3F0FC),
        );

    final base = ThemeData(colorScheme: colors, fontFamily: 'Figtree');
    TextStyle? display(TextStyle? style, double size) => style?.copyWith(
      fontFamily: displayFont,
      fontSize: size,
      fontWeight: FontWeight.w800,
      height: 1.05,
      letterSpacing: -0.3,
    );
    const bold = TextStyle(fontWeight: FontWeight.w700);

    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        headlineLarge: display(base.textTheme.headlineLarge, 38),
        headlineSmall: display(base.textTheme.headlineSmall, 27),
        titleLarge: display(base.textTheme.titleLarge, 22),
        titleMedium: base.textTheme.titleMedium?.merge(bold),
        titleSmall: base.textTheme.titleSmall?.merge(bold),
        labelLarge: base.textTheme.labelLarge?.merge(bold),
      ),
      appBarTheme: const AppBarTheme(centerTitle: false),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: colors.outlineVariant),
        backgroundColor: background,
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(88, 46),
          textStyle: bold.copyWith(fontFamily: 'Figtree', fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(88, 46),
          textStyle: bold.copyWith(fontFamily: 'Figtree', fontSize: 15),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: accent,
        foregroundColor: onAccent,
        shape: const StadiumBorder(),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: light ? Colors.white : const Color(0xFF1C182B),
        indicatorColor: light ? Vibe.food.color : const Color(0xFF3A3357),
        iconTheme: WidgetStatePropertyAll(
          IconThemeData(color: colors.onSurface),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: light ? Colors.white : const Color(0xFF211C33),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: colors.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: colors.outlineVariant),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: StadiumBorder(),
      ),
    );
  }
}
