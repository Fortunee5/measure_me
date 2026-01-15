import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:measure_me/core/theme/app_theme.dart';
import 'package:measure_me/features/auth/data/auth_repository.dart';
import 'package:measure_me/features/auth/presentation/login_screen.dart'; // Import Login Screen
import 'package:measure_me/features/auth/presentation/reset_password_screen.dart';

class OtpScreen extends ConsumerStatefulWidget {
  final String email;
  final bool isRegistration; // True for verify user, False for forgot pass

  const OtpScreen({super.key, required this.email, required this.isRegistration});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _otpCtrl = TextEditingController();
  bool _isLoading = false;

  void _verify() async {
    if (_otpCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter the OTP')));
      return;
    }

    setState(() => _isLoading = true);
    
    try {
      if (widget.isRegistration) {
        // 1. Verify User API Call
        await ref.read(authRepositoryProvider).verifyUser(widget.email, _otpCtrl.text);
        
        if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Account Verified! Please Login.')));
           
           // FIX: Force clear entire stack and go to Login Screen
           Navigator.of(context).pushAndRemoveUntil(
             MaterialPageRoute(builder: (context) => const LoginScreen()),
             (Route<dynamic> route) => false, // This removes all previous routes
           );
        }
      } else {
        // 2. Forgot Password Flow
        Navigator.push(context, MaterialPageRoute(
          builder: (_) => ResetPasswordScreen(email: widget.email, otp: _otpCtrl.text),
        ));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text('Enter OTP', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('We sent a code to ${widget.email}', style: const TextStyle(color: Colors.grey), textAlign: TextAlign.center),
            const SizedBox(height: 30),
            
            TextField(
              controller: _otpCtrl,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24, letterSpacing: 8, color: AppTheme.secondaryGreen),
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: InputDecoration(
                counterText: "",
                filled: true,
                fillColor: Theme.of(context).inputDecorationTheme.fillColor,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            
            const SizedBox(height: 30),
            
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _verify,
                child: _isLoading ? const CircularProgressIndicator() : const Text('Verify'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}