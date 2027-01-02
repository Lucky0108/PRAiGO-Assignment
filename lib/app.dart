import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'widgets/look.dart';

class CampusHangoutsApp extends StatelessWidget {
  const CampusHangoutsApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Campus Hangouts',
    debugShowCheckedModeBanner: false,
    theme: _theme(),
    home: const HomeScreen(),
  );
}

ThemeData _theme() {
  final colors =
      ColorScheme.fromSeed(
        seedColor: green,
        brightness: Brightness.dark,
      ).copyWith(
        primary: green,
        onPrimary: onGreen,
        surface: night,
        onSurface: cream,
        onSurfaceVariant: muted,
        surfaceContainerHigh: panel,
        outline: line,
        outlineVariant: line,
      );

  final base = ThemeData(colorScheme: colors, fontFamily: appFont);
  TextStyle? heading(TextStyle? style, double size) => style?.copyWith(
    fontSize: size,
    fontWeight: FontWeight.w800,
    height: 1.08,
    letterSpacing: size * -0.035,
    wordSpacing: size * 0.05,
  );
  const bold = TextStyle(fontWeight: FontWeight.w700);
  const buttonText = TextStyle(
    fontFamily: appFont,
    fontWeight: FontWeight.w700,
    fontSize: 15,
  );
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );

  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      headlineLarge: heading(base.textTheme.headlineLarge, 36),
      headlineMedium: heading(base.textTheme.headlineMedium, 30),
      headlineSmall: heading(base.textTheme.headlineSmall, 25),
      titleLarge: heading(base.textTheme.titleLarge, 20),
      titleMedium: base.textTheme.titleMedium?.merge(bold),
      titleSmall: base.textTheme.titleSmall?.merge(bold),
      labelLarge: base.textTheme.labelLarge?.merge(bold),
    ),
    appBarTheme: AppBarTheme(
      centerTitle: false,
      backgroundColor: Colors.transparent,
      scrolledUnderElevation: 0,
      titleTextStyle: heading(base.textTheme.titleLarge, 20),
    ),
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(),
      side: BorderSide.none,
      backgroundColor: panel,
      selectedColor: cream,
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
      labelStyle: TextStyle(
        fontFamily: appFont,
        fontWeight: FontWeight.w600,
        color: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.selected) ? ink : cream,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(88, 46),
        textStyle: buttonText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(88, 46),
        foregroundColor: cream,
        side: const BorderSide(color: muted),
        textStyle: buttonText,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: mint,
        textStyle: buttonText.copyWith(fontSize: 14),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: panel,
      hintStyle: const TextStyle(color: muted),
      border: border(line),
      enabledBorder: border(line),
      focusedBorder: border(mint, 1.5),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: panel,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: panel,
      titleTextStyle: heading(base.textTheme.titleLarge, 20),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: cream,
      contentTextStyle: TextStyle(
        fontFamily: appFont,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      actionTextColor: deepGreen,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(18)),
      ),
    ),
  );
}
