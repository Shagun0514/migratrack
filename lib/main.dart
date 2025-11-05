import 'package:flutter/material.dart';
// CHANGE 1: We no longer import AppShell here
// import 'package:migraineflutter/main_app/app_shell.dart'; 

// CHANGE 2: We import the new login screen
import 'package:migraineflutter/screens/login_screen.dart';

void main() {
  runApp(const MigraTrackApp());
}

class MigraTrackApp extends StatelessWidget {
  const MigraTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MigraTrack',
      theme: ThemeData.dark().copyWith(
        // Using your theme colors from the screenshot (typo fixed)
        primaryColor: const Color(0xFF8F82BE),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF8F82BE), // Main purple
          secondary: Color(0xFF9370DB), // Lighter purple for FAB
          onPrimary: Colors.white,
          onSecondary: Colors.white,
        ),
        scaffoldBackgroundColor: const Color(0xFF1F1F1F), // Dark background
        appBarTheme: const AppBarTheme(
          elevation: 0,
          backgroundColor: Colors.transparent, // Transparent app bar
        ),
        cardColor: const Color(0xFF2C2C2E), // Card color from your design
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF8F82BE),
            foregroundColor: Colors.white,
          ),
        ),
      ),

      // CHANGE 3: The app's 'home' is now the LoginScreen
      home: const LoginScreen(),
      
      debugShowCheckedModeBanner: false,
    );
  }
}