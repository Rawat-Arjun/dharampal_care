import 'package:dharampal_care/app/theme/app_colors.dart';
import 'package:dharampal_care/app/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
    this.helperText,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.onTap,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.showPasswordTooltip = 'Show password',
    this.hidePasswordTooltip = 'Hide password',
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

  /// Optional helper message shown below the field when there is no error.
  final String? helperText;

  /// Hides the entered text, for passwords and other sensitive input.
  final bool obscureText;

  /// Whether the field accepts input.
  final bool enabled;

  /// When true, the field displays a value but cannot be typed into directly.
  final bool readOnly;

  /// Called when the field is tapped, for example to open a date picker.
  final VoidCallback? onTap;

  /// Keyboard layout to show, for example [TextInputType.phone].
  final TextInputType? keyboardType;

  /// Action button shown on the keyboard, for example
  /// [TextInputAction.next].
  final TextInputAction? textInputAction;

  /// Controls how the keyboard capitalizes entered text.
  final TextCapitalization textCapitalization;

  /// Optional formatters that restrict or format the entered text.
  final List<TextInputFormatter>? inputFormatters;

  /// Tooltip and semantics label for the button that shows a hidden password.
  final String showPasswordTooltip;

  /// Tooltip and semantics label for the button that hides a visible password.
  final String hidePasswordTooltip;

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
      tooltip: _isObscured
          ? widget.showPasswordTooltip
          : widget.hidePasswordTooltip,
    );
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      onTap: widget.onTap,
      obscureText: widget.obscureText && _isObscured,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      inputFormatters: widget.inputFormatters,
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
        errorMaxLines: 3,
        helperText: widget.helperText,
        helperMaxLines: 2,
      ),
    );
  }
}
