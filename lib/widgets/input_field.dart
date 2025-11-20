// Reusable input field (affordability, trust, coordination)

import 'package:flutter/material.dart';

class InputField extends StatelessWidget {
  final TextEditingController controller;
  final String? label;
  final String? hint;
  final TextInputType? type;
  final bool obscure;
  final String? Function(String?)? validator;
  final Widget? prefix;
  final Widget? suffix;
  final Key? fieldKey;

  const InputField({
    super.key,
    required this.controller,
    this.label,
    this.hint,
    this.type,
    this.obscure = false,
    this.validator,
    this.prefix,
    this.suffix,
    this.fieldKey,
  });

  @override
  Widget build(BuildContext context) {
    final field = TextFormField(
      key: fieldKey,
      controller: controller,
      keyboardType: type,
      obscureText: obscure,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint ?? label,
        prefixIcon: prefix,
        suffixIcon: suffix,
      ),
    );

    if (label == null) return field;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label!,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 6),
        field,
      ],
    );
  }
}
