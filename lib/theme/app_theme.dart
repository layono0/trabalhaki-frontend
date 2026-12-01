import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Unified 3-step radius scale (8 / 12 / 16px) shared with trabalhaki-web and DESIGN.md.
class AppRadii {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
}

/// Official unified Trabalhaki light palette (WCAG AA validated, synced with Web CSS tokens).
class AppColors {
  // Core Brand
  static const Color primary = Color(0xFF393BE7);
  static const Color primaryHover = Color(0xFF2D2FD1);
  static const Color primarySoft = Color(0xFFEEF0FD);
  static const Color accent = Color(0xFF280F9F);
  static const Color ink = Color(0xFF12152E);

  // Secondary (Mint — decorative fills use secondary; text/icons ALWAYS use secondaryText)
  static const Color secondary = Color(0xFF86E5A1);
  static const Color secondarySoft = Color(0xFFEAFBF0);
  static const Color secondaryText = Color(0xFF0F6B3A);

  // Neutrals
  static const Color background = Color(0xFFF8F9FC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF2F4FA);
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF4A5370);
  static const Color textHint = Color(0xFF5B6482);
  static const Color border = Color(0xFFE1E6F2);
  static const Color borderStrong = Color(0xFFC6CFE4);

  // Semantic Status
  static const Color error = Color(0xFFB42318);
  static const Color dangerBg = Color(0xFFFEF3F2);
  static const Color dangerBorder = Color(0xFFFECDCA);
  static const Color warning = Color(0xFFA14306);
  static const Color warningBg = Color(0xFFFFFAEB);
  static const Color warningBorder = Color(0xFFFEDF89);

  // Compatibility aliases mapped strictly to official palette
  static const Color gray50 = background;
  static const Color gray100 = surfaceMuted;
  static const Color gray200 = border;
  static const Color gray300 = borderStrong;
  static const Color greenTagBg = secondarySoft;
  static const Color greenTagText = secondaryText;
}

/// Dark mode color tokens synchronized with trabalhaki-web :root[data-theme='dark'].
class AppDarkColors {
  static const Color primary = Color(0xFF5B63FF);
  static const Color primaryHover = Color(0xFF4951F0);
  static const Color primarySoft = Color(0xFF1E2450);
  static const Color accent = Color(0xFFA8AFFF);
  static const Color ink = Color(0xFF0A0D1A);

  static const Color secondary = Color(0xFF86E5A1);
  static const Color secondarySoft = Color(0xFF142E24);
  static const Color secondaryText = Color(0xFF86E5A1);

  static const Color background = Color(0xFF0B0D18);
  static const Color surface = Color(0xFF131729);
  static const Color surfaceMuted = Color(0xFF1B2038);
  static const Color textPrimary = Color(0xFFF1F4FC);
  static const Color textSecondary = Color(0xFFAAB3D1);
  static const Color textHint = Color(0xFF8590B3);
  static const Color border = Color(0xFF262D4B);
  static const Color borderStrong = Color(0xFF374169);

  static const Color error = Color(0xFFF87171);
  static const Color dangerBg = Color(0xFF33181C);
  static const Color dangerBorder = Color(0xFF662930);
  static const Color warning = Color(0xFFFBBF24);
  static const Color warningBg = Color(0xFF302612);
  static const Color warningBorder = Color(0xFF664D19);
}

