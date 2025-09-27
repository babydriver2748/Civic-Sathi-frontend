import 'dart:async';
import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';
import 'package:civic_sathi/src/widgets/custom_button.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  bool _isOtpFieldVisible = false;
  bool _isSubmitButtonVisible = false;
  final _otpController = TextEditingController();

  final String _fullText = "Oops! Forgotten your Password? don't Worry";
  List<TextSpan> _textSpans = [];
  Timer? _typewriterTimer;

  @override
  void initState() {
    super.initState();
    _startTypewriterEffect();
  }

  void _startTypewriterEffect() {
    List<String> words = _fullText.split(' ');
    int currentWordIndex = 0;
    String displayedText = "";

    _typewriterTimer = Timer.periodic(const Duration(milliseconds: 200), (timer) {
      if (currentWordIndex < words.length) {
        if (mounted) {
          setState(() {
            displayedText += "${words[currentWordIndex]} ";
            _textSpans = _buildTextSpans(displayedText);
          });
          currentWordIndex++;
        }
      } else {
        timer.cancel();
      }
    });
  }

  List<TextSpan> _buildTextSpans(String text) {
    final spans = <TextSpan>[];
    final words = text.split(' ');

    for (var word in words) {
      if (word.isEmpty) continue;
      Color color = Colors.white;
      if (word.contains("Oops!")) {
        color = Colors.red.shade400;
      } else if (word.contains("Worry")) {
        color = Colors.green.shade400;
      }
      spans.add(TextSpan(text: '$word ', style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.w500)));
    }
    return spans;
  }

  @override
  void dispose() {
    _typewriterTimer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final defaultPinTheme = PinTheme(
      width: 56,
      height: 60,
      textStyle: const TextStyle(fontSize: 22, color: Colors.white),
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.transparent),
      ),
    );

    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              TweenAnimationBuilder(
                tween: Tween<double>(begin: 0, end: 1),
                duration: const Duration(milliseconds: 800),
                builder: (context, value, child) {
                  return Opacity(
                    opacity: value,
                    child: Transform.scale(scale: value, child: child),
                  );
                },
                child: Image.asset('assets/images/logo.png', width: 100),
              ),
              const SizedBox(height: 40),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: const TextStyle(fontFamily: 'Poppins', height: 1.5),
                  children: _textSpans,
                ),
              ),
              const SizedBox(height: 40),
              if (!_isOtpFieldVisible)
                CustomButton(
                  text: 'Reset Password',
                  onPressed: () {
                    setState(() => _isOtpFieldVisible = true);
                  },
                ),
              AnimatedOpacity(
                opacity: _isOtpFieldVisible ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 500),
                child: _isOtpFieldVisible
                    ? Column(
                        children: [
                          const Text(
                            'Enter the OTP sent to your device',
                            style: TextStyle(color: Colors.white70),
                          ),
                          const SizedBox(height: 20),
                          Pinput(
                            length: 6,
                            controller: _otpController,
                            defaultPinTheme: defaultPinTheme,
                            focusedPinTheme: defaultPinTheme.copyWith(
                              decoration: defaultPinTheme.decoration!.copyWith(
                                border: Border.all(color: Colors.teal),
                              ),
                            ),
                            onCompleted: (pin) {
                              setState(() => _isSubmitButtonVisible = true);
                            },
                          ),
                          const SizedBox(height: 30),
                          AnimatedOpacity(
                            opacity: _isSubmitButtonVisible ? 1.0 : 0.0,
                            duration: const Duration(milliseconds: 500),
                            child: _isSubmitButtonVisible
                                ? CustomButton(
                                    text: 'Submit OTP',
                                    onPressed: () {
                                      Navigator.of(context).pushReplacementNamed('/create-new-password');
                                    },
                                  )
                                : const SizedBox(height: 58),
                          ),
                        ],
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

