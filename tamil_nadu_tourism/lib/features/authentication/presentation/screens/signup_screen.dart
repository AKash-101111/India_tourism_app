import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/cinematic_button.dart';
import '../../../../core/widgets/cinematic_text_field.dart';
import '../providers/auth_provider.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _signup() async {
    setState(() => _isLoading = true);
    try {
      await ref.read(authRepositoryProvider).signUpWithEmailAndPassword(
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );
      if (mounted) context.go('/home');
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
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      extendBodyBehindAppBar: true,
      body: SingleChildScrollView(
        child: Container(
          height: MediaQuery.of(context).size.height,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 60),
              Text(
                "Create Account",
                style: AppTextStyles.displayLarge,
              ).animate().fade().slideY(begin: 0.3),
              const SizedBox(height: 8),
              Text(
                "Join us for an incredible journey",
                style: AppTextStyles.bodyMedium,
              ).animate().fade(delay: 200.ms),
              
              const SizedBox(height: 48),
              
              CinematicTextField(
                controller: _nameController,
                hintText: "Full Name",
                icon: Icons.person_outline,
              ).animate().fade(delay: 300.ms).slideX(),
              
              const SizedBox(height: 16),
              
              CinematicTextField(
                controller: _emailController,
                hintText: "Email Address",
                icon: Icons.email_outlined,
              ).animate().fade(delay: 400.ms).slideX(),
              
              const SizedBox(height: 16),
              
              CinematicTextField(
                controller: _passwordController,
                hintText: "Password",
                icon: Icons.lock_outline,
                isPassword: true,
              ).animate().fade(delay: 500.ms).slideX(),
              
              const SizedBox(height: 32),
              
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : CinematicButton(
                      text: "Sign Up",
                      onPressed: _signup,
                    ).animate().fade(delay: 600.ms).scale(),
              
              const SizedBox(height: 16),
              
              Center(
                child: TextButton(
                  onPressed: () => context.pop(),
                  child: Text.rich(
                    TextSpan(
                      text: "Already have an account? ",
                      style: AppTextStyles.bodyMedium,
                      children: [
                        TextSpan(
                          text: "Login",
                          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.primary),
                        ),
                      ],
                    ),
                  ),
                ),
              ).animate().fade(delay: 700.ms),
              
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
