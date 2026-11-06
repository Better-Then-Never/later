import 'package:flutter/material.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_palette.dart';

/// 325×55 outlined input of the auth screens, with an optional show/hide
/// toggle for passwords.
class AuthTextField extends StatefulWidget {
  const AuthTextField({
    super.key,
    required this.hint,
    required this.controller,
    this.obscure = false,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.maxLength,
  });

  final String hint;
  final TextEditingController controller;
  final bool obscure;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;

  /// Most characters the field takes (the rules' limit); none when null.
  final int? maxLength;

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 325,
      height: 55,
      child: TextField(
        controller: widget.controller,
        obscureText: widget.obscure && _hidden,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        autofillHints: widget.autofillHints,
        maxLength: widget.maxLength,
        style: const TextStyle(fontSize: 20.0),
        decoration: InputDecoration(
          hintText: widget.hint,
          counterText: '',
          suffixIcon: widget.obscure
              ? IconButton(
                  tooltip: _hidden
                      ? context.l10n.authShowPassword
                      : context.l10n.authHidePassword,
                  icon: Image.asset(
                    _hidden
                        ? AppIcons.authPasswordShown
                        : AppIcons.authPasswordHidden,
                    width: 25.0,
                    height: 25.0,
                  ),
                  onPressed: () => setState(() => _hidden = !_hidden),
                )
              : null,
          enabledBorder: OutlineInputBorder(
            borderRadius: AppRadii.lCircular,
            borderSide: BorderSide(
              width: 1.5,
              color: context.palette.textPrimary,
            ),
          ),
          border: const OutlineInputBorder(borderRadius: AppRadii.lCircular),
        ),
      ),
    );
  }
}
