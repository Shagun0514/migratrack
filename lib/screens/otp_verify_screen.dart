import 'package:flutter/material.dart';
import 'package:migraineflutter/main_app/app_shell.dart';

class OtpVerifyScreen extends StatefulWidget {
  // 1. We now expect the userName
  final String userName;
  final String loginIdentifier; // We still get this, but don't use it here

  // 2. Update the constructor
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
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        // 3. Pass the userName to the AppShell
        builder: (context) => AppShell(userName: widget.userName),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // ... (build method is exactly the same as before)
    final inputDecoration = InputDecoration(
      filled: true,
      fillColor: Colors.grey.withOpacity(0.1),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.red[400]!, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.red[400]!, width: 1.5),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Verify Code'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              Text(
                'Enter the code',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'We\'ve sent a 6-digit code to your device. Please enter it below.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.grey[400],
                    ),
              ),
              const SizedBox(height: 40),
              const Text('6-Digit OTP', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextField(
                controller: _otpController,
                decoration: inputDecoration.copyWith(
                  hintText: 'Enter the code',
                  prefixIcon: const Icon(Icons.password_outlined),
                  errorText: _otpError,
                ),
                keyboardType: TextInputType.number,
                maxLength: 6,
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _verifyOtp,
                child: const Text('Verify & Login', style: TextStyle(fontSize: 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}