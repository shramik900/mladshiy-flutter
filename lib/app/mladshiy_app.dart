import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../features/home/home_screen.dart';
import '../shared/session_tracker.dart';
import '../shared/app_language.dart';

/// Application entry point and the single source of truth for visual styling.
class MladshiyApp extends StatelessWidget {
  const MladshiyApp({super.key, this.enable3D = false});

  final bool enable3D;

  static const Color _ink = Color(0xFF29435B);
  static const Color _primary = Color(0xFF35AFA5);
  static const Color _secondary = Color(0xFF8271D5);
  static const Color _coral = Color(0xFFFF987F);

  ThemeData _buildTheme({required bool highContrast}) {
    final colors = ColorScheme.fromSeed(
      seedColor: _primary,
      brightness: Brightness.light,
      dynamicSchemeVariant: DynamicSchemeVariant.tonalSpot,
    ).copyWith(
      primary: highContrast ? const Color(0xFF075C58) : _primary,
      onPrimary: Colors.white,
      secondary: highContrast ? const Color(0xFF493A91) : _secondary,
      onSecondary: Colors.white,
      tertiary: _coral,
      onTertiary: const Color(0xFF40251F),
      surface: Colors.white,
      onSurface: highContrast ? const Color(0xFF101820) : _ink,
      error: const Color(0xFFB63F37),
      onError: Colors.white,
      outline: highContrast ? const Color(0xFF263746) : const Color(0xFFD8E4EF),
      outlineVariant: highContrast ? const Color(0xFF526574) : const Color(0xFFE7EEF5),
    );

    final base = Typography.material2021().black.apply(
      fontFamily: 'Nunito',
      bodyColor: colors.onSurface,
      displayColor: colors.onSurface,
    );
    final text = base.copyWith(
      displayLarge: base.displayLarge?.copyWith(fontWeight: FontWeight.w900, height: 1.08),
      displayMedium: base.displayMedium?.copyWith(fontWeight: FontWeight.w900, height: 1.1),
      headlineLarge: base.headlineLarge?.copyWith(fontWeight: FontWeight.w900, height: 1.12),
      headlineMedium: base.headlineMedium?.copyWith(fontWeight: FontWeight.w900, height: 1.15),
      headlineSmall: base.headlineSmall?.copyWith(fontWeight: FontWeight.w800, height: 1.18),
      titleLarge: base.titleLarge?.copyWith(fontWeight: FontWeight.w800),
      titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w800),
      bodyLarge: base.bodyLarge?.copyWith(height: 1.4),
      bodyMedium: base.bodyMedium?.copyWith(height: 1.35),
    );

    final radius = BorderRadius.circular(24);
    final border = highContrast ? const Color(0xFF263746) : const Color(0xFFE3ECF4);

    return ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      scaffoldBackgroundColor: highContrast ? Colors.white : Colors.transparent,
      textTheme: text,
      visualDensity: VisualDensity.standard,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: highContrast ? Colors.white : Colors.transparent,
        foregroundColor: _ink,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: text.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: highContrast ? 0 : 7,
        shadowColor: const Color(0x2429435B),
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: border, width: highContrast ? 1.8 : 1.15),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: const Color(0xFFFFFEFC),
        surfaceTintColor: Colors.transparent,
        elevation: highContrast ? 0 : 14,
        shadowColor: const Color(0x3329435B),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
          side: BorderSide(color: border, width: highContrast ? 1.8 : 1.2),
        ),
        titleTextStyle: text.titleLarge?.copyWith(color: colors.onSurface),
        contentTextStyle: text.bodyLarge?.copyWith(color: colors.onSurface),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: const Color(0xFFFFFEFC),
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: const Color(0xFFFFFEFC),
        elevation: highContrast ? 0 : 12,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        showDragHandle: true,
        dragHandleColor: const Color(0xFFB8C9D4),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: const Color(0xFFFFFEFC),
        surfaceTintColor: Colors.transparent,
        elevation: highContrast ? 0 : 10,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: border),
        ),
        textStyle: text.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        border: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(52, 56),
          backgroundColor: colors.primary,
          foregroundColor: Colors.white,
          elevation: highContrast ? 0 : 3,
          shadowColor: colors.primary.withValues(alpha: .28),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(52, 54),
          foregroundColor: colors.primary,
          backgroundColor: Colors.white,
          side: BorderSide(color: colors.primary.withValues(alpha: .35), width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: colors.primary,
          backgroundColor: Colors.white.withValues(alpha: .82),
          minimumSize: const Size(46, 46),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? colors.primary : null,
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: colors.primary,
        inactiveTrackColor: colors.primary.withValues(alpha: .16),
        thumbColor: colors.primary,
        overlayColor: colors.primary.withValues(alpha: .12),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: _ink,
        contentTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: ZoomPageTransitionsBuilder(),
          TargetPlatform.iOS: ZoomPageTransitionsBuilder(),
          TargetPlatform.macOS: ZoomPageTransitionsBuilder(),
          TargetPlatform.windows: ZoomPageTransitionsBuilder(),
          TargetPlatform.linux: ZoomPageTransitionsBuilder(),
        },
      ),
      dividerTheme: DividerThemeData(color: colors.outlineVariant),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.primary,
        linearTrackColor: colors.primary.withValues(alpha: .14),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Locale>(
        valueListenable: AppLanguage.locale,
        builder: (context, locale, child) {
          // Flutter's built-in MaterialLocalizations does not include Tatar.
          // Keep the app's own TT translations in AppLanguage, while using
          // Russian for framework-owned labels, tooltips and AppBar controls.
          final materialLocale = locale.languageCode == 'tt'
              ? const Locale('ru')
              : locale;
          return MaterialApp(
        locale: materialLocale,
        supportedLocales: const [Locale('ru'), Locale('tt'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        title: 'Младший',
        debugShowCheckedModeBanner: false,
        theme: _buildTheme(highContrast: false),
        highContrastTheme: _buildTheme(highContrast: true),
        themeMode: ThemeMode.system,
        builder: (context, child) => Stack(
          fit: StackFit.expand,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFEAF8FF),
                    Color(0xFFF5F1FF),
                    Color(0xFFFFF5E9),
                  ],
                ),
              ),
            ),
            const Positioned(
              top: -54,
              right: -34,
              child: _AmbientOrb(size: 190, color: Color(0x3379D7D0)),
            ),
            const Positioned(
              top: 250,
              left: -72,
              child: _AmbientOrb(size: 150, color: Color(0x22A99AEF)),
            ),
            const Positioned(
              bottom: -82,
              right: 24,
              child: _AmbientOrb(size: 210, color: Color(0x22FFB98E)),
            ),
            SessionTracker(child: child ?? const SizedBox.shrink()),
          ],
        ),
        home: HomeScreen(enable3D: enable3D),
          );
        },
      ),
      );
}


/// Soft decorative light pools add depth without requiring image assets.
class _AmbientOrb extends StatelessWidget {
  const _AmbientOrb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: ExcludeSemantics(
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [color, color.withValues(alpha: 0)],
              ),
            ),
          ),
        ),
      );
}
