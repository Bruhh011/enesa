import 'package:flutter/material.dart';

/// Field read-only yang membuka picker (tanggal / jam) saat disentuh.
class PickerField extends StatelessWidget {
  const PickerField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    required this.onTap,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      onTap: onTap,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
      ),
    );
  }
}
