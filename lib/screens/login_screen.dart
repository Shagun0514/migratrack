import 'package:flutter/material.dart';
// import 'package:migraineflutter/main_app/app_shell.dart'; // We don't need this here anymore
import 'package:migraineflutter/screens/signup_screen.dart';
import 'package:migraineflutter/screens/otp_screen.dart'; // <-- ADD THIS IMPORT

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // We use the theme's colors
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              // 1. Logo
              Icon(
                Icons.bubble_chart_outlined, // Placeholder for your logo
                size: 60,
                color: colors.primary,
              ),
              const SizedBox(height: 16),

              // 2. Title
              Text(
                'MigraTrack',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              Text(
                'Your #1 Migraine & Headache Tracker',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.grey[400],
                    ),
              ),
              const SizedBox(height: 48),

              // 3. Illustration Placeholder
              Icon(
                Icons.health_and_safety_outlined, // Placeholder for illustration
                size: 150,
                color: colors.secondary,
              ),
              const Spacer(),

              // 4. Sign Up Button
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  // Navigate to the Sign Up Screen
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SignUpScreen(),
                    ),
                  );
                },
                child: const Text('Sign Up', style: TextStyle(fontSize: 18)),
              ),
              const SizedBox(height: 16),

              // 5. Login Link
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Already have an Account? '),
                  TextButton(
                    onPressed: () {
                      // --- THIS IS THE CHANGE ---
                      // Go to the OTP entry screen instead of logging in
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const OtpScreen(),
                        ),
                      );
                    },
                    child: Text(
                      'Login',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: colors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20), // Bottom padding
            ],
          ),
        ),
      ),
    );
  }
}