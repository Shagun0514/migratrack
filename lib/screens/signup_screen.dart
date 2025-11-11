import 'package:flutter/material.dart';
import 'package:migraineflutter/screens/otp_verify_screen.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:migraineflutter/screens/otp_screen.dart'; // Import for the "Sign In" link

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  // --- All your existing logic is kept ---
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _locationController = TextEditingController();

  String? _nameError;
  String? _locationError;
  String? _emailError;
  String? _phoneError;

  String _fullPhoneNumber = '';

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  // --- All your validation logic is kept ---
  void _createAccount() {
    final name = _nameController.text;
    final location = _locationController.text;
    final email = _emailController.text;
    final phone = _phoneController.text;

    setState(() {
      _nameError = null;
      _locationError = null;
      _emailError = null;
      _phoneError = null;
    });

    bool hasError = false;

    if (name.isEmpty) {
      setState(() { _nameError = 'Name is a mandatory field.'; });
      hasError = true;
    }
    if (location.isEmpty) {
      setState(() { _locationError = 'Location is a mandatory field.'; });
      hasError = true;
    }
    if (email.isEmpty) {
      setState(() { _emailError = 'Email is mandatory.'; });
      hasError = true;
    } else if (!email.endsWith('@gmail.com')) {
      setState(() { _emailError = 'Must be a valid @gmail.com address.'; });
      hasError = true;
    }
    if (phone.isEmpty) {
      setState(() { _phoneError = 'Phone number is mandatory.'; });
      hasError = true;
    } else if (phone.length != 10) {
      setState(() { _phoneError = 'Number must be 10 digits.'; });
      hasError = true;
    }

    if (hasError) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OtpVerifyScreen(
          userName: name,
          loginIdentifier: email,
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

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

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

          // --- 2. Blue Header Curve (THIS IS THE FIX) ---
          Align(
            alignment: Alignment.topCenter,
            child: Image.asset(
              'assets/images/blue_header_curve.png',
              width: size.width,
              fit: BoxFit.fitWidth, // <-- THIS IS THE FIX
            ),
          ),
          // --- END OF FIX ---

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
                    'Sign Up',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  
                  // Pushes the card down
                  const SizedBox(height: 180), 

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

                        // --- Location ---
                        _buildFormLabel('Location'),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _locationController,
                          decoration: InputDecoration(
                            hintText: 'e.g., New York, NY',
                            prefixIcon: const Icon(Icons.location_on_outlined),
                            errorText: _locationError,
                          ),
                        ),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.my_location),
                          label: const Text('Get Current Location'),
                          onPressed: () {
                            setState(() {
                              _locationController.text = 'New York, NY';
                              _locationError = null;
                            });
                          },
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
                        const SizedBox(height: 20),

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
                        
                        // --- Sign Up Button ---
                        ElevatedButton(
                          onPressed: _createAccount,
                          child: const Text('Sign Up'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // --- Sign In Link ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Already have an account? ',
                        style: TextStyle(color: Colors.grey[600], fontSize: 15),
                      ),
                      TextButton(
                        style: TextButton.styleFrom(padding: EdgeInsets.zero),
                        onPressed: () {
                          // Navigate to Sign In (OTP) screen
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const OtpScreen(),
                            ),
                          );
                        },
                        child: Text(
                          'Sign in',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).primaryColor,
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