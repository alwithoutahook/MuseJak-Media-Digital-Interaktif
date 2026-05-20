import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

class AuthHelper {

  // 🔥 GANTI SESUAI IP / EMULATOR
 static String get baseUrl {
  if (kIsWeb) {
    return "http://localhost/musejak_api";
  } else {
    return "http://10.0.2.2/musejak_api";
  }
}

  static const String _keyLoggedInEmail = 'logged_in_email';
  static const String _keyLoggedInName = 'logged_in_name';
  static const String _keyThemeMode = 'theme_mode';
  static const String _keyHighScore = 'high_score';

  // =========================
  // REGISTER
  // =========================
  static Future<bool> register(
    String email,
    String password,
    String fullName,
  ) async {

    try {

      final response = await http.post(
        Uri.parse("$baseUrl/register.php"),
        body: {
          "username": fullName,
          "email": email,
          "password": password,
        },
      );

      print(response.body);

      final data = jsonDecode(response.body);

      return data["success"] == true;

    } catch (e) {

      print(e);
      return false;
    }
  }

  // =========================
  // LOGIN
  // =========================
  static Future<bool> login(
  String email,
  String password,
) async {

  print(email);
  print(password);

  try {

      final response = await http.post(
        Uri.parse("$baseUrl/login.php"),
        body: {
          "email": email,
          "password": password,
        },
      );

      print(response.body);

      final data = jsonDecode(response.body);

      if (data["success"] == true) {

        final prefs =
            await SharedPreferences.getInstance();

        await prefs.setString(
          _keyLoggedInEmail,
          email,
        );

        if (data["username"] != null) {

          await prefs.setString(
            _keyLoggedInName,
            data["username"],
          );
        }

        return true;
      }

      return false;

    } catch (e) {

      print(e);
      return false;
    }
  }

  // =========================
  // LOGOUT
  // =========================
  static Future<void> logout() async {

    final prefs =
        await SharedPreferences.getInstance();

    await prefs.remove(_keyLoggedInEmail);

    await prefs.remove(_keyLoggedInName);
  }

  // =========================
  // CEK LOGIN
  // =========================
  static Future<bool> isLoggedIn() async {

    final prefs =
        await SharedPreferences.getInstance();

    return prefs.containsKey(
      _keyLoggedInEmail,
    );
  }

  // =========================
  // GET EMAIL
  // =========================
  static Future<String?> getLoggedInEmail() async {

    final prefs =
        await SharedPreferences.getInstance();

    return prefs.getString(
      _keyLoggedInEmail,
    );
  }

  // =========================
  // GET USERNAME
  // =========================
  static Future<String> getLoggedInName() async {

    final prefs =
        await SharedPreferences.getInstance();

    return prefs.getString(
          _keyLoggedInName,
        ) ??
        "Guest";
  }

  // =========================
  // UPDATE NAMA
  // =========================
  static Future<void> updateLoggedInName(
    String newName,
  ) async {

    final prefs =
        await SharedPreferences.getInstance();

    await prefs.setString(
      _keyLoggedInName,
      newName,
    );
  }

  // =========================
  // HIGH SCORE
  // =========================
  static Future<int> getHighScore() async {

    final prefs =
        await SharedPreferences.getInstance();

    final email =
        await getLoggedInEmail() ?? '';

    if (email.isEmpty) return 0;

    return prefs.getInt(
          '${_keyHighScore}_$email',
        ) ??
        0;
  }

  static Future<void> saveHighScore(
    int score,
  ) async {

    final prefs =
        await SharedPreferences.getInstance();

    final email =
        await getLoggedInEmail() ?? '';

    if (email.isEmpty) return;

    int current = prefs.getInt(
          '${_keyHighScore}_$email',
        ) ??
        0;

    if (score > current) {

      await prefs.setInt(
        '${_keyHighScore}_$email',
        score,
      );
    }
  }

  // =========================
  // FAVORITES
  // =========================
  static Future<List<String>> getFavorites(
    String email,
  ) async {

    final prefs =
        await SharedPreferences.getInstance();

    return prefs.getStringList(
          'favorites_$email',
        ) ??
        [];
  }

  static Future<void> saveFavorites(
    String email,
    List<String> favorites,
  ) async {

    final prefs =
        await SharedPreferences.getInstance();

    await prefs.setStringList(
      'favorites_$email',
      favorites,
    );
  }

  // =========================
  // DARK MODE
  // =========================
  static Future<bool> isDarkMode() async {

    final prefs =
        await SharedPreferences.getInstance();

    return prefs.getBool(
          _keyThemeMode,
        ) ??
        false;
  }

  static Future<void> setDarkMode(
    bool isDark,
  ) async {

    final prefs =
        await SharedPreferences.getInstance();

    await prefs.setBool(
      _keyThemeMode,
      isDark,
    );
  }
}