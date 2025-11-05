import 'package:flutter/material.dart';
import 'package:migraineflutter/main_app/app_shell.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _locationController = TextEditingController(); // 1. Add location controller

  String? _nameError;
  String? _locationError; // 2. Add location error

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _locationController.dispose(); // 3. Dispose controller
    super.dispose();
  }

  void _createAccount() {
    final name = _nameController.text;
    final location = _locationController.text; // 4. Get location text

    // 5. Reset errors
    setState(() {
      _nameError = null;
      _locationError = null;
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

    if (hasError) return; // Stop if errors

    // 6. Pass the name to the AppShell
    // In a real app, we'd also save the 'location'
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => AppShell(userName: name),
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
              // --- THIS IS THE CORRECTED CODE ---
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
              // --- END OF CORRECTION ---
              const SizedBox(height: 40),

              // --- Name Field (with error) ---
              // --- THIS IS THE CORRECTED CODE ---
              const Text('Name', style: TextStyle(fontWeight: FontWeight.bold)),
              // --- END OF CORRECTION ---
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
              
              // --- Email Field ---
              // --- THIS IS THE CORRECTED CODE ---
              const Text('Email', style: TextStyle(fontWeight: FontWeight.bold)),
              // --- END OF CORRECTION ---
              const SizedBox(height: 8),
              TextField(
                controller: _emailController,
                decoration: inputDecoration.copyWith(
                  hintText: 'Enter your email',
                  prefixIcon: const Icon(Icons.email_outlined),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 20),

              // --- Phone Number Field ---
              // --- THIS IS THE CORRECTED CODE ---
              const Text('Phone Number', style: TextStyle(fontWeight: FontWeight.bold)),
              // --- END OF CORRECTION ---
              const SizedBox(height: 8),
              TextField(
                controller: _phoneController,
                decoration: inputDecoration.copyWith(
                  hintText: 'Enter your phone number',
                  prefixIcon: const Icon(Icons.phone_outlined),
                ),
                keyboardType: TextInputType.phone,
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