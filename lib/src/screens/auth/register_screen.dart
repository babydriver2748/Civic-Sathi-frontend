// Add these new imports at the top of the file
import 'dart:convert';
import 'package:civic_sathi/src/services/api_service.dart';

import 'package:flutter/material.dart';
import 'package:civic_sathi/src/widgets/custom_button.dart';
import 'package:civic_sathi/src/widgets/custom_input.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailPhoneController = TextEditingController();
  final _passwordController = TextEditingController();

  double _headerOpacity = 0.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        _headerOpacity = 1.0;
      });
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailPhoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // --- THIS IS THE UPDATED METHOD ---
  // It now makes a real network request to your FastAPI backend.
  void _handleSignUp() async {
    final apiService = ApiService();
    final String identifier = _emailPhoneController.text.trim();
    final bool isEmail = identifier.contains('@');

    // Show a loading circle while the network request is in progress
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      // Prepare the data to be sent as JSON
      final Map<String, dynamic> userData = {
        'full_name': _nameController.text.trim(),
        'password': _passwordController.text.trim(),
        'email': isEmail ? identifier : null,
        'phone_number': !isEmail ? identifier : null,
      };

      final response = await apiService.post(
        'users/register/', // Your FastAPI registration endpoint
        jsonEncode(userData),
      );

      // Hide the loading circle
      if (mounted) Navigator.of(context).pop();

      if (response.statusCode == 200) {
        // Registration was successful
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registration successful! Please log in.')),
        );
        // Navigate to the login screen
        Navigator.of(context).pushReplacementNamed('/login');
      } else {
        // Handle backend errors (e.g., email already exists)
        final error = jsonDecode(response.body)['detail'];
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error ?? "Registration failed. Please try again.")),
        );
      }
    } catch (e) {
      // Handle network or other exceptions
      if (mounted) Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("An error occurred: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.asset('assets/images/logo.png', width: 100, height: 100),
                const SizedBox(height: 20),
                AnimatedOpacity(
                  opacity: _headerOpacity,
                  duration: const Duration(seconds: 1),
                  curve: Curves.easeIn,
                  child: Text(
                    "Register to Report Issues",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white.withOpacity(0.9)),
                  ),
                ),
                const SizedBox(height: 30),
                CustomInput(
                  hintText: 'Full Name',
                  icon: Icons.person_outline,
                  controller: _nameController,
                ),
                CustomInput(
                  hintText: 'Email or Phone Number',
                  icon: Icons.alternate_email,
                  controller: _emailPhoneController,
                  keyboardType: TextInputType.emailAddress,
                ),
                CustomInput(
                  hintText: 'Password',
                  icon: Icons.lock_outline,
                  isPassword: true,
                  controller: _passwordController,
                ),
                const SizedBox(height: 20),
                CustomButton(
                  text: 'Sign Up',
                  onPressed: _handleSignUp,
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Already have an account?", style: TextStyle(color: Colors.white70)),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pushReplacementNamed('/login');
                      },
                      child: const Text('Login', style: TextStyle(color: Colors.teal, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}