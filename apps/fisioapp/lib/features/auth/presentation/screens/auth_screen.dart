import 'dart:math';

import 'package:fisioapp/core/design_system/spacing/app_spacing.dart';
import 'package:fisioapp/core/design_system/typography/app_typography.dart';
import 'package:fisioapp/screens/entry_point.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fisioapp/core/design_system/widgets/basics/app_button.dart';
import 'package:fisioapp/core/design_system/widgets/basics/app_input.dart';
import 'package:fisioapp/core/design_system/widgets/basics/app_text.dart';
import 'package:fisioapp/core/design_system/widgets/basics/app_divider.dart';
import 'package:fisioapp/core/design_system/widgets/basics/app_icon.dart';
import '../controllers/auth_controller.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLogin = true;
  bool _showPassword = false;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordRepeatController = TextEditingController();
  final _nameController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _passwordRepeatController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _handleAuth() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      if (_isLogin) {
        await ref.read(authControllerProvider.notifier).signInWithEmail(
              email: _emailController.text.trim(),
              password: _passwordController.text,
            );
      } else {
        await ref.read(authControllerProvider.notifier).signUp(
              email: _emailController.text.trim(),
              password: _passwordController.text,
            );
      }

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => EntryPointScreen(activeScreen: 1),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        final message = e.toString();
        final isVerificationMessage =
            message.contains('verifica tu correo electrónico');

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: Theme.of(context).colorScheme.error,
            action: isVerificationMessage
                ? SnackBarAction(
                    label: 'Reenviar',
                    onPressed: () async {
                      try {
                        await ref
                            .read(authControllerProvider.notifier)
                            .resendVerificationEmail();
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Correo de verificación reenviado'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        }
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(e.toString()),
                              backgroundColor:
                                  Theme.of(context).colorScheme.error,
                            ),
                          );
                        }
                      }
                    },
                  )
                : null,
          ),
        );
      }
    }
  }

  Future<void> _handleGoogleSignIn() async {
    try {
      await ref.read(authControllerProvider.notifier).signInWithGoogle();
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => EntryPointScreen(activeScreen: 1),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  Future<void> _handleAppleSignIn() async {
    try {
      await ref.read(authControllerProvider.notifier).signInWithApple();
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => EntryPointScreen(activeScreen: 1),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpacing.xxl),
                _buildLogo(),
                //const SizedBox(height: AppSpacing.xxl),
                //_buildTabSelector(),
                const SizedBox(height: AppSpacing.lg),
                _buildHeader(),
                const SizedBox(height: AppSpacing.xxl),
                _buildForm(),
                const SizedBox(height: AppSpacing.xxl),
                _buildSocialButtons(),
                const SizedBox(height: AppSpacing.lg),
                _buildFooter(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Center(
      child: AppText(
        'FisioApp',
        style: AppTextStyle.headlineLarge,
        color: Theme.of(context).colorScheme.primary,
        fontWeight: AppFontWeight.bold,
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppSpacing.md),
        AppText(
          _isLogin
              ? 'Inicia sesión para acceder a tus citas y ejercicios'
              : 'Crea una cuenta para comenzar a reservar citas con fisioterapeutas',
          style: AppTextStyle.bodyLarge,
          color: Theme.of(context).colorScheme.onBackground.withOpacity(0.6),
        ),
      ],
    );
  }

  Widget _buildTabSelector() {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.onSecondary,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          //Expanded(
          //  child: _buildTab(
          //    'Iniciar sesión',
          //    _isLogin,
          //    () => setState(() => _isLogin = true),
          //  ),
          //),
          Expanded(
            child: AppButton(
              label: 'Iniciar sesión',
              onPressed: () => setState(() => _isLogin = true),
              variant: AppButtonVariant.primary,
              backgroundColor: _isLogin ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.surface,
              foregroundColor: _isLogin ? Theme.of(context).colorScheme.onPrimary : Theme.of(context).colorScheme.onSurface,
              size: AppButtonSize.lg,
              isFullWidth: true,
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: AppButton(
              label: 'Registrarse',
              onPressed: () => setState(() => _isLogin = false),
              variant: AppButtonVariant.primary,
              backgroundColor: _isLogin ? Theme.of(context).colorScheme.surface : Theme.of(context).colorScheme.primary,
              foregroundColor: _isLogin ? Theme.of(context).colorScheme.onSurface : Theme.of(context).colorScheme.onPrimary,
              size: AppButtonSize.lg,
              isFullWidth: true,
            ),
          ),
          //Expanded(
          //  child: _buildTab(
          //    'Registrarse',
          //    !_isLogin,
          //    () => setState(() => _isLogin = false),
          //  ),
          //),
        ],
      ),
    );
  }

  Widget _buildTab(String text, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isActive
              ? Theme.of(context).colorScheme.surface
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: AppText(
            text,
            style: AppTextStyle.bodyLarge,
            color: isActive
                ? Theme.of(context).colorScheme.primary
                : Theme.of(
                    context,
                  ).colorScheme.onBackground.withOpacity(0.6),
          ),
        ),
      ),
    );
  }

  Widget _buildForm() {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!_isLogin) ...[
          AppInput(
            controller: _nameController,
            inputStyle: AppTextStyle.bodyMedium,
            inputWeight: AppFontWeight.regular,
            labelWeight: AppFontWeight.extraBold,
            labelStyle: AppTextStyle.titleSmall,
            borderWidth: 1.5,
            borderRadius: 12.0,
            borderColor: colorScheme.outlineVariant.withOpacity(0.3),
            focusedBorderColor: colorScheme.primary,
            backgroundColor: colorScheme.surfaceContainerLowest,
            variant: AppInputVariant.filled,
            hint: 'Tu nombre',
            label: 'Nombre completo',
            prefixIcon: const AppIcon(icon: Icons.person_outline),
            type: AppInputType.text,
            validator: (value) {
              if (value?.isEmpty ?? true) {
                return 'Por favor ingresa tu nombre';
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        AppInput(
          controller: _emailController,
          inputStyle: AppTextStyle.bodyMedium,
          inputWeight: AppFontWeight.regular,
          labelWeight: AppFontWeight.extraBold,
          labelStyle: AppTextStyle.titleSmall,
          borderWidth: 1.5,
          borderRadius: 12.0,
          borderColor: colorScheme.outlineVariant.withOpacity(0.3),
          focusedBorderColor: colorScheme.primary,
          backgroundColor: colorScheme.surfaceContainerLowest,
          variant: AppInputVariant.filled,
          hint: 'tucorreo@correo.com',
          label: 'Correo electrónico',
          prefixIcon: const AppIcon(icon: Icons.email_outlined),
          type: AppInputType.email,
          validator: (value) {
            if (value?.isEmpty ?? true) {
              return 'Por favor ingresa tu correo electrónico';
            }
            if (!value!.contains('@')) {
              return 'Por favor ingresa un correo electrónico válido';
            }
            return null;
          },
        ),
        const SizedBox(height: AppSpacing.lg),
        AppInput(
          controller: _passwordController,
          inputStyle: AppTextStyle.bodyMedium,
          inputWeight: AppFontWeight.regular,
          labelWeight: AppFontWeight.extraBold,
          labelStyle: AppTextStyle.titleSmall,
          borderWidth: 1.5,
          borderRadius: 12.0,
          borderColor: colorScheme.outlineVariant.withOpacity(0.3),
          focusedBorderColor: colorScheme.primary,
          backgroundColor: colorScheme.surfaceContainerLowest,
          variant: AppInputVariant.filled,
          hint: 'Contraseña',
          label: 'Contraseña',
          prefixIcon: const AppIcon(icon: Icons.lock_outline),
          type: _showPassword ? AppInputType.text : AppInputType.password,
          suffixIcon: IconButton(
            icon: AppIcon(
              icon: _showPassword ? Icons.visibility_off : Icons.visibility,
            ),
            onPressed: () => setState(() => _showPassword = !_showPassword),
          ),
          validator: (value) {
            if (value?.isEmpty ?? true) {
              return 'Por favor ingresa tu contraseña';
            }
            if (value!.length < 6) {
              return 'La contraseña debe tener al menos 6 caracteres';
            }
            return null;
          },
        ),
        const SizedBox(height: AppSpacing.lg),
        if (!_isLogin) ...[
          AppInput(
            controller: _passwordRepeatController,
            inputStyle: AppTextStyle.bodyMedium,
            inputWeight: AppFontWeight.regular,
            labelWeight: AppFontWeight.extraBold,
            labelStyle: AppTextStyle.titleSmall,
            borderWidth: 1.5,
            borderRadius: 12.0,
            borderColor: colorScheme.outlineVariant.withOpacity(0.3),
            focusedBorderColor: colorScheme.primary,
            backgroundColor: colorScheme.surfaceContainerLowest,
            variant: AppInputVariant.filled,
            hint: 'Repite tu contraseña',
            label: 'Repite tu contraseña',
            prefixIcon: const AppIcon(icon: Icons.lock_outline),
            type: _showPassword ? AppInputType.text : AppInputType.password,
            suffixIcon: IconButton(
              icon: AppIcon(
                icon: _showPassword ? Icons.visibility_off : Icons.visibility,
              ),
              onPressed: () => setState(() => _showPassword = !_showPassword),
            ),
            validator: (value) {
              if (value?.isEmpty ?? true) {
                return 'Por favor ingresa tu contraseña';
              }
              if (value!.length < 6) {
                return 'La contraseña debe tener al menos 6 caracteres';
              }
              return null;
            },
          ),
        ],
        //const SizedBox(height: AppSpacing.xl),
        //const SizedBox(height: AppSpacing.lg),
        if (_isLogin) ...[
          Align(
            alignment: Alignment.centerRight,
            child: AppButton(
              label: '¿Olvidaste tu contraseña?',
              size: AppButtonSize.sm,
              onPressed: () {
                // TODO: Implement forgot password
              },
              variant: AppButtonVariant.text,
            ),
          ),
        ],

        //const SizedBox(height: AppSpacing.xl),
      ],
    );
  }

  Widget _buildSocialButtons() {
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState.isLoading;

    return Column(
      children: [
        AppButton(
          label: _isLogin ? 'Iniciar sesión' : 'Crear cuenta',
          onPressed: isLoading ? null : _handleAuth,
          variant: AppButtonVariant.primary,
          size: AppButtonSize.lg,
          isFullWidth: true,
          isLoading: isLoading,
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            const Expanded(child: AppDivider()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: AppText(
                'o continúa con',
                style: AppTextStyle.bodyMedium,
                color:
                    Theme.of(context).colorScheme.onBackground.withOpacity(0.6),
              ),
            ),
            const Expanded(child: AppDivider()),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildSocialButton(
              'https://cdn-icons-png.flaticon.com/512/2991/2991148.png',
              isLoading ? null : _handleGoogleSignIn,
            ),
            const SizedBox(width: AppSpacing.lg),
            _buildSocialButton(
              'https://cdn-icons-png.flaticon.com/512/0/747.png',
              isLoading ? null : _handleAppleSignIn,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSocialButton(String iconUrl, VoidCallback? onPressed) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.1),
        ),
      ),
      child: IconButton(
        onPressed: onPressed == null ? null : () => onPressed(),
        icon: Image.network(iconUrl, width: 24, height: 24),
      ),
    );
  }

  Widget _buildFooter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AppText(
          _isLogin ? '¿No tienes una cuenta?' : '¿Ya tienes una cuenta?',
          style: AppTextStyle.bodyMedium,
          color: Theme.of(context).colorScheme.onBackground.withOpacity(0.6),
        ),
        TextButton(
          onPressed: () => setState(() => _isLogin = !_isLogin),
          child: AppText(
            _isLogin ? 'Regístrate' : 'Inicia sesión',
            style: AppTextStyle.bodyMedium,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ],
    );
  }
}
