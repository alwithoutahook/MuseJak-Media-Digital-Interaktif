import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    scaffoldBackgroundColor: const Color(0xFFFDF5E6), // Old Lace / Cream

    colorScheme: const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF4E342E), // Dark Wood Brown
      onPrimary: Colors.white,
      secondary: Color(0xFFD4AF37), // Classic Gold
      onSecondary: Colors.white,
      error: Color(0xFFBA1A1A),
      onError: Colors.white,
      background: Color(0xFFFDF5E6),
      onBackground: Color(0xFF361F1A),
      surface: Color(0xFFFAF3E0), // Parchment
      onSurface: Color(0xFF361F1A),
    ),

    fontFamily: 'Georgia', // Using standard serif for classic feel

    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: Color(0xFF361F1A),
      ),
      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: Color(0xFF361F1A),
      ),
      bodyLarge: TextStyle(
        fontSize: 18,
        color: Color(0xFF4E342E),
      ),
      bodyMedium: TextStyle(
        fontSize: 16,
        color: Color(0xFF504442),
      ),
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFFFDF5E6),
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: Color(0xFF4E342E),
        fontFamily: 'Georgia',
      ),
      iconTheme: IconThemeData(color: Color(0xFF4E342E)),
    ),

    cardTheme: CardThemeData(
      color: const Color(0xFFFAF3E0),
      elevation: 4,
      shadowColor: Colors.black26,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: Color(0xFFD4AF37), width: 0.5),
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF4E342E),
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
        ),
        textStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
    ),
  );

  static ThemeData darkTheme = ThemeData(
    scaffoldBackgroundColor: const Color(0xFF1E1614), // Very Dark Brownish Black

    colorScheme: const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFFD4AF37), // Classic Gold
      onPrimary: Color(0xFF1E1614),
      secondary: Color(0xFFD4AF37),
      onSecondary: Colors.white,
      error: Color(0xFFCF6679),
      onError: Colors.black,
      background: Color(0xFF1E1614),
      onBackground: Color(0xFFFAF3E0),
      surface: Color(0xFF2C201C), // Deep Charcoal Brown
      onSurface: Color(0xFFFAF3E0),
    ),

    fontFamily: 'Georgia',

    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: Color(0xFFFAF3E0),
      ),
      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: Color(0xFFFAF3E0),
      ),
      bodyLarge: TextStyle(
        fontSize: 18,
        color: Color(0xFFFAF3E0),
      ),
      bodyMedium: TextStyle(
        fontSize: 16,
        color: Color(0xFFDCD6CD),
      ),
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF1E1614),
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: Color(0xFFD4AF37),
        fontFamily: 'Georgia',
      ),
      iconTheme: IconThemeData(color: Color(0xFFD4AF37)),
    ),

    cardTheme: CardThemeData(
      color: const Color(0xFF2C201C),
      elevation: 4,
      shadowColor: Colors.black54,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: Color(0xFFD4AF37), width: 0.5),
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFD4AF37),
        foregroundColor: const Color(0xFF1E1614),
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
        ),
        textStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
    ),
  );
}