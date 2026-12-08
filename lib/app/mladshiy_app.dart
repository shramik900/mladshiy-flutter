import 'package:flutter/material.dart';

import '../features/home/home_screen.dart';

/// Application entry point and the single source of truth for visual styling.
class MladshiyApp extends StatelessWidget {
  const MladshiyApp({super.key});

  static const Color _seed = Color(0xFF368F91);
  static const Color _ink = Color(0xFF24445B);
  static const Color _canvas = Color(0xFFF4F8FC);

  ThemeData _buildTheme({required bool highContrast}) {
    final generated = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: Brightness.light,
      dynamicSchemeVariant: DynamicSchemeVariant.tonalSpot,
    );
    final colors = highContrast
        ? generated.copyWith(
            primary: const Color(0xFF064B5A),
            onPrimary: Colors.white,
            secondary: const Color(0xFF563600),
            onSecondary: Colors.white,
            surface: Colors.white,
            onSurface: const Color(0xFF101820),
            error: const Color(0xFF9C1B12),
            onError: Colors.white,
            outline: const Color(0xFF263746),
            outlineVariant: const Color(0xFF526574),
          )
        : generated.copyWith(
            primary: const Color(0xFF287C83),
            secondary: const Color(0xFF7861B2),
            tertiary: const Color(0xFFE59B36),
            surface: Colors.white,
          );

    final baseText = Typography.material2021().black.apply(
      fontFamily: 'Roboto',
      bodyColor: highContrast ? const Color(0xFF101820) : _ink,
      displayColor: highContrast ? const Color(0xFF101820) : _ink,
    );
    final textTheme = baseText.copyWith(
      headlineLarge: baseText.headlineLarge?.copyWith(fontWeight: FontWeight.w800, height: 1.12),
      headlineMedium: baseText.headlineMedium?.copyWith(fontWeight: FontWeight.w800, height: 1.15),
      headlineSmall: baseText.headlineSmall?.copyWith(fontWeight: FontWeight.w800, height: 1.2),
      titleLarge: baseText.titleLarge?.copyWith(fontWeight: FontWeight.w800),
      titleMedium: baseText.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      bodyLarge: baseText.bodyLarge?.copyWith(height: 1.4),
      bodyMedium: baseText.bodyMedium?.copyWith(height: 1.35),
    );
    final borderColor = highContrast ? const Color(0xFF263746) : const Color(0xFFE0EAF1);
    final radius = BorderRadius.circular(22);

    return ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      scaffoldBackgroundColor: highContrast ? Colors.white : _canvas,
      textTheme: textTheme,
      visualDensity: VisualDensity.standard,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: highContrast ? Colors.white : _canvas,
        foregroundColor: _ink,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: highContrast ? 0 : 1.5,
        shadowColor: const Color(0x14203B50),
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: borderColor, width: highContrast ? 1.8 : 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        border: OutlineInputBorder(borderRadius: radius),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: borderColor, width: highContrast ? 1.8 : 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          side: BorderSide(color: colors.primary.withValues(alpha: .65), width: highContrast ? 1.8 : 1),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.selected) ? colors.primary : null),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      dividerTheme: DividerThemeData(color: colors.outlineVariant.withValues(alpha: .65)),
    );
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Младший',
        debugShowCheckedModeBanner: false,
        theme: _buildTheme(highContrast: false),
        highContrastTheme: _buildTheme(highContrast: true),
        themeMode: ThemeMode.system,
        home: const HomeScreen(),
      );
}
