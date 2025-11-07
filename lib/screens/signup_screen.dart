import 'package:flutter/material.dart';
import 'package:migraineflutter/screens/otp_verify_screen.dart'; // 1. Import OTP screen
import 'package:intl_phone_field/intl_phone_field.dart'; // 2. Import new package

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController(); // This will be for the phone *number*
  final _locationController = TextEditingController();

  String? _nameError;
  String? _locationError;
  String? _emailError; // 3. Add email error
  String? _phoneError; // 4. Add phone error

  String _fullPhoneNumber = ''; // To store the full number with country code

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _createAccount() {
    final name = _nameController.text;
    final location = _locationController.text;
    final email = _emailController.text;
    final phone = _phoneController.text; // This is *just* the 10-digit part

    // 5. Reset all errors
    setState(() {
      _nameError = null;
      _locationError = null;
      _emailError = null;
      _phoneError = null;
    });

    bool hasError = false;

    // --- 6. New Validation Logic ---
    if (name.isEmpty) {
      setState(() { _nameError = 'Name is a mandatory field.'; });
      hasError = true;
    }
    if (location.isEmpty) {
      setState(() { _locationError = 'Location is a mandatory field.'; });
      hasError = true;
    }

    // Email validation
    if (email.isEmpty) {
      setState(() { _emailError = 'Email is mandatory.'; });
      hasError = true;
    } else if (!email.endsWith('@gmail.com')) {
      setState(() { _emailError = 'Must be a valid @gmail.com address.'; });
      hasError = true;
    }

    // Phone validation
    if (phone.isEmpty) {
      setState(() { _phoneError = 'Phone number is mandatory.'; });
      hasError = true;
    } else if (phone.length != 10) {
      setState(() { _phoneError = 'Number must be 10 digits.'; });
      hasError = true;
    }

    if (hasError) return; // Stop if any errors

    // --- 7. NEW: Navigate to OTP verification ---
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OtpVerifyScreen(
          userName: name,
          loginIdentifier: email, // Use email for verification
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
        title: const Text('Create Account'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              Text(
                'Let\'s get started',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Create an account to track your migraines.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.grey[400],
                    ),
              ),
              const SizedBox(height: 40),

              // --- Name Field (with error) ---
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

              // --- Location Field ---
              const Text('Location', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextField(
                controller: _locationController,
                decoration: inputDecoration.copyWith(
                  hintText: 'e.g., New York, NY',
                  prefixIcon: const Icon(Icons.location_on_outlined),
                  errorText: _locationError,
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                icon: const Icon(Icons.my_location),
                label: const Text('Get Current Location'),
                onPressed: () {
                  // This is a simulation.
                  setState(() {
                    _locationController.text = 'New York, NY';
                    _locationError = null;
                  });
                },
              ),
              const SizedBox(height: 20),
              
              // --- 8. UPDATED: Email Field (with error) ---
              const Text('Email', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextField(
                controller: _emailController,
                decoration: inputDecoration.copyWith(
                  hintText: 'Enter your email',
                  prefixIcon: const Icon(Icons.email_outlined),
                  errorText: _emailError, // Show email error
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 20),

              // --- 9. NEW: Phone Number Field ---
              const Text('Phone Number', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              IntlPhoneField(
                controller: _phoneController, // Controls the 10-digit part
                decoration: inputDecoration.copyWith(
                  hintText: 'Phone Number',
                  errorText: _phoneError, // Show phone error
                ),
                style: const TextStyle(color: Colors.white),
                dropdownTextStyle: const TextStyle(color: Colors.white),
                initialCountryCode: 'IN', // Default to India (+91)
                keyboardType: TextInputType.phone,
                onChanged: (phone) {
                  _fullPhoneNumber = phone.completeNumber; // Stores "+91987..."
                },
              ),
              const SizedBox(height: 40),

              // --- Sign Up Button ---
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _createAccount,
                child:
                    const Text('Create Account', style: TextStyle(fontSize: 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}