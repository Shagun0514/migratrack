import 'package:flutter/material.dart';
import 'package:migraineflutter/screens/signup_screen.dart';
import 'package:migraineflutter/screens/otp_screen.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          // --- 1. The Gradient Background ---
          Image.asset(
            'assets/images/light_blue_gradient_bg.png',
            height: size.height,
            width: size.width,
            fit: BoxFit.cover,
          ),

          // --- 2. The Content ---
          SafeArea(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(flex: 2),
                  
                  // --- 1. FIX: Logo ---
                  // Replaced the Icon with your Image
                  Image.asset(
                    'assets/images/doctor_logo.png', // <-- Your new logo
                    height: 100, // Adjust size as needed
                  ),
                  const SizedBox(height: 16),
                  
                  // --- 2. FIX: Text ---
                  Text(
                    'MigraTrack', // Using your app's name
                    style: TextStyle(
                      fontFamily: 'MigraTrackFont', // <-- Your custom font
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  
                  const Spacer(flex: 3),

                  // --- Buttons ---
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40.0),
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SignUpScreen(),
                          ),
                        );
                      },
                      child: const Text('Sign Up'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40.0),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Theme.of(context).primaryColor,
                        side: BorderSide(color: Theme.of(context).primaryColor),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const OtpScreen(),
                          ),
                        );
                      },
                      child: const Text('Sign In'),
                    ),
                  ),
                  const Spacer(flex: 1),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}