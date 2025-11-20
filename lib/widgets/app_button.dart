// Reusable button (affordability, trust, coordination)

import 'package:flutter/material.dart';

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final bool primary;
  final Key? buttonKey;

  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.loading = false,
    this.primary = true,
    this.buttonKey,
  });

  @override
  Widget build(BuildContext context) {
    final style = primary
        ? Theme.of(context).elevatedButtonTheme.style
        : ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent, foregroundColor: Colors.white);
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        key: buttonKey,
        style: style,
        onPressed: loading ? null : onPressed,
        child: loading
            ? const SizedBox(
                height: 18,
                width: 18,
                child: CircularProgressIndicator(strokeWidth: 2))
            : Text(label),
      ),
    );
  }
}
