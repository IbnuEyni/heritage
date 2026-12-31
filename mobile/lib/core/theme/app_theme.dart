import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // ── Brand ──────────────────────────────────────────────────────
  static const primary      = Color(0xFFC8922A); // Ethiopian amber gold
  static const primaryDeep  = Color(0xFFA67520); // deeper gold
  static const primaryLight = Color(0xFFD4A84E); // lighter gold
  static const primarySoft  = Color(0x1AC8922A); // gold tint bg

  static const secondary    = Color(0xFF2D6A4F); // highland green — matches app icon's forest green
  static const terracotta   = Color(0xFFB85C3A); // Ethiopian clay/pottery
  static const terracottaSoft = Color(0x16B85C3A);

  // ── Dark theme surfaces ────────────────────────────────────────
  static const darkBg       = Color(0xFF0C0A07); // charcoal-black, burnt wood
  static const darkSurface  = Color(0xFF141109); // very dark warm brown
  static const darkCard     = Color(0xFF1C1710); // dark parchment-brown
  static const darkCardElevated = Color(0xFF231E13);
  static const darkBorder   = Color(0xFF2C2418); // warm dark border
  static const darkBorderStrong = Color(0xFF3A3128);
  static const darkDivider  = Color(0xFF221C12);

  // ── Light theme surfaces ───────────────────────────────────────
  static const lightBg      = Color(0xFFFAF5EC); // warm cream/parchment
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightCard    = Color(0xFFFFFDF8); // slightly warm white
  static const lightBorder  = Color(0xFFE8DCC8); // warm beige border
  static const lightDivider = Color(0xFFEFE7D9);

  // ── Text ───────────────────────────────────────────────────────
  static const darkTextPrimary   = Color(0xFFF0E6D3); // warm off-white parchment
  static const darkTextSecondary = Color(0xFFB0A08A); // warm gray
  static const darkTextMuted     = Color(0xFF6E6050); // muted warm brown

  static const lightTextPrimary   = Color(0xFF1E1610); // very dark warm brown
  static const lightTextSecondary = Color(0xFF5C4E3A);
  static const lightTextMuted     = Color(0xFF9A8A78);

  // ── Scrim ──────────────────────────────────────────────────────
  static const scrim       = Color(0x8C0C0A07);
  static const scrimStrong = Color(0xD10C0A07);

  // ── Aliases kept for backward compat ────────────────────────────
  static const gold       = primary;
  static const goldLight  = primaryLight;
  static const parchment  = Color(0xFFF2E8D5); // aged manuscript

  // ── Category colors ────────────────────────────────────────────
  static Color categoryColor(String cat) => switch (cat.toLowerCase()) {
    'culture'        => const Color(0xFFB85C3A), // terracotta
    'education'      => secondary, // highland green
    'economy'        => const Color(0xFFC8922A), // gold
    'infrastructure' => const Color(0xFF4A6A7A), // slate blue
    'events'         => const Color(0xFF7B5EA7), // indigo
    'woreda'         => secondary,
    'faith'          => const Color(0xFF7B5EA7),
    'language'       => const Color(0xFFC8922A),
    'heritage'       => const Color(0xFFB85C3A),
    _                => secondary,
  };

  // ── Hero category colors ───────────────────────────────────────
  static const heroWarrior  = Color(0xFFB85C3A); // terracotta
  static const heroScholar  = Color(0xFFC8922A); // gold
  static const heroLeader   = secondary; // highland green
  static const heroSpiritual= Color(0xFF4A3A6A); // deep indigo
  static const indigo        = Color(0xFF4A3A6A); // alias
}

