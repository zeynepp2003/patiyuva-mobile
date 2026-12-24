// P-5.5 - Kullanıcı giriş ekranı

import 'package:flutter/material.dart';

import '../../providers/auth_provider.dart';
import '../../theme/app_colors.dart';
import '../../utils/validators.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/primary_button.dart';

class LoginScreen extends StatefulWidget {
  final AuthProvider authProvider;
  final VoidCallback onRegister;

  const LoginScreen({
    super.key,
    required this.authProvider,
    required this.onRegister,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  Future<void> _signIn() async {
    if (widget.authProvider.isLoading) return;

    FocusScope.of(context).unfocus();

    widget.authProvider.clearError();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    await widget.authProvider.signIn(
      email: _emailController.text,
      password: _passwordController.text,
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.authProvider,
          builder: (context, child) {
            final authProvider = widget.authProvider;

            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 32,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: const BoxDecoration(
                          color: AppColors.lightPink,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.pets,
                          size: 56,
                          color: AppColors.primary,
                        ),
                      ),

                      const SizedBox(height: 16),

                      const Text(
                        'PatiYuva',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        'Hoş geldin!',
                        style: TextStyle(
                          fontSize: 18,
                          color: AppColors.textSecondary,
                        ),
                      ),

                      const SizedBox(height: 32),

                      AppTextField(
                        controller: _emailController,
                        label: 'E-posta',
                        prefixIcon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        validator: Validators.validateEmail,
                        enabled: !authProvider.isLoading,
                      ),

                      const SizedBox(height: 16),

                      AppTextField(
                        controller: _passwordController,
                        label: 'Şifre',
                        prefixIcon: Icons.lock_outline,
                        obscureText: true,
                        validator: Validators.validatePassword,
                        enabled: !authProvider.isLoading,
                      ),

                      if (authProvider.errorMessage != null) ...[
                        const SizedBox(height: 16),

                        Text(
                          authProvider.errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.error,
                            fontSize: 14,
                          ),
                        ),
                      ],

                      const SizedBox(height: 24),

                      PrimaryButton(
                        text: 'Giriş Yap',
                        onPressed: _signIn,
                        isLoading: authProvider.isLoading,
                      ),

                      const SizedBox(height: 16),

                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text(
                            'Hesabın yok mu?',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),

                          TextButton(
                            onPressed: authProvider.isLoading
                                ? null
                                : () {
                                    authProvider.clearError();
                                    widget.onRegister();
                                  },
                            child: const Text(
                              'Kayıt Ol',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
