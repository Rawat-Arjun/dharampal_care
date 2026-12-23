import 'package:dharampal_care/app/theme/app_colors.dart';
import 'package:dharampal_care/app/theme/app_spacing.dart';
import 'package:dharampal_care/app/theme/app_text_styles.dart';
import 'package:dharampal_care/features/auth/domain/auth_validators.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Six-position OTP input.
///
/// A single hidden text field captures digits and the boxes above it show one
/// digit per position. This keeps typing, pasting and backspace behaviour
/// predictable while giving patients a clear visual target for all six digits.
class OtpInput extends StatefulWidget {
  const OtpInput({
    super.key,
    required this.controller,
    required this.semanticsLabel,
    this.hasError = false,
    this.onChanged,
    this.fieldKey,
    this.enabled = true,
  });

  final TextEditingController controller;

  /// Accessibility label describing the input, for example "6-digit OTP".
  final String semanticsLabel;

  /// Whether the boxes should be styled as an error state.
  final bool hasError;

  /// Called whenever the entered digits change.
  final ValueChanged<String>? onChanged;

  /// Optional key applied to the underlying text field.
  final Key? fieldKey;

  /// Whether the patient can enter digits.
  final bool enabled;

  @override
  State<OtpInput> createState() => _OtpInputState();
}

class _OtpInputState extends State<OtpInput> {
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_refresh);
    _focusNode.addListener(_refresh);
  }

  @override
  void didUpdateWidget(OtpInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_refresh);
      widget.controller.addListener(_refresh);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_refresh);
    _focusNode.removeListener(_refresh);
    _focusNode.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final String value = widget.controller.text;
    final int boxCount = AuthValidators.otpLength;
    final int activeIndex = value.length < boxCount
        ? value.length
        : boxCount - 1;

    return Semantics(
      label: widget.semanticsLabel,
      value: value,
      textField: true,
      onTap: _focusNode.requestFocus,
      child: Stack(
        children: <Widget>[
          Row(
            children: <Widget>[
              for (int index = 0; index < boxCount; index++) ...<Widget>[
                if (index > 0) const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Container(
                    key: ValueKey<String>('otpBox$index'),
                    height: 56,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppRadius.mdAll,
                      border: Border.all(
                        color: widget.hasError
                            ? AppColors.error
                            : (_focusNode.hasFocus && index == activeIndex
                                  ? AppColors.primary
                                  : AppColors.inputBorder),
                        width:
                            widget.hasError ||
                                (_focusNode.hasFocus && index == activeIndex)
                            ? 2
                            : 1.5,
                      ),
                    ),
                    child: Text(
                      index < value.length ? value[index] : '',
                      style: AppTextStyles.headingSmall,
                    ),
                  ),
                ),
              ],
            ],
          ),
          Positioned.fill(
            child: ExcludeSemantics(
              child: TextField(
                key: widget.fieldKey,
                controller: widget.controller,
                enabled: widget.enabled,
                focusNode: _focusNode,
                keyboardType: TextInputType.number,
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(boxCount),
                ],
                maxLength: boxCount,
                showCursor: false,
                enableSuggestions: false,
                autocorrect: false,
                onChanged: widget.onChanged,
                style: const TextStyle(
                  color: Colors.transparent,
                  fontSize: 1,
                  height: 1,
                ),
                cursorColor: Colors.transparent,
                decoration: const InputDecoration(
                  counterText: '',
                  filled: false,
                  fillColor: Colors.transparent,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
