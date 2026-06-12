import 'package:flutter/material.dart';

import 'route_observer.dart';
import 'screens/main_screen.dart';

void main() {
  runApp(const FreakApp());
}

/// App Freak — registro de treinos de musculação.
class FreakApp extends StatelessWidget {
  const FreakApp({super.key});

  static const _corPrimaria = Color(0xFFFF6B35);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Freak',
      debugShowCheckedModeBanner: false,
      navigatorObservers: [routeObserver],
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212),
        colorScheme: ColorScheme.fromSeed(
          seedColor: _corPrimaria,
          brightness: Brightness.dark,
          primary: _corPrimaria,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF121212),
          elevation: 0,
          centerTitle: false,
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Color(0xFF1A1A1A),
          selectedItemColor: _corPrimaria,
          unselectedItemColor: Colors.white54,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF1E1E1E),
          labelStyle: const TextStyle(color: Colors.white70),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: const MainScreen(),
    );
  }
}