/// Reactive semantic palette attached to ThemeData so every widget adapts to Light & Dark modes.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  final bool isDark;
  final Color primary;
  final Color primaryHover;
  final Color primarySoft;
  final Color accent;
  final Color ink;
  final Color heading;
  final Color secondary;
  final Color secondarySoft;
  final Color secondaryText;
  final Color background;
  final Color surface;
  final Color surfaceMuted;
  final Color textPrimary;
  final Color textSecondary;
  final Color textHint;
  final Color border;
  final Color borderStrong;
  final Color error;
  final Color dangerBg;
  final Color dangerBorder;
  final Color warning;
  final Color warningBg;
  final Color warningBorder;

  const AppPalette({
    required this.isDark,
    required this.primary,
    required this.primaryHover,
    required this.primarySoft,
    required this.accent,
    required this.ink,
    required this.heading,
    required this.secondary,
    required this.secondarySoft,
    required this.secondaryText,
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.textPrimary,
    required this.textSecondary,
    required this.textHint,
    required this.border,
    required this.borderStrong,
    required this.error,
    required this.dangerBg,
    required this.dangerBorder,
    required this.warning,
    required this.warningBg,
    required this.warningBorder,
  });

  static const AppPalette light = AppPalette(
    isDark: false,
    primary: AppColors.primary,
    primaryHover: AppColors.primaryHover,
    primarySoft: AppColors.primarySoft,
    accent: AppColors.accent,
    ink: AppColors.ink,
    heading: AppColors.ink,
    secondary: AppColors.secondary,
    secondarySoft: AppColors.secondarySoft,
    secondaryText: AppColors.secondaryText,
    background: AppColors.background,
    surface: AppColors.surface,
    surfaceMuted: AppColors.surfaceMuted,
    textPrimary: AppColors.textPrimary,
    textSecondary: AppColors.textSecondary,
    textHint: AppColors.textHint,
    border: AppColors.border,
    borderStrong: AppColors.borderStrong,
    error: AppColors.error,
    dangerBg: AppColors.dangerBg,
    dangerBorder: AppColors.dangerBorder,
    warning: AppColors.warning,
    warningBg: AppColors.warningBg,
    warningBorder: AppColors.warningBorder,
  );

  static const AppPalette dark = AppPalette(
    isDark: true,
    primary: AppDarkColors.primary,
    primaryHover: AppDarkColors.primaryHover,
    primarySoft: AppDarkColors.primarySoft,
    accent: AppDarkColors.accent,
    ink: AppDarkColors.ink,
    heading: AppDarkColors.textPrimary,
    secondary: AppDarkColors.secondary,
    secondarySoft: AppDarkColors.secondarySoft,
    secondaryText: AppDarkColors.secondaryText,
    background: AppDarkColors.background,
    surface: AppDarkColors.surface,
    surfaceMuted: AppDarkColors.surfaceMuted,
    textPrimary: AppDarkColors.textPrimary,
    textSecondary: AppDarkColors.textSecondary,
    textHint: AppDarkColors.textHint,
    border: AppDarkColors.border,
    borderStrong: AppDarkColors.borderStrong,
    error: AppDarkColors.error,
    dangerBg: AppDarkColors.dangerBg,
    dangerBorder: AppDarkColors.dangerBorder,
    warning: AppDarkColors.warning,
    warningBg: AppDarkColors.warningBg,
    warningBorder: AppDarkColors.warningBorder,
  );

  static AppPalette of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<AppPalette>() ??
        (theme.brightness == Brightness.dark ? dark : light);
  }

  @override
  AppPalette copyWith({
    bool? isDark,
    Color? primary,
    Color? primaryHover,
    Color? primarySoft,
    Color? accent,
    Color? ink,
    Color? heading,
    Color? secondary,
    Color? secondarySoft,
    Color? secondaryText,
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? textPrimary,
    Color? textSecondary,
    Color? textHint,
    Color? border,
    Color? borderStrong,
    Color? error,
    Color? dangerBg,
    Color? dangerBorder,
    Color? warning,
    Color? warningBg,
    Color? warningBorder,
  }) {
    return AppPalette(
      isDark: isDark ?? this.isDark,
      primary: primary ?? this.primary,
      primaryHover: primaryHover ?? this.primaryHover,
      primarySoft: primarySoft ?? this.primarySoft,
      accent: accent ?? this.accent,
      ink: ink ?? this.ink,
      heading: heading ?? this.heading,
      secondary: secondary ?? this.secondary,
      secondarySoft: secondarySoft ?? this.secondarySoft,
      secondaryText: secondaryText ?? this.secondaryText,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textHint: textHint ?? this.textHint,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      error: error ?? this.error,
      dangerBg: dangerBg ?? this.dangerBg,
      dangerBorder: dangerBorder ?? this.dangerBorder,
      warning: warning ?? this.warning,
      warningBg: warningBg ?? this.warningBg,
      warningBorder: warningBorder ?? this.warningBorder,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      isDark: t < 0.5 ? isDark : other.isDark,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryHover: Color.lerp(primaryHover, other.primaryHover, t)!,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      heading: Color.lerp(heading, other.heading, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      secondarySoft: Color.lerp(secondarySoft, other.secondarySoft, t)!,
      secondaryText: Color.lerp(secondaryText, other.secondaryText, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textHint: Color.lerp(textHint, other.textHint, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      error: Color.lerp(error, other.error, t)!,
      dangerBg: Color.lerp(dangerBg, other.dangerBg, t)!,
      dangerBorder: Color.lerp(dangerBorder, other.dangerBorder, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningBg: Color.lerp(warningBg, other.warningBg, t)!,
      warningBorder: Color.lerp(warningBorder, other.warningBorder, t)!,
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get colors => AppPalette.of(this);
}

class AppTheme {
  static ThemeData get lightTheme => _buildTheme(AppPalette.light, Brightness.light);

  static ThemeData get darkTheme => _buildTheme(AppPalette.dark, Brightness.dark);

  static ThemeData _buildTheme(AppPalette palette, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final baseTheme = isDark ? ThemeData.dark(useMaterial3: true) : ThemeData.light(useMaterial3: true);
    final baseTextTheme = GoogleFonts.plusJakartaSansTextTheme(baseTheme.textTheme);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: palette.background,
      extensions: [palette],
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: palette.primary,
        onPrimary: Colors.white,
        secondary: palette.secondary,
        onSecondary: AppColors.ink,
        surface: palette.surface,
        onSurface: palette.textPrimary,
        onSurfaceVariant: palette.textSecondary,
        error: palette.error,
        onError: isDark ? AppColors.ink : Colors.white,
        outline: palette.borderStrong,
        outlineVariant: palette.border,
        surfaceContainerHighest: palette.surfaceMuted,
      ),
      textTheme: baseTextTheme.apply(
        bodyColor: palette.textPrimary,
        displayColor: palette.heading,
      ),
      dividerTheme: DividerThemeData(
        color: palette.border,
        thickness: 1,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          side: BorderSide(color: palette.border),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: palette.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(48, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: palette.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(48, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 50),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          foregroundColor: palette.textPrimary,
          backgroundColor: palette.surface,
          side: BorderSide(color: palette.borderStrong),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: palette.primary,
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.sm),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.surface,
        hintStyle: TextStyle(
          color: palette.textHint,
          fontSize: 14,
        ),
        labelStyle: TextStyle(
          color: palette.textSecondary,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        prefixIconColor: palette.textSecondary,
        suffixIconColor: palette.textSecondary,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: palette.borderStrong),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: palette.borderStrong),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: palette.primary, width: 1.75),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: palette.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: palette.error, width: 1.75),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: palette.surface,
        side: BorderSide(color: palette.borderStrong),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.sm),
        ),
        selectedColor: palette.secondarySoft,
        labelStyle: TextStyle(
          fontSize: 14,
          color: palette.textPrimary,
          fontWeight: FontWeight.w500,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: palette.primarySoft,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? (isDark ? palette.accent : palette.primary)
                : palette.textSecondary,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: 22,
            color: states.contains(WidgetState.selected)
                ? (isDark ? palette.accent : palette.primary)
                : palette.textSecondary,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? palette.surfaceMuted : AppColors.ink,
        contentTextStyle: TextStyle(
          color: isDark ? palette.textPrimary : Colors.white,
          fontSize: 14,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          side: isDark ? BorderSide(color: palette.borderStrong) : BorderSide.none,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: palette.background,
        foregroundColor: palette.heading,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
    );
  }
}
