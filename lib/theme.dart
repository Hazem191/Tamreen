import 'package:flutter/material.dart';

/// Black and orange, the palette from the Tamreen brief.
class C {
  static const Color orange = Color(0xFFF4661F);
  static const Color orangeSoft = Color(0xFFFF8A4C);
  static const Color orangeDeep = Color(0xFFC94A0D);

  static const Color ink = Color(0xFF0C0C0D);
  static const Color ink2 = Color(0xFF151517);
  static const Color ink3 = Color(0xFF1C1C20);
  static const Color line = Color(0xFF2A2A2F);
  static const Color text = Color(0xFFF4F4F5);
  static const Color textDim = Color(0xFF9B9CA2);

  static const Color paper = Color(0xFFF6F6F7);
  static const Color paper2 = Color(0xFFFFFFFF);
  static const Color paperLine = Color(0xFFE4E5E8);
  static const Color paperText = Color(0xFF121214);
  static const Color paperDim = Color(0xFF6C6E75);

  static const Color green = Color(0xFF31C48D);
  static const Color amber = Color(0xFFF5B544);
  static const Color blue = Color(0xFF4C8DFF);
  static const Color violet = Color(0xFF9B7BFF);
  static const Color teal = Color(0xFF2CC4C4);
  static const Color red = Color(0xFFF2555A);

  static const List<Color> series = <Color>[
    orange,
    blue,
    green,
    violet,
    amber,
    teal,
    red,
  ];

  static Color groupColor(String key) {
    switch (key) {
      case 'chest':
        return orange;
      case 'back':
        return blue;
      case 'shoulders':
        return violet;
      case 'biceps':
        return teal;
      case 'triceps':
        return amber;
      case 'legs':
        return green;
      case 'glutes':
        return Color(0xFFE86FA8);
      case 'calves':
        return Color(0xFF7FD1A2);
      case 'core':
        return Color(0xFFFFB03B);
      case 'forearms':
        return Color(0xFFB0B6C0);
      case 'traps':
        return Color(0xFF8AA6FF);
      case 'fullbody':
        return Color(0xFFFF7A5C);
      case 'cardio':
        return red;
    }
    return orange;
  }
}

class AppTheme {
  static ThemeData build(bool dark) {
    final Color bg = dark ? C.ink : C.paper;
    final Color surface = dark ? C.ink2 : C.paper2;
    final Color line = dark ? C.line : C.paperLine;
    final Color text = dark ? C.text : C.paperText;
    final Color dim = dark ? C.textDim : C.paperDim;

    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: C.orange,
      brightness: dark ? Brightness.dark : Brightness.light,
    ).copyWith(
      primary: C.orange,
      onPrimary: Colors.white,
      surface: surface,
      onSurface: text,
      outline: line,
    );

    final TextTheme base = Typography.material2021(platform: TargetPlatform.android)
        .black
        .apply(
          bodyColor: text,
          displayColor: text,
          fontFamily: 'PlexAr',
        );

    return ThemeData(
      useMaterial3: true,
      brightness: dark ? Brightness.dark : Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      canvasColor: bg,
      fontFamily: 'PlexAr',
      textTheme: dark
          ? base
          : Typography.material2021(platform: TargetPlatform.android)
              .black
              .apply(
                bodyColor: text,
                displayColor: text,
                fontFamily: 'PlexAr',
              ),
      splashFactory: InkSparkle.splashFactory,
      dividerColor: line,
      dividerTheme: DividerThemeData(color: line, thickness: 1, space: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: 'PlexAr',
          fontSize: 19,
          fontWeight: FontWeight.w600,
          color: text,
        ),
        iconTheme: IconThemeData(color: text),
      ),
      cardTheme: CardTheme(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: line),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: C.orange,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 52),
          textStyle: const TextStyle(
            fontFamily: 'PlexAr',
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: text,
          side: BorderSide(color: line),
          minimumSize: const Size(0, 48),
          textStyle: const TextStyle(
            fontFamily: 'PlexAr',
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: C.orange,
          textStyle: const TextStyle(
            fontFamily: 'PlexAr',
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: dark ? C.ink3 : Colors.white,
        side: BorderSide(color: line),
        labelStyle: TextStyle(
          fontFamily: 'PlexAr',
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          color: text,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? C.ink3 : Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        hintStyle: TextStyle(color: dim, fontSize: 14),
        labelStyle: TextStyle(color: dim, fontSize: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide(color: line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide(color: line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: C.orange, width: 1.6),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      dialogTheme: DialogTheme(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titleTextStyle: TextStyle(
          fontFamily: 'PlexAr',
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: text,
        ),
        contentTextStyle: TextStyle(
          fontFamily: 'PlexAr',
          fontSize: 14.5,
          height: 1.5,
          color: dim,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: dark ? C.ink2 : C.paper2,
        surfaceTintColor: Colors.transparent,
        indicatorColor: C.orange.withOpacity(dark ? 0.18 : 0.14),
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (Set<WidgetState> s) => TextStyle(
            fontFamily: 'PlexAr',
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: s.contains(WidgetState.selected) ? C.orange : dim,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (Set<WidgetState> s) => IconThemeData(
            size: 23,
            color: s.contains(WidgetState.selected) ? C.orange : dim,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: dark ? C.ink3 : const Color(0xFF232427),
        contentTextStyle: const TextStyle(
          fontFamily: 'PlexAr',
          color: Colors.white,
          fontSize: 14,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: C.orange,
        thumbColor: C.orange,
        inactiveTrackColor: C.line,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: C.orange),
    );
  }
}
