import 'package:flutter/material.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/i18n/strings.g.dart';

/// White rounded text field used on the login and sign up screens.
/// A hidden field gets an eye button that shows what was typed.
class AuthTextField extends StatefulWidget {
  const new({
    super.key,
    required this.hintText,
    this.keyboardType,
    this.obscureText = false,
    this.controller,
  });

  final String hintText;
  final TextInputType? keyboardType;
  final bool obscureText;
  final TextEditingController? controller;

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  late bool _hidden = widget.obscureText;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return TextField(
      controller: widget.controller,
      keyboardType: widget.keyboardType,
      obscureText: _hidden,
      decoration: InputDecoration(
        hintText: widget.hintText,
        suffixIcon: widget.obscureText
            ? IconButton(
                // Also read out by screen readers
                tooltip: _hidden ? t.auth.showPassword : t.auth.hidePassword,
                color: mutedColor,
                icon: Icon(
                  _hidden
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () => setState(() => _hidden = !_hidden),
              )
            : null,
        filled: true,
        fillColor: white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
