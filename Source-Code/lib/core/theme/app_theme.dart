import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static const _blue = Color(0xFF2457C5);
  static const _purple = Color(0xFF6842B8);
  static const _ink = Color(0xFF17233F);

  static const _textTheme = TextTheme(
    displaySmall: TextStyle(
      fontSize: 36,
      height: 1.15,
      fontWeight: FontWeight.w700,
    ),
    headlineMedium: TextStyle(
      fontSize: 32,
      height: 1.2,
      fontWeight: FontWeight.w700,
    ),
    headlineSmall: TextStyle(
      fontSize: 28,
      height: 1.2,
      fontWeight: FontWeight.w700,
    ),
    titleLarge: TextStyle(
      fontSize: 24,
      height: 1.25,
      fontWeight: FontWeight.w700,
    ),
    titleMedium: TextStyle(
      fontSize: 21,
      height: 1.3,
      fontWeight: FontWeight.w600,
    ),
    bodyLarge: TextStyle(fontSize: 20, height: 1.45),
    bodyMedium: TextStyle(fontSize: 18, height: 1.45),
    labelLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
  );

  static ThemeData get light {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: _blue,
          brightness: Brightness.light,
        ).copyWith(
          primary: _blue,
          secondary: _purple,
          surface: Colors.white,
          onSurface: _ink,
          onSurfaceVariant: const Color(0xFF46536B),
          primaryContainer: const Color(0xFFE7EEFF),
          onPrimaryContainer: const Color(0xFF15377C),
          secondaryContainer: const Color(0xFFF0E9FF),
          onSecondaryContainer: const Color(0xFF38216F),
        );

    return _buildTheme(
      colorScheme: colorScheme,
      backgroundColor: const Color(0xFFF6F8FD),
      textColor: _ink,
    );
  }

  static ThemeData get dark {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _blue,
      brightness: Brightness.dark,
    ).copyWith(secondary: const Color(0xFFBBA3FF));

    return _buildTheme(
      colorScheme: colorScheme,
      backgroundColor: const Color(0xFF111827),
      textColor: const Color(0xFFF4F6FC),
    );
  }

  static ThemeData get highContrastLight {
    const black = Color(0xFF000000);
    final base = light;
    final colorScheme = base.colorScheme.copyWith(
      primary: const Color(0xFF00266B),
      onPrimary: Colors.white,
      secondary: const Color(0xFF3B075F),
      onSecondary: Colors.white,
      surface: Colors.white,
      onSurface: black,
      onSurfaceVariant: const Color(0xFF202020),
      outline: black,
      outlineVariant: const Color(0xFF454545),
      primaryContainer: Colors.white,
      onPrimaryContainer: const Color(0xFF00266B),
      secondaryContainer: Colors.white,
      onSecondaryContainer: const Color(0xFF3B075F),
    );
    return _withHighContrast(base, colorScheme, Colors.white, black);
  }

  static ThemeData get highContrastDark {
    const white = Color(0xFFFFFFFF);
    final base = dark;
    final colorScheme = base.colorScheme.copyWith(
      primary: const Color(0xFFD8E1FF),
      onPrimary: const Color(0xFF000000),
      secondary: const Color(0xFFEAD8FF),
      onSecondary: const Color(0xFF000000),
      surface: const Color(0xFF000000),
      onSurface: white,
      onSurfaceVariant: const Color(0xFFF2F2F2),
      outline: white,
      outlineVariant: const Color(0xFFCCCCCC),
      primaryContainer: const Color(0xFF111D38),
      onPrimaryContainer: white,
      secondaryContainer: const Color(0xFF2A153D),
      onSecondaryContainer: white,
    );
    return _withHighContrast(base, colorScheme, const Color(0xFF000000), white);
  }

  static ThemeData _withHighContrast(
    ThemeData base,
    ColorScheme colorScheme,
    Color backgroundColor,
    Color borderColor,
  ) {
    return base.copyWith(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: backgroundColor,
      dividerColor: borderColor,
      cardTheme: base.cardTheme.copyWith(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: borderColor, width: 1.5),
        ),
      ),
      appBarTheme: base.appBarTheme.copyWith(
        backgroundColor: backgroundColor,
        foregroundColor: colorScheme.onSurface,
      ),
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required Color backgroundColor,
    required Color textColor,
  }) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: backgroundColor,
      textTheme: _textTheme.apply(
        bodyColor: textColor,
        displayColor: textColor,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 76,
        titleTextStyle: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 24,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(24)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(64),
          textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
    );
  }
}
