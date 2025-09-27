import 'package:flutter/material.dart';
import 'package:civic_sathi/src/screens/splash/splash_screen.dart';
import 'package:civic_sathi/src/screens/home/home_screen.dart';
import 'package:civic_sathi/src/screens/report/report_issue_screen.dart';
import 'package:civic_sathi/src/screens/status/status_screen.dart';
import 'package:civic_sathi/src/screens/auth/login_screen.dart';
import 'package:civic_sathi/src/screens/auth/register_screen.dart';
import 'package:civic_sathi/src/screens/auth/login_with_email_screen.dart';
import 'package:civic_sathi/src/screens/auth/login_with_phone_screen.dart';
import 'package:civic_sathi/src/screens/auth/forgot_password_screen.dart';
import 'package:civic_sathi/src/screens/auth/create_new_password_screen.dart';

class CivicSathiApp extends StatelessWidget {
  const CivicSathiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Civic Sathi',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212),
        fontFamily: 'Poppins',
      ),
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/login-email': (context) => const LoginWithEmailScreen(),
        '/login-phone': (context) => const LoginWithPhoneScreen(),
        '/forgot-password': (context) => const ForgotPasswordScreen(),
        '/create-new-password': (context) => const CreateNewPasswordScreen(),
        '/home': (context) => const HomeScreen(),
        '/report-issue': (context) => const ReportIssueScreen(),
        '/status': (context) => const StatusScreen(),
      },
    );
  }
}