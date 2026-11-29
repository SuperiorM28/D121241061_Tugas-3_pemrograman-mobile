import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Sistem desain warna berdasarkan rekomendasi UI/UX Pro Max
/// (Environmental Analytics: Fresh Cyan #0891B2 + Clean Emerald #16A34A)
/// dengan rasio kontras teks minimum WCAG AA (4.5:1+).
class AppColors extends ThemeExtension<AppColors> {
  final Color background;
  final Color surface;
  final Color surfaceAlt;
  final Color surfaceElevated;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color accent;
  final Color accentSecondary;
  final Color cta;
  final Color danger;
  final Color warning;
  final Color shadow;

  const AppColors({
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.surfaceElevated,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accent,
    required this.accentSecondary,
    required this.cta,
    required this.danger,
    required this.warning,
    required this.shadow,
  });

  static const light = AppColors(
    background: Color(0xFFF3F9FB), // Sejuk & bersih (turunan #ECFEFF yang lembut di mata)
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFEAF4F7),
    surfaceElevated: Color(0xFFFFFFFF),
    border: Color(0xFFD5E6EC),
    textPrimary: Color(0xFF0F2937), // Kontras > 13:1 di atas putih
    textSecondary: Color(0xFF284B5C), // Kontras > 8.5:1
    textMuted: Color(0xFF475569), // Slate-600: kontras > 7:1 (sesuai standar UI/UX Pro Max)
    accent: Color(0xFF0891B2), // Primary Cyan
    accentSecondary: Color(0xFF0E7490),
    cta: Color(0xFF16A34A), // Clean Green
    danger: Color(0xFFDC2626),
    warning: Color(0xFFD97706),
    shadow: Color(0x120B2534),
  );

  static const dark = AppColors(
    background: Color(0xFF08121A),
    surface: Color(0xFF101F2B),
    surfaceAlt: Color(0xFF172B3A),
    surfaceElevated: Color(0xFF1A3142),
    border: Color(0xFF243E52),
    textPrimary: Color(0xFFF1F8FB),
    textSecondary: Color(0xFFCBDCE4),
    textMuted: Color(0xFF94AEB9), // Kontras > 5.5:1 di atas surface gelap
    accent: Color(0xFF22D3EE), // Secondary Cyan terang untuk dark mode
    accentSecondary: Color(0xFF38BDF8),
    cta: Color(0xFF22C55E),
    danger: Color(0xFFF87171),
    warning: Color(0xFFFBBF24),
    shadow: Color(0x52000000),
  );

  static AppColors of(BuildContext context) {
    final ext = Theme.of(context).extension<AppColors>();
    if (ext != null) return ext;
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }

  @override
  AppColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceAlt,
    Color? surfaceElevated,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? accent,
    Color? accentSecondary,
    Color? cta,
    Color? danger,
    Color? warning,
    Color? shadow,
  }) {
    return AppColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      accent: accent ?? this.accent,
      accentSecondary: accentSecondary ?? this.accentSecondary,
      cta: cta ?? this.cta,
      danger: danger ?? this.danger,
      warning: warning ?? this.warning,
      shadow: shadow ?? this.shadow,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSecondary: Color.lerp(accentSecondary, other.accentSecondary, t)!,
      cta: Color.lerp(cta, other.cta, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
    );
  }
}

class AppTheme {
  /// Fitur angka tabular agar seluruh metrik numerik (AQI, polutan, jam) sejajar presisi.
  static const List<FontFeature> tabularFigures = [
    FontFeature.tabularFigures(),
  ];

  static ThemeData light() => _build(Brightness.light, AppColors.light);
  static ThemeData dark() => _build(Brightness.dark, AppColors.dark);

  static ThemeData _build(Brightness brightness, AppColors c) {
    final isDark = brightness == Brightness.dark;
    final baseScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF0891B2),
      brightness: brightness,
      primary: c.accent,
      secondary: c.cta,
      surface: c.surface,
      error: c.danger,
    );

    final baseText = isDark
        ? Typography.material2021().white
        : Typography.material2021().black;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: baseScheme,
      extensions: <ThemeExtension<dynamic>>[c],
      scaffoldBackgroundColor: c.background,
      dividerColor: c.border,
      splashFactory: InkSparkle.splashFactory,
      textTheme: baseText.apply(
        bodyColor: c.textPrimary,
        displayColor: c.textPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: c.surface,
        foregroundColor: c.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 64,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(44, 44),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? const Color(0xFF1E3648) : const Color(0xFF0F2937),
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }
}
