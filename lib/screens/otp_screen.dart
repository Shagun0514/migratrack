import 'package:flutter/material.dart';
import 'package:migraineflutter/screens/otp_verify_screen.dart';
import 'package:intl_phone_field/intl_phone_field.dart'; // 1. Import new package

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController(); // For the 10-digit part

  String? _nameError;
  String? _emailError; // 2. Add email error
  String? _phoneError; // 3. Add phone error

  String _fullPhoneNumber = ''; // To store the full number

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

    // 4. Reset errors
    setState(() {
      _nameError = null;
      _emailError = null;
      _phoneError = null;
    });

    bool hasError = false;

    // --- 5. New Validation Logic ---
    if (name.isEmpty) {
      setState(() { _nameError = 'Name is a mandatory field.'; });
      hasError = true;
    }

    // Email/Phone validation
    if (email.isEmpty && phone.isEmpty) {
      setState(() { _emailError = 'Please enter an email OR a phone number.'; });
      hasError = true;
    } else if (email.isNotEmpty && phone.isNotEmpty) {
      setState(() { _emailError = 'Please enter only one field, not both.'; });
      hasError = true;
    }
    // Check email format
    else if (email.isNotEmpty && !email.endsWith('@gmail.com')) {
      setState(() { _emailError = 'Must be a valid @gmail.com address.'; });
      hasError = true;
    }
    // Check phone format
    else if (phone.isNotEmpty && phone.length != 10) {
      setState(() { _phoneError = 'Number must be 10 digits.'; });
      hasError = true;
    }

    if (hasError) return; // Stop if any errors

    // 6. If valid, pass to next screen
    final String loginIdentifier = email.isNotEmpty ? email : _fullPhoneNumber;
    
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

              // --- Name Field ---
              const Text('Name', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextField(
                controller: _nameController,
                decoration: inputDecoration.copyWith(
                  hintText: 'Enter your name',
                  prefixIcon: const Icon(Icons.person_outline),
                  errorText: _nameError,
                ),
                keyboardType: TextInputType.name,
              ),
              const SizedBox(height: 20),

              // --- 7. UPDATED: Email Field (with error) ---
              const Text('Email', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextField(
                controller: _emailController,
                decoration: inputDecoration.copyWith(
                  hintText: 'Enter your email',
                  prefixIcon: const Icon(Icons.email_outlined),
                  errorText: _emailError,
                ),
                keyboardType: TextInputType.emailAddress,
              ),

              // --- Separator ---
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

              // --- 8. NEW: Phone Number Field ---
              const Text('Phone Number', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              IntlPhoneField(
                controller: _phoneController,
                decoration: inputDecoration.copyWith(
                  hintText: 'Phone Number',
                  errorText: _phoneError,
                ),
                style: const TextStyle(color: Colors.white),
                dropdownTextStyle: const TextStyle(color: Colors.white),
                initialCountryCode: 'IN',
                keyboardType: TextInputType.phone,
                onChanged: (phone) {
                  _fullPhoneNumber = phone.completeNumber;
                },
              ),
              const SizedBox(height: 40),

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
