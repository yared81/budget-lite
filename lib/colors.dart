import 'package:flutter/material.dart';

/// Simplified color utilities from the budget app
/// Provides consistent theming across the app

Color darken(Color color, [double amount = .1]) {
  assert(amount >= 0 && amount <= 1);
  final hsl = HSLColor.fromColor(color);
  final hslDark = hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));
  return hslDark.toColor();
}

Color lighten(Color color, [double amount = .1]) {
  assert(amount >= 0 && amount <= 1);
  final hsl = HSLColor.fromColor(color);
  final hslLight = hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0));
  return hslLight.toColor();
}

Color lightenPastel(Color color, {double amount = 0.1}) {
  return Color.alphaBlend(
    Colors.white.withOpacity(amount),
    color,
  );
}

Color darkenPastel(Color color, {double amount = 0.1}) {
  return Color.alphaBlend(
    Colors.black.withOpacity(amount),
    color,
  );
}

Color dynamicPastel(
  BuildContext context,
  Color color, {
  double amount = 0.1,
  bool inverse = false,
  double? amountLight,
  double? amountDark,
}) {
  amountLight ??= amount;
  amountDark ??= amount;
  if (amountLight > 1) amountLight = 1;
  if (amountDark > 1) amountDark = 1;
  if (amount > 1) amount = 1;

  if (inverse) {
    if (Theme.of(context).brightness == Brightness.light) {
      return darkenPastel(color, amount: amountDark);
    } else {
      return lightenPastel(color, amount: amountLight);
    }
  } else {
    if (Theme.of(context).brightness == Brightness.light) {
      return lightenPastel(color, amount: amountLight);
    } else {
      return darkenPastel(color, amount: amountDark);
    }
  }
}

class HexColor extends Color {
  static int _getColorFromHex(String? hexColor, Color? defaultColor) {
    try {
      if (hexColor == null) {
        return defaultColor?.value ?? Colors.grey.value;
      }
      hexColor = hexColor.replaceAll("#", "");
      hexColor = hexColor.replaceAll("0x", "");
      if (hexColor.length == 6) {
        hexColor = "FF$hexColor";
      }
      return int.parse(hexColor, radix: 16);
    } catch (e) {
      return Colors.grey.value;
    }
  }

  HexColor(final String? hexColor, {final Color? defaultColor})
      : super(_getColorFromHex(hexColor, defaultColor));
}

String? toHexString(Color? color) {
  if (color == null) return null;
  String valueString = color.value.toRadixString(16);
  return "0x$valueString";
}

/// App theme colors
class AppColors {
  static const Color primary = Color(0xFF5C6BC0);
  static const Color secondary = Color(0xFF7986CB);
  static const Color accent = Color(0xFF536DFE);

  static const Color incomeGreen = Color(0xFF66BB6A);
  static const Color expenseRed = Color(0xFFEF5350);

  static const Color warningOrange = Color(0xFFFFB74D);
  static const Color starYellow = Color(0xFFFFD54F);

  static Color getIncomeColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? const Color(0xFF59A849)
        : const Color(0xFF62CA77);
  }

  static Color getExpenseColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? const Color(0xFFCA5A5A)
        : const Color(0xFFDA7272);
  }

  static Color getLightDarkAccent(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? const Color(0xFFF7F7F7)
        : const Color(0xFF161616);
  }

  static Color getTextLight(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? Colors.black.withOpacity(0.5)
        : Colors.white.withOpacity(0.4);
  }

  static Color getShadowColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? const Color(0x655A5A5A)
        : const Color(0x69BDBDBD);
  }
}

/// Light and dark theme definitions
ThemeData getLightTheme() {
  const Color accentColor = AppColors.primary;
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Avenir',
    fontFamilyFallback: const ['Inter'],
    colorScheme: ColorScheme.fromSeed(
      seedColor: accentColor,
      brightness: Brightness.light,
      surface: lightenPastel(accentColor, amount: 0.91),
    ),
    appBarTheme: AppBarTheme(
      elevation: 0,
      backgroundColor: lightenPastel(accentColor, amount: 0.91),
      foregroundColor: Colors.black87,
    ),
    cardTheme: CardThemeData(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      filled: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    ),
    navigationBarTheme: NavigationBarThemeData(
      elevation: 3,
      indicatorColor: dynamicPastelStatic(accentColor, true, 0.6),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const TextStyle(
            fontFamily: 'Avenir',
            fontSize: 12,
            fontWeight: FontWeight.bold,
          );
        }
        return const TextStyle(
          fontFamily: 'Avenir',
          fontSize: 12,
        );
      }),
    ),
  );
}

ThemeData getDarkTheme() {
  const Color accentColor = AppColors.primary;
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Avenir',
    fontFamilyFallback: const ['Inter'],
    colorScheme: ColorScheme.fromSeed(
      seedColor: accentColor,
      brightness: Brightness.dark,
      surface: darkenPastel(accentColor, amount: 0.92),
    ),
    appBarTheme: AppBarTheme(
      elevation: 0,
      backgroundColor: darkenPastel(accentColor, amount: 0.92),
      foregroundColor: Colors.white,
    ),
    cardTheme: CardThemeData(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      filled: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    ),
    navigationBarTheme: NavigationBarThemeData(
      elevation: 3,
      indicatorColor: dynamicPastelStatic(accentColor, false, 0.4),
    ),
  );
}

/// Static version of dynamicPastel for theme definition
Color dynamicPastelStatic(Color color, bool isLight, double amount) {
  if (isLight) {
    return lightenPastel(color, amount: amount);
  } else {
    return darkenPastel(color, amount: amount);
  }
}

/// Predefined category colors
List<Color> categoryColors = [
  Colors.green.shade400,
  Colors.teal.shade400,
  Colors.cyan.shade400,
  Colors.blue.shade400,
  Colors.indigo.shade400,
  Colors.deepPurple.shade400,
  Colors.purple.shade400,
  Colors.red.shade400,
  Colors.orange.shade400,
  Colors.yellow.shade600,
  Colors.deepOrange.shade400,
  Colors.brown.shade400,
  Colors.grey.shade500,
  Colors.blueGrey.shade400,
];
