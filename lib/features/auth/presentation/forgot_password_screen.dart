import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:measure_me/core/theme/app_theme.dart';
import 'package:measure_me/features/auth/data/auth_repository.dart';
import 'package:measure_me/features/auth/presentation/otp_screen.dart';
import 'package:measure_me/features/auth/presentation/widgets/auth_widgets.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  // Fix: Ensure TextEditingController is instantiated correctly
  final TextEditingController _emailCtrl = TextEditingController();
  bool _isLoading = false;

  void _submit() async {
    if (_emailCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your email')),
      );
      return;
    }

    setState(() => _isLoading = true);
    
    try {
      // Fix: Ensure authRepositoryProvider is imported via auth_repository.dart
      await ref.read(authRepositoryProvider).forgotPassword(_emailCtrl.text);
      
      if (mounted) {
        // Navigate to OTP Screen, passing false because this is not registration
        Navigator.push(context, MaterialPageRoute(
          builder: (_) => OtpScreen(email: _emailCtrl.text, isRegistration: false),
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent, 
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
             const Text(
               'Reset Password', 
               style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)
             ),
             const SizedBox(height: 10),
             const Text(
               'Enter your email to receive a verification code.', 
               style: TextStyle(color: Colors.grey)
             ),
             const SizedBox(height: 30),
             
             // Ensure CustomTextField is imported via auth_widgets.dart
             CustomTextField(
               label: 'Enter your email', 
               controller: _emailCtrl,
               keyboardType: TextInputType.emailAddress,
             ),
             
             const SizedBox(height: 20),
             
             PrimaryButton(
               text: 'Send OTP', 
               onPressed: _submit, 
               isLoading: _isLoading
             ),
          ],
        ),
      ),
    );
  }
}