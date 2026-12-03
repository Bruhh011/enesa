import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/auth/auth_event.dart';

/// Halaman sementara untuk fitur yang dibuat pada tahap berikutnya.
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({
    super.key,
    required this.title,
    this.message = 'Halaman ini akan dibuat pada tahap berikutnya.',
    this.showLogout = false,
  });
  final String title;
  final String message;
  final bool showLogout;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message, textAlign: TextAlign.center),
              if (showLogout) ...[
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () =>
                      context.read<AuthBloc>().add(const AuthLogoutRequested()),
                  child: const Text('Keluar'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
