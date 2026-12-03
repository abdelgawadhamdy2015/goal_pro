import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';

class GoalProInput extends StatefulWidget {
  const GoalProInput({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.initialValue,
    this.focusNode,
    this.errorText,
    this.isValid = false,
    this.enabled = true,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.prefixIcon,
    this.onChanged,
    this.onSubmitted,
    this.validator,
    this.inputFormatters,
    this.autofocus = false,
  });

  final String label;
  final String? hint;
  final TextEditingController? controller;
  final String? initialValue;
  final FocusNode? focusNode;

  /// Non-null => error state (red border, tinted fill, warning icon).
  /// Map 422 field errors here.
  final String? errorText;

  /// true => valid state (mint/emerald border + check icon).
  final bool isValid;
  final bool enabled;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final IconData? prefixIcon;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FormFieldValidator<String>? validator;
  final List<TextInputFormatter>? inputFormatters;
  final bool autofocus;

  @override
  State<GoalProInput> createState() => _GoalProInputState();
}

class _GoalProInputState extends State<GoalProInput> {
  late bool _obscured = widget.obscureText;

  Widget? _suffix(ColorScheme scheme, bool hasError, bool valid) {
    if (widget.obscureText) {
      return IconButton(
        // IconButton is 48x48 by default (M3).
        onPressed: widget.enabled
            ? () => setState(() => _obscured = !_obscured)
            : null,
        icon: Icon(
          _obscured ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        ),
      );
    }
    if (hasError) {
      return const Padding(
        padding: EdgeInsetsDirectional.only(end: AppSpacing.md),
        child: Icon(Icons.warning_amber_rounded, color: AppColors.error),
      );
    }
    if (valid) {
      return Padding(
        padding: const EdgeInsetsDirectional.only(end: AppSpacing.md),
        child: Icon(Icons.check_rounded, color: scheme.primary),
      );
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final hasError = widget.errorText != null;
    final valid = widget.isValid && !hasError;

    OutlineInputBorder border(Color c, double w) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: c, width: w),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.label,
          style: theme.textTheme.labelLarge?.copyWith(
            color: widget.enabled ? scheme.onSurface : theme.disabledColor,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextFormField(
          controller: widget.controller,
          initialValue: widget.controller == null ? widget.initialValue : null,
          focusNode: widget.focusNode,
          enabled: widget.enabled,
          autofocus: widget.autofocus,
          obscureText: _obscured,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          onChanged: widget.onChanged,
          onFieldSubmitted: widget.onSubmitted,
          validator: widget.validator,
          inputFormatters: widget.inputFormatters,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: hasError ? AppColors.error : null,
          ),
          decoration: InputDecoration(
            hintText: widget.hint,
            errorText: widget.errorText,
            errorMaxLines: 2,
            fillColor: hasError
                ? (isDark ? AppColors.error.withAlpha(28) : AppColors.errorBg)
                : null,
            enabledBorder: valid ? border(scheme.primary, 1.5) : null,
            prefixIcon:
                widget.prefixIcon == null ? null : Icon(widget.prefixIcon),
            suffixIcon: _suffix(scheme, hasError, valid),
          ),
        ),
      ],
    );
  }
}
