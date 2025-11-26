import 'package:flutter/material.dart';
import 'package:migraineflutter/screens/otp_verify_screen.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:migraineflutter/screens/signup_screen.dart'; // Import for the "Sign Up" link

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  // --- All your existing logic is kept ---
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  String? _nameError;
  String? _emailError;
  String? _phoneError;

  String _fullPhoneNumber = '';

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  // --- All your validation logic is kept ---
  void _sendOtp() {
    final name = _nameController.text;
    final email = _emailController.text;
    final phone = _phoneController.text;

    setState(() {
      _nameError = null;
      _emailError = null;
      _phoneError = null;
    });

    bool hasError = false;

    if (name.isEmpty) {
      setState(() {
        _nameError = 'Name is a mandatory field.';
      });
      hasError = true;
    }
    if (email.isEmpty && phone.isEmpty) {
      setState(() {
        _emailError = 'Please enter an email OR a phone number.';
      });
      hasError = true;
    } else if (email.isNotEmpty && phone.isNotEmpty) {
      setState(() {
        _emailError = 'Please enter only one field, not both.';
      });
      hasError = true;
    } else if (email.isNotEmpty && !email.endsWith('@gmail.com')) {
      setState(() {
        _emailError = 'Must be a valid @gmail.com address.';
      });
      hasError = true;
    } else if (phone.isNotEmpty && phone.length != 10) {
      setState(() {
        _phoneError = 'Number must be 10 digits.';
      });
      hasError = true;
    }

    if (hasError) return;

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

  // Helper widget to build the labels
  Widget _buildFormLabel(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: Colors.grey[600],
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
          // --- 1. Background Gradient ---
          Image.asset(
            'assets/images/light_blue_gradient_bg.png',
            height: size.height,
            width: size.width,
            fit: BoxFit.cover,
          ),

          // --- 2. Blue Header Curve (Fixed for web) ---
          Align(
            alignment: Alignment.topCenter,
            child: Image.asset(
              'assets/images/blue_header_curve.png',
              width: size.width,
              fit: BoxFit.fitWidth,
            ),
          ),

          // --- 3. Main Form Content ---
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // --- Header with Back Button ---
                  const Align(
                    alignment: Alignment.topLeft,
                    child: BackButton(color: Colors.white),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Sign In', // Changed from "Sign Up"
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 180), // Pushes card down

                  // --- White Card Form ---
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 24),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // --- Name ---
                        _buildFormLabel('Name'),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            hintText: 'Enter your name',
                            prefixIcon: const Icon(Icons.person_outline),
                            errorText: _nameError,
                          ),
                          keyboardType: TextInputType.name,
                        ),
                        const SizedBox(height: 20),

                        // --- Email ---
                        _buildFormLabel('Email'),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _emailController,
                          decoration: InputDecoration(
                            hintText: 'Enter your email',
                            prefixIcon: const Icon(Icons.email_outlined),
                            errorText: _emailError,
                          ),
                          keyboardType: TextInputType.emailAddress,
                        ),

                        // --- "OR" Divider ---
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 20.0),
                          child: Row(
                            children: [
                              Expanded(child: Divider(color: Colors.grey[300])),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12.0),
                                child: Text('OR',
                                    style: TextStyle(color: Colors.grey[500])),
                              ),
                              Expanded(child: Divider(color: Colors.grey[300])),
                            ],
                          ),
                        ),

                        // --- Phone Number ---
                        _buildFormLabel('Phone Number'),
                        const SizedBox(height: 8),
                        IntlPhoneField(
                          controller: _phoneController,
                          decoration: InputDecoration(
                            hintText: 'Phone Number',
                            errorText: _phoneError,
                          ),
                          initialCountryCode: 'IN',
                          keyboardType: TextInputType.phone,
                          onChanged: (phone) {
                            _fullPhoneNumber = phone.completeNumber;
                          },
                        ),
                        const SizedBox(height: 30),

                        // --- Send OTP Button ---
                        ElevatedButton(
                          onPressed: _sendOtp,
                          child: const Text('Send OTP'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // --- "Sign Up" Link ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Don't have an account? ",
                        style: TextStyle(color: Colors.grey[600], fontSize: 15),
                      ),
                      TextButton(
                        style: TextButton.styleFrom(padding: EdgeInsets.zero),
                        onPressed: () {
                          // Navigate to Sign Up screen
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const SignupScreen(),
                            ),
                          );
                        },
                        child: Text(
                          'Sign up',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: theme.primaryColor,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
