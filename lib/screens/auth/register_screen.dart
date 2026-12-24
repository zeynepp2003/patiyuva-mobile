// P-5.6 - Kullanıcı kayıt ekranı

import 'package:flutter/material.dart';

import '../../providers/auth_provider.dart';
import '../../theme/app_colors.dart';
import '../../utils/validators.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/primary_button.dart';

class RegisterScreen extends StatefulWidget {
  final AuthProvider authProvider;
  final VoidCallback onLogin;

  const RegisterScreen({
    super.key,
    required this.authProvider,
    required this.onLogin,
  });

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cityController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  Future<void> _signUp() async {
    final authProvider = widget.authProvider;

    if (authProvider.isLoading) return;

    FocusScope.of(context).unfocus();

    authProvider.clearError();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    await authProvider.signUp(
      fullName: _fullNameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      city: _cityController.text,
      password: _passwordController.text,
    );

    if (!mounted) return;

    if (authProvider.errorMessage != null) return;

    if (!authProvider.isAuthenticated) {
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            backgroundColor: AppColors.surface,
            icon: const Icon(
              Icons.mark_email_read_outlined,
              color: AppColors.primary,
              size: 48,
            ),
            title: const Text('E-postanı doğrula', textAlign: TextAlign.center),
            content: const Text(
              'Kayıt işlemini tamamlamak için e-posta '
              'adresine gönderilen doğrulama bağlantısını '
              'kontrol et.',
              textAlign: TextAlign.center,
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                },
                child: const Text('Tamam'),
              ),
            ],
          );
        },
      );

      if (!mounted) return;

      widget.onLogin();
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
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
                        'Hesap Oluştur',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),

                      const SizedBox(height: 32),

                      AppTextField(
                        controller: _fullNameController,
                        label: 'Ad Soyad',
                        prefixIcon: Icons.person_outline,
                        validator: Validators.validateFullName,
                        enabled: !authProvider.isLoading,
                      ),

                      const SizedBox(height: 16),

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
                        controller: _phoneController,
                        label: 'Telefon Numarası',
                        prefixIcon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        validator: Validators.validatePhone,
                        enabled: !authProvider.isLoading,
                      ),

                      const SizedBox(height: 16),

                      AppTextField(
                        controller: _cityController,
                        label: 'Şehir',
                        prefixIcon: Icons.location_city_outlined,
                        validator: Validators.validateCity,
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

                      const SizedBox(height: 16),

                      AppTextField(
                        controller: _confirmPasswordController,
                        label: 'Şifre Tekrarı',
                        prefixIcon: Icons.lock_outline,
                        obscureText: true,
                        validator: (value) {
                          return Validators.validateConfirmPassword(
                            value,
                            _passwordController.text,
                          );
                        },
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
                        text: 'Kayıt Ol',
                        onPressed: _signUp,
                        isLoading: authProvider.isLoading,
                      ),

                      const SizedBox(height: 16),

                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text(
                            'Zaten hesabın var mı?',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),

                          TextButton(
                            onPressed: authProvider.isLoading
                                ? null
                                : () {
                                    authProvider.clearError();
                                    widget.onLogin();
                                  },
                            child: const Text(
                              'Giriş Yap',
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
