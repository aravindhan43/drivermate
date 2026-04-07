import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_state.dart';
import 'app_shell.dart';
import 'bootstrap/app_bootstrap.dart';

class OwnerDriverApp extends StatefulWidget {
  const OwnerDriverApp({super.key, required this.bootstrap});

  final AppBootstrapResult bootstrap;

  @override
  State<OwnerDriverApp> createState() => _OwnerDriverAppState();
}

class _OwnerDriverAppState extends State<OwnerDriverApp> {
  late final AppState _appState;

  @override
  void initState() {
    super.initState();
    _appState = AppState.seed();
  }

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DriveMate',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(),
      home: AppShell(appState: _appState, bootstrap: widget.bootstrap),
    );
  }

  ThemeData _buildTheme() {
    const canvas = Color(0xFFF4EBDD);
    const ink = Color(0xFF1F2A37);
    const rust = Color(0xFFBB5C37);
    const sand = Color(0xFFFFF9F2);
    const moss = Color(0xFF3F6B5E);
    const gold = Color(0xFFE2A458);

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: rust,
        onPrimary: Colors.white,
        secondary: gold,
        onSecondary: ink,
        error: Color(0xFFB3261E),
        onError: Colors.white,
        surface: sand,
        onSurface: ink,
        primaryContainer: Color(0xFFF0D6C8),
        onPrimaryContainer: ink,
        secondaryContainer: Color(0xFFF8E5CA),
        onSecondaryContainer: ink,
        tertiary: moss,
        onTertiary: Colors.white,
        tertiaryContainer: Color(0xFFD9E8E2),
        onTertiaryContainer: ink,
        surfaceContainerHighest: Color(0xFFF1E3D2),
        onSurfaceVariant: Color(0xFF4D5C5C),
        outline: Color(0xFFD8C8B5),
        outlineVariant: Color(0xFFE8DAC7),
        shadow: Color(0x331F2A37),
        scrim: Color(0x801F2A37),
        inverseSurface: ink,
        onInverseSurface: sand,
        inversePrimary: Color(0xFFFFD4C4),
        surfaceTint: rust,
      ),
      scaffoldBackgroundColor: canvas,
    );

    final bodyText = GoogleFonts.dmSansTextTheme(base.textTheme);

    return base.copyWith(
      textTheme: bodyText.copyWith(
        displayLarge: GoogleFonts.spaceGrotesk(
          fontSize: 46,
          fontWeight: FontWeight.w700,
          color: ink,
          letterSpacing: -1.4,
        ),
        displayMedium: GoogleFonts.spaceGrotesk(
          fontSize: 38,
          fontWeight: FontWeight.w700,
          color: ink,
          letterSpacing: -1.1,
        ),
        headlineLarge: GoogleFonts.spaceGrotesk(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          color: ink,
        ),
        headlineMedium: GoogleFonts.spaceGrotesk(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: ink,
        ),
        titleLarge: GoogleFonts.spaceGrotesk(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: ink,
        ),
        titleMedium: GoogleFonts.spaceGrotesk(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: ink,
        ),
        bodyLarge: GoogleFonts.dmSans(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: ink,
          height: 1.35,
        ),
        bodyMedium: GoogleFonts.dmSans(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: ink.withAlpha(230),
          height: 1.35,
        ),
      ),
      cardTheme: CardThemeData(
        color: sand.withAlpha(224),
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: BorderSide(color: base.colorScheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withAlpha(209),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: base.colorScheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: base.colorScheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: rust, width: 1.4),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        side: BorderSide(color: base.colorScheme.outlineVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: rust,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: GoogleFonts.spaceGrotesk(
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          side: BorderSide(color: base.colorScheme.outline),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      dividerColor: base.colorScheme.outlineVariant,
    );
  }
}
