import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:measure_me/features/auth/data/auth_repository.dart';
import 'package:measure_me/features/auth/presentation/widgets/auth_widgets.dart';

class ResetPasswordScreen extends ConsumerStatefulWidget {
  final String email;
  final String otp;
  
  const ResetPasswordScreen({
    super.key, 
    required this.email, 
    required this.otp
  });

  @override
  ConsumerState<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final TextEditingController _passCtrl = TextEditingController();
  final TextEditingController _confirmCtrl = TextEditingController();
  bool _isLoading = false;

  void _reset() async {
    if (_passCtrl.text.isEmpty || _confirmCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    if (_passCtrl.text != _confirmCtrl.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Passwords do not match')),
      );
      return;
    }
    
    setState(() => _isLoading = true);
    
    try {
      await ref.read(authRepositoryProvider).resetPassword(
        widget.email, 
        widget.otp, 
        _passCtrl.text
      );
      
      if (mounted) {
        // Go back to login screen (remove all routes until the first one)
        Navigator.of(context).popUntil((route) => route.isFirst); 
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Password Reset Successful. Please Login.')),
        );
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
          children: [
            const Text(
              'New Password', 
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)
            ),
            const SizedBox(height: 30),
            
            CustomTextField(
              label: 'New Password', 
              controller: _passCtrl, 
              isPassword: true
            ),
            
            CustomTextField(
              label: 'Confirm Password', 
              controller: _confirmCtrl, 
              isPassword: true
            ),
            
            const SizedBox(height: 20),
            
            PrimaryButton(
              text: 'Update Password', 
              onPressed: _reset, 
              isLoading: _isLoading
            ),
          ],
        ),
      ),
    );
  }
}