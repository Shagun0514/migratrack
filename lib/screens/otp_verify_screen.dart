import 'package:flutter/material.dart';
import 'package:migraineflutter/main_app/app_shell.dart';

class OtpVerifyScreen extends StatefulWidget {
  final String userName;
  final String loginIdentifier;

  const OtpVerifyScreen({
    super.key,
    required this.userName,
    required this.loginIdentifier,
  });

  @override
  State<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends State<OtpVerifyScreen> {
  // --- All your functionality is kept ---
  final _otpController = TextEditingController();
  String? _otpError;

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  // --- Your 6-digit validation logic is kept ---
  void _verifyOtp() {
    final otp = _otpController.text;

    if (otp.length != 6) {
      setState(() {
        _otpError = 'OTP must be exactly 6 digits.';
      });
      return;
    }

    setState(() {
      _otpError = null;
    });

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => AppShell(
          userName: widget.userName,
          userEmail: widget.loginIdentifier,
        ),
      ),
    );
  }
  
  // --- NEW Build Method ---
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final theme = Theme.of(context);

    return Scaffold(
      body: Stack(
        children: [
          // --- 1. Background Gradient (Full Screen) ---
          Image.asset(
            'assets/images/light_blue_gradient_bg.png',
            height: size.height,
            width: size.width,
            fit: BoxFit.cover,
          ),

          // --- 2. Blue Header Curve (Fixed at the top) ---
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Image.asset(
              'assets/images/blue_header_curve.png',
              width: size.width,
              fit: BoxFit.fitWidth, // Prevents stretching
            ),
          ),

          // --- 3. Header Title and Back Button ---
          SafeArea(
            child: Row(
              children: [
                const BackButton(color: Colors.white),
                const SizedBox(width: 10),
                const Text(
                  'Code Verification',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // --- 4. Floating White Card (The Fix) ---
          // This SingleChildScrollView is now separate from the header
          // and padded from the top to "float" it down.
          SingleChildScrollView(
            // This padding pushes the card down from the top
            padding: EdgeInsets.only(
              top: 285, // <-- Adjust this value to move it up or down
              left: 24,
              right: 24,
              bottom: 24,
            ),
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30), // Rounded corners
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // --- "We send a verification code..." text ---
                    Text(
                      'We sent a Verification Code to your email.\nEnter verification code here!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 30),

                    // --- OTP Field ---
                    TextField(
                      controller: _otpController,
                      decoration: InputDecoration(
                        hintText: '– – – – – –',
                        errorText: _otpError,
                      ),
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 10,
                        color: theme.colorScheme.onBackground,
                      ),
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),

                    // --- Time Limit Text ---
                    
                    // --- "Continue" Button ---
                    ElevatedButton(
                      onPressed: _verifyOtp,
                      child: const Text('Continue'),
                    ),
                    const SizedBox(height: 16),

                    // --- "Resend Code" Button ---
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 55),
                        backgroundColor: Colors.white,
                        foregroundColor: theme.primaryColor,
                        side: BorderSide(color: theme.primaryColor),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        // Add resend logic here
                      },
                      child: Text(
                        'Resend Code',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}