import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/dev_accounts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../router/app_routes.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/auth/auth_event.dart';
import '../../bloc/auth/auth_state.dart';
import '../../widgets/auth/auth_header.dart';
import '../../widgets/auth/password_field.dart';
import '../../core/utils/responsive.dart';
import '../../widgets/common/app_dialog.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthBloc>().add(AuthLoginRequested(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        ));
  }

  void _fill(DevAccount account) {
    _emailController.text = account.email;
    _passwordController.text = account.password;
  }

  @override
  Widget build(BuildContext context) {
    final isLoading =
        context.select<AuthBloc, bool>((bloc) => bloc.state is AuthLoading);
    final t = Theme.of(context).textTheme;

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthError) {
          showErrorDialog(context, title: 'Gagal Masuk', message: state.message);
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              context.sidePadding(24, Breakpoints.narrowMax),
              32,
              context.sidePadding(24, Breakpoints.narrowMax),
              24,
            ),
            child: AutofillGroup(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const AuthHeader(
                      title: 'Selamat Datang 👋',
                      subtitle:
                          'Masuk untuk menemukan kegiatan kampus yang kamu minati.',
                    ),
                    const SizedBox(height: 32),
                    TextFormField(
                      controller: _emailController,
                      validator: Validators.email,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.mail_outline_rounded),
                      ),
                    ),
                    const SizedBox(height: 16),
                    PasswordField(
                      controller: _passwordController,
                      label: 'Password',
                      validator: Validators.password,
                      textInputAction: TextInputAction.done,
                      onSubmitted: _submit,
                      autofillHints: const [AutofillHints.password],
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: isLoading ? null : _submit,
                      child: isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2.5, color: Colors.white),
                            )
                          : const Text('Login'),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Belum punya akun?',
                            style: t.bodyMedium
                                ?.copyWith(color: AppColors.textSecondary)),
                        TextButton(
                          onPressed: isLoading
                              ? null
                              : () => context.go(Routes.register),
                          child: const Text('Daftar'),
                        ),
                      ],
                    ),
                    if (kDebugMode) ...[
                      const SizedBox(height: 16),
                      Text('Akun demo (debug)',
                          textAlign: TextAlign.center,
                          style: t.labelMedium
                              ?.copyWith(color: AppColors.textSecondary)),
                      const SizedBox(height: 8),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        children: [
                          for (final a in devAccounts)
                            ActionChip(
                              label: Text(a.label),
                              onPressed: () => _fill(a),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
