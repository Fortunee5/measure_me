import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:measure_me/features/auth/data/auth_repository.dart';
import 'package:measure_me/features/auth/presentation/otp_screen.dart';
import 'package:measure_me/features/auth/presentation/widgets/auth_widgets.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _firstCtrl = TextEditingController();
  final _lastCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController(); // Added Controller
  final _passCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  void _register() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        await ref.read(authRepositoryProvider).register(
          firstName: _firstCtrl.text,
          lastName: _lastCtrl.text,
          email: _emailCtrl.text,
          phoneNumber: _phoneCtrl.text, // Added param
          password: _passCtrl.text,
        );
        
        if (mounted) {
          // Navigate to OTP Screen
          Navigator.push(context, MaterialPageRoute(
            builder: (_) => OtpScreen(email: _emailCtrl.text, isRegistration: true),
          ));
        }
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Create Account', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                const Text('Join the measuring community', style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 30),
                
                CustomTextField(label: 'First Name', controller: _firstCtrl),
                CustomTextField(label: 'Last Name', controller: _lastCtrl),
                CustomTextField(label: 'Email', controller: _emailCtrl, keyboardType: TextInputType.emailAddress),
                
                // Added Phone Number Field
                CustomTextField(
                  label: 'Phone Number', 
                  controller: _phoneCtrl, 
                  keyboardType: TextInputType.phone,
                  prefixIcon: Icons.phone_android,
                ),
                
                CustomTextField(label: 'Password', controller: _passCtrl, isPassword: true),
                
                const SizedBox(height: 20),
                
                PrimaryButton(text: 'Register', onPressed: _register, isLoading: _isLoading),
              ],
            ),
          ),
        ),
      ),
    );
  }
}