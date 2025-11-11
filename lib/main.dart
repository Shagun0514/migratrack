import 'package:flutter/material.dart';
import 'package:migraineflutter/screens/login_screen.dart'; 

void main() {
  runApp(const MigraTrackApp());
}

class MigraTrackApp extends StatelessWidget {
  const MigraTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    const Color primaryBlue = Color(0xFF4A90E2);
    const Color lightGreyBg = Color(0xFFF9FAFB);
    const Color darkText = Color(0xFF333333);

    return MaterialApp(
      title: 'MigraTrack',
      
      theme: ThemeData(
        fontFamily: 'sans-serif',
        scaffoldBackgroundColor: lightGreyBg,
        primaryColor: primaryBlue,
        colorScheme: const ColorScheme.light(
          primary: primaryBlue,
          secondary: Colors.blueAccent,
          surface: lightGreyBg,
          onSurface: darkText,
        ),
        appBarTheme: const AppBarTheme(
          elevation: 0,
          backgroundColor: lightGreyBg,
          foregroundColor: darkText,
          titleTextStyle: TextStyle(
            color: darkText,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryBlue,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 55),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          hintStyle: TextStyle(color: Colors.grey[400]),
          labelStyle: const TextStyle(color: darkText),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: primaryBlue, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.red, width: 1.5),
          ),
        ),
        cardTheme: const CardThemeData(
          elevation: 1,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
        ), 

        // --- THIS IS THE NEW PART ---
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFF34C759), // Green from your design
          foregroundColor: Colors.white,
          elevation: 4.0,
        ),
        // --- END OF NEW PART ---
      ), 
      
      home: const LoginScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}