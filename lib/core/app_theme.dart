import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double bottomPlayerClearance = 112;
}

class AppRadii {
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 18;
  static const double xl = 24;
  static const double sheet = 28;
  static const double pill = 999;
}

class AppColors {
  // Broadcast studio dark palette
  static const Color darkBg = Color(0xFF090D16);
  static const Color darkSurface = Color(0xFF111726);
  static const Color darkElevated = Color(0xFF1A2235);
  static const Color darkBorder = Color(0xFF24304A);

  // Clean light palette
  static const Color lightBg = Color(0xFFF4F6FB);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightElevated = Color(0xFFEBEEF6);
  static const Color lightBorder = Color(0xFFDCE2EF);

  // Signature accents
  static const Color accent = Color(0xFFFF6B35); // Warm broadcast coral-amber
  static const Color accentSoft = Color(0xFFFF9A62);
  static const Color teal = Color(0xFF00C9A7);
  static const Color liveRed = Color(0xFFFF3B5C);
  static const Color indigo = Color(0xFF6366F1);
  static const Color gold = Color(0xFFF5B700);
  static const Color sky = Color(0xFF0EA5E9);
  static const Color violet = Color(0xFF8B5CF6);
  static const Color rose = Color(0xFFEC4899);
  static const Color emerald = Color(0xFF10B981);

  // Text colors
  static const Color darkTextPrimary = Color(0xFFF1F5F9);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF475569);

  /// Rich dual-stop gradient per media category for consistent visual identity.
  static List<Color> categoryGradient(String category) {
    switch (category.toLowerCase()) {
      case 'quran':
      case 'religion':
        return const [Color(0xFF0F766E), Color(0xFF059669)];
      case 'drama':
        return const [Color(0xFF7C3AED), Color(0xFFC026D3)];
      case 'films':
        return const [Color(0xFFB45309), Color(0xFFDC2626)];
      case 'audio_tv':
        return const [Color(0xFF0284C7), Color(0xFF4F46E5)];
      case 'news':
        return const [Color(0xFFDC2626), Color(0xFF9F1239)];
      case 'sports':
        return const [Color(0xFF16A34A), Color(0xFF0D9488)];
      case 'tarab':
        return const [Color(0xFFD97706), Color(0xFFB45309)];
      case 'music':
        return const [Color(0xFFFF6B35), Color(0xFFE11D48)];
      case 'kids':
        return const [Color(0xFFEC4899), Color(0xFFF59E0B)];
      case 'talk':
        return const [Color(0xFF4F46E5), Color(0xFF0EA5E9)];
      case 'culture':
        return const [Color(0xFF6366F1), Color(0xFF8B5CF6)];
      case 'business':
        return const [Color(0xFF0EA5E9), Color(0xFF1D4ED8)];
      case 'tech':
        return const [Color(0xFF2563EB), Color(0xFF06B6D4)];
      case 'documentary':
        return const [Color(0xFF047857), Color(0xFF0F766E)];
      default:
        return const [Color(0xFFFF6B35), Color(0xFFD63E6C)];
    }
  }

  static Color categoryAccent(String category) => categoryGradient(category).first;

  static IconData categoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'all':
        return Icons.apps_rounded;
      case 'quran':
      case 'religion':
        return Icons.menu_book_rounded;
      case 'drama':
        return Icons.theater_comedy_rounded;
      case 'films':
        return Icons.movie_filter_rounded;
      case 'audio_tv':
        return Icons.settings_input_antenna_rounded;
      case 'news':
        return Icons.newspaper_rounded;
      case 'sports':
        return Icons.sports_soccer_rounded;
      case 'tarab':
        return Icons.album_rounded;
      case 'music':
        return Icons.music_note_rounded;
      case 'kids':
        return Icons.child_care_rounded;
      case 'talk':
        return Icons.forum_rounded;
      case 'culture':
        return Icons.auto_stories_rounded;
      case 'business':
        return Icons.business_center_rounded;
      case 'tech':
        return Icons.memory_rounded;
      case 'documentary':
        return Icons.public_rounded;
      default:
        return Icons.radio_rounded;
    }
  }
}

