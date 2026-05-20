import 'dart:io';
import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'pages/main_page.dart';
import 'pages/login_page.dart';
import 'data/auth_helper.dart';
import 'data/user_data.dart';
import 'data/favorite_data.dart';
import 'data/museum_data.dart';

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (X509Certificate cert, String host, int port) => true;
  }
}

void main() async {
  HttpOverrides.global = MyHttpOverrides();
  WidgetsFlutterBinding.ensureInitialized();
  bool loggedIn = await AuthHelper.isLoggedIn();
  bool isDark = await AuthHelper.isDarkMode();
  if (loggedIn) {
    userName = await AuthHelper.getLoggedInName();
    quizHighScore = await AuthHelper.getHighScore();
    
    // Load favorites
    String? email = await AuthHelper.getLoggedInEmail();
    if (email != null) {
      final favNames = await AuthHelper.getFavorites(email);
      favoriteList = museumList.where((m) => favNames.contains(m.name)).toList();
    }
  }
  runApp(MyApp(isLoggedIn: loggedIn, isDarkMode: isDark));
}

class MyApp extends StatefulWidget {
  final bool isLoggedIn;
  final bool isDarkMode;
  const MyApp({super.key, required this.isLoggedIn, required this.isDarkMode});

  static late _MyAppState _state;
  static void setDarkMode(BuildContext context, bool isDark) {
    _state.setDark(isDark);
  }

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late bool _isDark;

  @override
  void initState() {
    super.initState();
    _isDark = widget.isDarkMode;
    MyApp._state = this;
  }

  void setDark(bool isDark) {
    setState(() {
      _isDark = isDark;
    });
    AuthHelper.setDarkMode(isDark);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MuseJak',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
      home: widget.isLoggedIn ? const MainPage() : const LoginPage(),
    );
  }
}