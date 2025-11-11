import 'package:flutter/material.dart';
import 'package:migraineflutter/main_app/app_shell.dart';

class OtpVerifyScreen extends StatefulWidget {
  final String userName;
  final String loginIdentifier; // This is the email or phone

  const OtpVerifyScreen({
    super.key,
    required this.userName,
    required this.loginIdentifier,
  });

  @override
  State<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends State<OtpVerifyScreen> {
  final _otpController = TextEditingController();
  String? _otpError;

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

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

    // --- THIS IS THE FIX ---
    // We now pass BOTH the name and the email/phone
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => AppShell(
          userName: widget.userName,
          userEmail: widget.loginIdentifier, // Pass the email/phone
        ),
      ),
    );
  }

  // --- The build method is unchanged ---
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final theme = Theme.of(context);

    return Scaffold(
      body: Stack(
        children: [
          Image.asset(
            'assets/images/light_blue_gradient_bg.png',
            height: size.height,
            width: size.width,
            fit: BoxFit.cover,
          ),
          Container(
            height: 250,
            width: size.width,
            child: Image.asset(
              'assets/images/blue_header_curve.png',
              fit: BoxFit.cover,
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topLeft,
                  child: BackButton(color: Colors.white),
                ),
                SizedBox(height: 10),
                Text(
                  'Code Verification',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(30.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(height: size.height * 0.1),
                        Text(
                          'We sent a Verification Code to your email.\nEnter verification code here!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[700],
                          ),
                        ),
                        SizedBox(height: 40),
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
                            color: Theme.of(context).colorScheme.onBackground,
                          ),
                          keyboardType: TextInputType.number,
                          maxLength: 6,
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 20),
                        Text(
                          'Time Limit 5 Minutes',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: theme.primaryColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: 40),
                        ElevatedButton(
                          onPressed: _verifyOtp,
                          child: const Text('Continue'),
                        ),
                        SizedBox(height: 16),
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}