class AppTheme {
  static TextTheme _buildTextTheme(TextTheme base, Color primary, Color secondary) {
    final fontFamily = GoogleFonts.cairo().fontFamily;
    final applied = base.apply(
      fontFamily: fontFamily,
      bodyColor: primary,
      displayColor: primary,
    );
    return applied.copyWith(
      displaySmall: applied.displaySmall?.copyWith(fontWeight: FontWeight.w900, height: 1.15),
      headlineMedium: applied.headlineMedium?.copyWith(fontWeight: FontWeight.w900, height: 1.2),
      headlineSmall: applied.headlineSmall?.copyWith(fontWeight: FontWeight.w800, height: 1.25),
      titleLarge: applied.titleLarge?.copyWith(fontWeight: FontWeight.w800, fontSize: 20, height: 1.25),
      titleMedium: applied.titleMedium?.copyWith(fontWeight: FontWeight.w800, fontSize: 16, height: 1.3),
      titleSmall: applied.titleSmall?.copyWith(fontWeight: FontWeight.w700, fontSize: 14, height: 1.3),
      bodyLarge: applied.bodyLarge?.copyWith(fontWeight: FontWeight.w600, fontSize: 14.5, height: 1.45),
      bodyMedium: applied.bodyMedium?.copyWith(fontWeight: FontWeight.w500, fontSize: 13.5, height: 1.45),
      bodySmall: applied.bodySmall?.copyWith(color: secondary, fontWeight: FontWeight.w500, fontSize: 12),
      labelLarge: applied.labelLarge?.copyWith(fontWeight: FontWeight.w700, fontSize: 13),
      labelMedium: applied.labelMedium?.copyWith(fontWeight: FontWeight.w700, fontSize: 11.5),
      labelSmall: applied.labelSmall?.copyWith(fontWeight: FontWeight.w700, fontSize: 10),
    );
  }

  static ThemeData dark() {
    final base = ThemeData.dark(useMaterial3: true);
    final textTheme = _buildTextTheme(
      base.textTheme,
      AppColors.darkTextPrimary,
      AppColors.darkTextSecondary,
    );

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.darkBg,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.accent,
        secondary: AppColors.teal,
        surface: AppColors.darkSurface,
        error: AppColors.liveRed,
        onPrimary: Colors.white,
        onSecondary: Color(0xFF06201A),
        onSurface: AppColors.darkTextPrimary,
      ),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkBg,
        foregroundColor: AppColors.darkTextPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
          color: AppColors.darkTextPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkSurface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          side: const BorderSide(color: AppColors.darkBorder, width: 1),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        dividerColor: Colors.transparent,
        indicatorColor: AppColors.accent,
        labelColor: AppColors.accent,
        unselectedLabelColor: AppColors.darkTextSecondary,
        labelStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
        unselectedLabelStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.darkSurface,
        surfaceTintColor: Colors.transparent,
        height: 68,
        indicatorColor: AppColors.accent.withValues(alpha: 0.16),
        indicatorShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelSmall?.copyWith(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? AppColors.accent : AppColors.darkTextSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: selected ? 24 : 22,
            color: selected ? AppColors.accent : AppColors.darkTextSecondary,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkElevated,
        hintStyle: const TextStyle(color: AppColors.darkTextSecondary, fontSize: 13.5),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.darkElevated,
        selectedColor: AppColors.accent,
        labelStyle: textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
        side: const BorderSide(color: AppColors.darkBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.pill)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.darkSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.sheet)),
        ),
      ),
      dividerColor: AppColors.darkBorder,
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.darkElevated,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.md)),
      ),
    );
  }

  static ThemeData light() {
    final base = ThemeData.light(useMaterial3: true);
    final textTheme = _buildTextTheme(
      base.textTheme,
      AppColors.lightTextPrimary,
      AppColors.lightTextSecondary,
    );

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.lightBg,
      colorScheme: const ColorScheme.light(
        primary: AppColors.accent,
        secondary: AppColors.teal,
        surface: AppColors.lightSurface,
        error: AppColors.liveRed,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: AppColors.lightTextPrimary,
      ),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.lightBg,
        foregroundColor: AppColors.lightTextPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
          color: AppColors.lightTextPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.lightSurface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          side: const BorderSide(color: AppColors.lightBorder, width: 1),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        dividerColor: Colors.transparent,
        indicatorColor: AppColors.accent,
        labelColor: AppColors.accent,
        unselectedLabelColor: AppColors.lightTextSecondary,
        labelStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
        unselectedLabelStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.lightSurface,
        surfaceTintColor: Colors.transparent,
        height: 68,
        indicatorColor: AppColors.accent.withValues(alpha: 0.14),
        indicatorShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelSmall?.copyWith(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? AppColors.accent : AppColors.lightTextSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: selected ? 24 : 22,
            color: selected ? AppColors.accent : AppColors.lightTextSecondary,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.lightSurface,
        hintStyle: const TextStyle(color: AppColors.lightTextSecondary, fontSize: 13.5),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          borderSide: const BorderSide(color: AppColors.lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          borderSide: const BorderSide(color: AppColors.lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.lightElevated,
        selectedColor: AppColors.accent,
        labelStyle: textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
        side: const BorderSide(color: AppColors.lightBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.pill)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.lightSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.sheet)),
        ),
      ),
      dividerColor: AppColors.lightBorder,
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.lightTextPrimary,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.md)),
      ),
    );
  }
}
