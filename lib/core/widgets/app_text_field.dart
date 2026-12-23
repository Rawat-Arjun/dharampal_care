import 'package:dharampal_care/app/theme/app_colors.dart';
import 'package:dharampal_care/app/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// Reusable, themed text field for Dharampal Care.
///
/// Borders, colors, padding and typography come from the app theme. Use
/// [errorText] to show a validation message directly, or pass [validator] and
/// wrap the field in a [Form] to validate on submit.
///
/// When [obscureText] is true and no [suffixIcon] is supplied, an eye button
/// is added automatically so the patient can show or hide the password.
///
/// ```dart
/// AppTextField(
///   label: 'Mobile number',
///   hintText: 'Enter your 10-digit mobile number',
///   prefixIcon: const Icon(Icons.phone_outlined),
///   keyboardType: TextInputType.phone,
///   errorText: _phoneError,
/// )
/// ```
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    this.label,
    this.hintText,
    this.controller,
    this.prefixIcon,
    this.suffixIcon,
    this.onSuffixIconPressed,
    this.errorText,
    this.obscureText = false,
    this.enabled = true,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.validator,
  });

  /// Label shown in the field (floats above the input when focused or filled).
  final String? label;

  /// Placeholder text shown while the field is empty.
  final String? hintText;

  /// Controller for reading and setting the field's text.
  final TextEditingController? controller;

  /// Optional icon shown at the start of the field.
  final Widget? prefixIcon;

  /// Optional widget shown at the end of the field. When [obscureText] is
  /// true, this replaces the built-in password visibility toggle.
  final Widget? suffixIcon;

  /// Makes [suffixIcon] tappable when provided.
  final VoidCallback? onSuffixIconPressed;

  /// Validation message shown below the field. When non-null, the field is
  /// styled as an error.
  final String? errorText;

  /// Hides the entered text, for passwords and other sensitive input.
  final bool obscureText;

  /// Whether the field accepts input.
  final bool enabled;

  /// Keyboard layout to show, for example [TextInputType.phone].
  final TextInputType? keyboardType;

  /// Action button shown on the keyboard, for example
  /// [TextInputAction.next].
  final TextInputAction? textInputAction;

  /// Called whenever the text in the field changes.
  final ValueChanged<String>? onChanged;

  /// Optional validator used inside a [Form].
  final FormFieldValidator<String>? validator;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _isObscured;

  @override
  void initState() {
    super.initState();
    _isObscured = widget.obscureText;
  }

  @override
  void didUpdateWidget(AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.obscureText != oldWidget.obscureText) {
      _isObscured = widget.obscureText;
    }
  }

  void _toggleObscured() {
    setState(() {
      _isObscured = !_isObscured;
    });
  }

  Widget? _buildSuffixIcon() {
    if (widget.suffixIcon != null) {
      if (widget.onSuffixIconPressed == null) {
        return widget.suffixIcon;
      }
      return IconButton(
        onPressed: widget.enabled ? widget.onSuffixIconPressed : null,
        icon: widget.suffixIcon!,
        color: AppColors.textSecondary,
      );
    }

    if (!widget.obscureText) {
      return null;
    }

    return IconButton(
      onPressed: widget.enabled ? _toggleObscured : null,
      icon: Icon(
        _isObscured ? Icons.visibility_outlined : Icons.visibility_off_outlined,
      ),
      color: AppColors.textSecondary,
      tooltip: _isObscured ? 'Show password' : 'Hide password',
    );
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      enabled: widget.enabled,
      obscureText: widget.obscureText && _isObscured,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      onChanged: widget.onChanged,
      validator: widget.validator,
      style: AppTextStyles.bodyLarge.copyWith(
        color: widget.enabled ? AppColors.textPrimary : AppColors.disabledText,
      ),
      cursorColor: AppColors.primary,
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hintText,
        prefixIcon: widget.prefixIcon,
        suffixIcon: _buildSuffixIcon(),
        errorText: widget.errorText,
        errorMaxLines: 2,
      ),
    );
  }
}
