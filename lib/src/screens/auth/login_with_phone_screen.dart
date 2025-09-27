import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:civic_sathi/src/services/api_service.dart';
import 'package:civic_sathi/src/widgets/custom_button.dart';
import 'package:civic_sathi/src/widgets/custom_input.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class LoginWithPhoneScreen extends StatefulWidget {
  const LoginWithPhoneScreen({super.key});
  @override
  State<LoginWithPhoneScreen> createState() => _LoginWithPhoneScreenState();
}

class _LoginWithPhoneScreenState extends State<LoginWithPhoneScreen> {
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isButtonVisible = false;

  @override
  void initState() {
    super.initState();
    _phoneController.addListener(_validateFields);
    _passwordController.addListener(_validateFields);
  }

  void _validateFields() {
    final bool isFieldsFilled = _phoneController.text.isNotEmpty && _passwordController.text.isNotEmpty;
    if (isFieldsFilled != _isButtonVisible) {
      setState(() => _isButtonVisible = isFieldsFilled);
    }
  }

  @override
  void dispose() {
    _phoneController.removeListener(_validateFields);
    _passwordController.removeListener(_validateFields);
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // --- THIS IS THE UPDATED LOGIN METHOD ---
  void _handleLogin() async {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => const Center(child: CircularProgressIndicator()),
  );

  final apiService = ApiService();
  final storage = const FlutterSecureStorage();

  try {
    final response = await apiService.login(
      _phoneController.text.trim(),
      _passwordController.text.trim(),
    );

    if (mounted) Navigator.of(context).pop();

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final token = data['access_token'];
      // --- THIS IS THE CHANGE ---
      // Get the full name from the response
      final fullName = data['user_full_name'];
      
      // Securely store both the token and the name
      await storage.write(key: 'auth_token', value: token);
      await storage.write(key: 'user_full_name', value: fullName);
      
      Navigator.of(context).pushNamedAndRemoveUntil('/home', (route) => false);
    } else {
      final error = jsonDecode(response.body)['detail'];
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error ?? "Login failed.")),
      );
    }
  } catch (e) {
    if (mounted) Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("An error occurred: $e")),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, leading: const BackButton(color: Colors.white)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset('assets/images/logo.png', width: 100, height: 100),
                const SizedBox(height: 30),
                const Text("Login with Phone", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 30),
                CustomInput(
                  hintText: 'Phone Number',
                  icon: Icons.phone_outlined,
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                ),
                CustomInput(
                  hintText: 'Password',
                  icon: Icons.lock_outline,
                  isPassword: true,
                  controller: _passwordController,
                ),
                 Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                       Navigator.of(context).pushNamed('/forgot-password');
                    },
                    child: const Text('Forgot Password?', style: TextStyle(color: Colors.teal)),
                  ),
                ),
                const SizedBox(height: 10),
                AnimatedOpacity(
                  opacity: _isButtonVisible ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 500),
                  child: _isButtonVisible
                      ? CustomButton(text: 'Login', onPressed: _handleLogin)
                      : const SizedBox(height: 58),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Don't have an account?", style: TextStyle(color: Colors.white70)),
                    TextButton(
                      onPressed: () => Navigator.of(context).pushReplacementNamed('/register'),
                      child: const Text('Sign Up', style: TextStyle(color: Colors.teal, fontWeight: FontWeight.bold)),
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