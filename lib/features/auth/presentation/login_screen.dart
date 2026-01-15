import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:measure_me/core/theme/app_theme.dart';
import 'package:measure_me/features/admin/presentation/admin_dashboard.dart';
import 'package:measure_me/features/auth/data/auth_repository.dart';
import 'package:measure_me/features/auth/presentation/signup_screen.dart';
import 'package:measure_me/features/auth/presentation/forgot_password_screen.dart';
import 'package:measure_me/features/auth/presentation/widgets/auth_widgets.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  void _login() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        // 1. Check for Admin Hardcoded Credentials
        if (_emailCtrl.text.trim() == 'admin@measure.me' && _passCtrl.text == 'admin123') {
          if (mounted) {
            // Navigate to Admin Dashboard directly
            Navigator.pushReplacement(
              context, 
              MaterialPageRoute(builder: (_) => const AdminDashboard())
            );
          }
          return;
        }

        // 2. Normal User Login via API
        await ref.read(authRepositoryProvider).login(_emailCtrl.text, _passCtrl.text);
        
        if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Login Successful')));
            // Use GoRouter to go to the main application shell
            context.go('/home');
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),
                const Text(
                  'Measure.me', 
                  style: TextStyle(
                    fontSize: 32, 
                    fontWeight: FontWeight.bold, 
                    color: AppTheme.secondaryGreen
                  )
                ),
                const SizedBox(height: 10),
                const Text(
                  'Welcome Back', 
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600)
                ),
                const SizedBox(height: 40),
                
                CustomTextField(
                  label: 'Email', 
                  controller: _emailCtrl, 
                  keyboardType: TextInputType.emailAddress, 
                  prefixIcon: Icons.email_outlined
                ),
                
                CustomTextField(
                  label: 'Password', 
                  controller: _passCtrl, 
                  isPassword: true, 
                  prefixIcon: Icons.lock_outline
                ),
                
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.push(
                      context, 
                      MaterialPageRoute(builder: (_) => const ForgotPasswordScreen())
                    ),
                    child: const Text(
                      'Forgot Password?', 
                      style: TextStyle(color: AppTheme.secondaryGreen)
                    ),
                  ),
                ),
                
                const SizedBox(height: 20),
                
                PrimaryButton(
                  text: 'Login', 
                  onPressed: _login, 
                  isLoading: _isLoading
                ),
                
                const SizedBox(height: 20),
                
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Don't have an account? "),
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context, 
                        MaterialPageRoute(builder: (_) => const SignupScreen())
                      ),
                      child: const Text(
                        'Register', 
                        style: TextStyle(
                          color: AppTheme.secondaryGreen, 
                          fontWeight: FontWeight.bold
                        )
                      ),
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