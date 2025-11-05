import 'package:flutter/material.dart';
import 'package:migraineflutter/screens/otp_verify_screen.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  // 1. Add a controller for the name
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  // 2. Add error variables for each section
  String? _nameError;
  String? _authError;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _sendOtp() {
    final name = _nameController.text;
    final email = _emailController.text;
    final phone = _phoneController.text;

    // 3. Reset errors
    setState(() {
      _nameError = null;
      _authError = null;
    });

    // 4. Validation logic
    bool hasError = false;

    if (name.isEmpty) {
      setState(() {
        _nameError = 'Name is a mandatory field.';
      });
      hasError = true;
    }

    if (email.isEmpty && phone.isEmpty) {
      setState(() {
        _authError = 'Please enter an email OR a phone number.';
      });
      hasError = true;
    }

    if (email.isNotEmpty && phone.isNotEmpty) {
      setState(() {
        _authError = 'Please enter only one field, not both.';
      });
      hasError = true;
    }

    if (hasError) {
      return; // Stop here if any errors
    }

    // 5. If valid, pass the name and identifier to the next screen
    final String loginIdentifier = email.isNotEmpty ? email : phone;
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OtpVerifyScreen(
          userName: name,
          loginIdentifier: loginIdentifier,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final inputDecoration = InputDecoration(
      filled: true,
      fillColor: Colors.grey.withOpacity(0.1),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Login with OTP'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ... (Header text is the same)
              const SizedBox(height: 20),
              Text(
                'Enter your details',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'We\'ll send a one-time password to your email or phone.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.grey[400],
                    ),
              ),
              const SizedBox(height: 40),

              // --- 6. NEW: Name Field ---
              const Text('Name', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextField(
                controller: _nameController,
                decoration: inputDecoration.copyWith(
                  hintText: 'Enter your name',
                  prefixIcon: const Icon(Icons.person_outline),
                  errorText: _nameError, // Show name error
                ),
                keyboardType: TextInputType.name,
              ),
              const SizedBox(height: 20),

              // --- Email Field ---
              const Text('Email', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextField(
                controller: _emailController,
                decoration: inputDecoration.copyWith(
                  hintText: 'Enter your email',
                  prefixIcon: const Icon(Icons.email_outlined),
                ),
                keyboardType: TextInputType.emailAddress,
              ),

              // --- Separator ---
              // ... (Separator code is the same)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20.0),
                child: Row(
                  children: [
                    Expanded(child: Divider(color: Colors.grey[700])),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      child: Text(
                        'OR',
                        style: TextStyle(color: Colors.grey[400]),
                      ),
                    ),
                    Expanded(child: Divider(color: Colors.grey[700])),
                  ],
                ),
              ),

              // --- Phone Number Field ---
              const Text('Phone Number', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextField(
                controller: _phoneController,
                decoration: inputDecoration.copyWith(
                  hintText: 'Enter your phone number',
                  prefixIcon: const Icon(Icons.phone_outlined),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 20),

              // 7. NEW: Auth Error Message
              if (_authError != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 20.0),
                  child: Text(
                    _authError!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.red[400],
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),

              // --- Send OTP Button ---
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _sendOtp,
                child: const Text('Send OTP', style: TextStyle(fontSize: 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}