class AppTheme {
  static TextTheme _textTheme(Color primary, Color secondary, Color muted) {
    return TextTheme(
      displayLarge:   GoogleFonts.playfairDisplay(color: primary, fontWeight: FontWeight.w700, fontSize: 34, letterSpacing: -0.8, height: 1.15),
      displayMedium:  GoogleFonts.playfairDisplay(color: primary, fontWeight: FontWeight.w700, fontSize: 28, letterSpacing: -0.5, height: 1.2),
      displaySmall:   GoogleFonts.playfairDisplay(color: primary, fontWeight: FontWeight.w600, fontSize: 22, letterSpacing: -0.3, height: 1.25),
      headlineMedium: GoogleFonts.playfairDisplay(color: primary, fontWeight: FontWeight.w600, fontSize: 20, height: 1.3),
      headlineSmall:  GoogleFonts.playfairDisplay(color: primary, fontWeight: FontWeight.w600, fontSize: 18, height: 1.3),
      titleLarge:     GoogleFonts.inter(color: primary,   fontWeight: FontWeight.w600, fontSize: 17),
      titleMedium:    GoogleFonts.inter(color: primary,   fontWeight: FontWeight.w600, fontSize: 15),
      titleSmall:     GoogleFonts.inter(color: secondary, fontWeight: FontWeight.w500, fontSize: 13),
      bodyLarge:      GoogleFonts.inter(color: primary,   fontWeight: FontWeight.w400, fontSize: 16, height: 1.75),
      bodyMedium:     GoogleFonts.inter(color: secondary, fontWeight: FontWeight.w400, fontSize: 14, height: 1.65),
      bodySmall:      GoogleFonts.inter(color: muted,     fontWeight: FontWeight.w400, fontSize: 12, height: 1.5),
      labelLarge:     GoogleFonts.inter(color: primary,   fontWeight: FontWeight.w600, fontSize: 13, letterSpacing: 0.3),
      labelMedium:    GoogleFonts.inter(color: secondary, fontWeight: FontWeight.w500, fontSize: 12, letterSpacing: 0.2),
      labelSmall:     GoogleFonts.inter(color: muted,     fontWeight: FontWeight.w600, fontSize: 10, letterSpacing: 1.2),
    );
  }

  static TextStyle ethiopic({double fontSize = 14, Color? color, FontWeight? fontWeight}) {
    return GoogleFonts.notoSerifEthiopic(
      fontSize: fontSize,
      color: color,
      fontWeight: fontWeight ?? FontWeight.w400,
    );
  }

  static ThemeData light({bool ethiopic = false}) {
    const cs = ColorScheme.light(
      primary:     AppColors.primary,
      secondary:   AppColors.secondary,
      surface:     AppColors.lightSurface,
      error:       Color(0xFFB04528),
      onPrimary:   Colors.white,
      onSecondary: Colors.white,
      onSurface:   AppColors.lightTextPrimary,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: cs,
      scaffoldBackgroundColor: AppColors.lightBg,
      textTheme: _textTheme(AppColors.lightTextPrimary, AppColors.lightTextSecondary, AppColors.lightTextMuted),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.lightBg,
        foregroundColor: AppColors.lightTextPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.playfairDisplay(
          color: AppColors.lightTextPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.lightCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.lightBorder),
        ),
        margin: EdgeInsets.zero,
      ),
      dividerTheme: const DividerThemeData(color: AppColors.lightDivider, thickness: 1, space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.lightSurface,
        hintStyle: GoogleFonts.inter(color: AppColors.lightTextMuted, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.lightBorder)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.lightBorder)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.primary),
      iconTheme: const IconThemeData(color: AppColors.lightTextSecondary, size: 22),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
    );
  }

  static ThemeData dark({bool ethiopic = false}) {
    const cs = ColorScheme.dark(
      primary:     AppColors.primaryLight,
      secondary:   AppColors.secondary,
      surface:     AppColors.darkSurface,
      error:       Color(0xFFC0563A),
      onPrimary:   AppColors.darkBg,
      onSecondary: Colors.white,
      onSurface:   AppColors.darkTextPrimary,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: cs,
      scaffoldBackgroundColor: AppColors.darkBg,
      textTheme: _textTheme(AppColors.darkTextPrimary, AppColors.darkTextSecondary, AppColors.darkTextMuted),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkBg,
        foregroundColor: AppColors.darkTextPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.playfairDisplay(
          color: AppColors.darkTextPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.darkBorder),
        ),
        margin: EdgeInsets.zero,
      ),
      dividerTheme: const DividerThemeData(color: AppColors.darkDivider, thickness: 1, space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkCard,
        hintStyle: GoogleFonts.inter(color: AppColors.darkTextMuted, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.darkBorder)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.darkBorder)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primaryLight, width: 1.5)),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.primaryLight),
      iconTheme: const IconThemeData(color: AppColors.darkTextSecondary, size: 22),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.darkBg,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
    );
  }
}

