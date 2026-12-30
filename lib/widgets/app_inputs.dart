import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lensora/theme/app_colors.dart';
import 'package:lensora/theme/app_spacing.dart';
import 'package:lensora/theme/app_typography.dart';

/// Input field standar Lensora FIXX (`DESIGN.md` §5.2).
///
/// - Idle: latar `#F6F7F7`, r=12, tanpa border.
/// - Focus: latar `#FFFFFF`, border `1.5px #047857`.
/// - Error: latar `#FFFFFF`, border `1.5px #B91C1C` + teks error di bawah.
class FixxTextField extends StatefulWidget {
  const FixxTextField({
    super.key,
    required this.label,
    this.controller,
    this.hintText,
    this.errorText,
    this.helperText,
    this.obscureText = false,
    this.showPasswordToggle = false,
    this.keyboardType,
    this.textInputAction,
    this.maxLines = 1,
    this.minLines,
    this.readOnly = false,
    this.prefixText,
    this.prefixIcon,
    this.suffix,
    this.onChanged,
    this.onSubmitted,
    this.tabularNumbers = false,
    this.inputFormatters,
    this.showIdleBorder = false,
  });

  final String label;
  final TextEditingController? controller;
  final String? hintText;
  final String? errorText;
  final String? helperText;
  final bool obscureText;
  final bool showPasswordToggle;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final int maxLines;
  final int? minLines;
  final bool readOnly;
  final String? prefixText;
  final Widget? prefixIcon;
  final Widget? suffix;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool tabularNumbers;
  final List<TextInputFormatter>? inputFormatters;
  final bool showIdleBorder;

  @override
  State<FixxTextField> createState() => _FixxTextFieldState();
}

class _FixxTextFieldState extends State<FixxTextField> {
  final FocusNode _focusNode = FocusNode();
  bool _focused = false;
  late bool _obscured;

  @override
  void initState() {
    super.initState();
    _obscured = widget.obscureText;
    _focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (mounted) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_onFocusChange)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;
    final fillColor =
        (_focused || hasError) ? AppColors.inputFocusBg : AppColors.inputIdleBg;
    final borderColor = hasError
        ? AppColors.inputErrorBorder
        : _focused
            ? AppColors.inputFocusBorder
            : widget.showIdleBorder
                ? AppColors.borderControl
                : Colors.transparent;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (widget.label.isNotEmpty) ...<Widget>[
          Text(
            widget.label,
            style: AppTypography.bodySmall(
              color: AppColors.textPrimary,
              weight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: BorderRadius.circular(AppRadius.control),
            border: Border.all(
              color: borderColor,
              width: (_focused || hasError) ? 1.5 : 1,
            ),
          ),
          child: TextField(
            focusNode: _focusNode,
            controller: widget.controller,
            obscureText: _obscured,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            maxLines: widget.obscureText ? 1 : widget.maxLines,
            minLines: widget.minLines,
            readOnly: widget.readOnly,
            inputFormatters: widget.inputFormatters,
            onChanged: widget.onChanged,
            onSubmitted: widget.onSubmitted,
            style: AppTypography.bodyMain(
              weight: _focused ? FontWeight.w500 : FontWeight.w400,
              tabular: widget.tabularNumbers,
            ),
            decoration: InputDecoration(
              hintText: widget.hintText,
              hintStyle: AppTypography.bodyMain(
                color: AppColors.textMuted,
                tabular: widget.tabularNumbers,
              ),
              prefixText: widget.prefixText,
              prefixStyle: AppTypography.bodyMain(
                weight: FontWeight.w600,
                tabular: true,
              ),
              prefixIcon: widget.prefixIcon,
              suffixIcon: widget.showPasswordToggle
                  ? IconButton(
                      onPressed: () => setState(() => _obscured = !_obscured),
                      tooltip: _obscured
                          ? 'Tampilkan kata sandi'
                          : 'Sembunyikan kata sandi',
                      icon: Icon(
                        _obscured
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 20,
                        color: AppColors.textMuted,
                      ),
                    )
                  : widget.suffix,
              border: InputBorder.none,
              isDense: false,
              contentPadding: EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: widget.maxLines > 1 ? AppSpacing.md : AppSpacing.sm,
              ),
            ),
          ),
        ),
        if (hasError) ...<Widget>[
          const SizedBox(height: AppSpacing.xxs),
          Text(
            widget.errorText!,
            style: AppTypography.bodySmall(color: AppColors.dangerFg),
          ),
        ] else if (widget.helperText != null) ...<Widget>[
          const SizedBox(height: AppSpacing.xxs),
          Text(
            widget.helperText!,
            style: AppTypography.bodySmall(color: AppColors.textMuted),
          ),
        ],
      ],
    );
  }
}

/// Search Bar berbentuk pill (`r=22px`, tinggi `48dp`, latar `#F6F7F7`).
class FixxSearchBar extends StatefulWidget {
  const FixxSearchBar({
    super.key,
    required this.hintText,
    this.controller,
    this.onChanged,
  });

  final String hintText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;

  @override
  State<FixxSearchBar> createState() => _FixxSearchBarState();
}

class _FixxSearchBarState extends State<FixxSearchBar> {
  final FocusNode _focusNode = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (mounted) setState(() => _focused = _focusNode.hasFocus);
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(
          color: _focused ? AppColors.emerald : AppColors.borderControl,
          width: _focused ? 1.5 : 1,
        ),
      ),
      child: TextField(
        focusNode: _focusNode,
        controller: widget.controller,
        onChanged: widget.onChanged,
        style: AppTypography.bodyMedium(color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: widget.hintText,
          hintStyle: AppTypography.bodyMedium(color: AppColors.textMuted),
          suffixIcon: const Icon(
            Icons.search_rounded,
            size: 19,
            color: AppColors.textPrimary,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: AppSpacing.sm,
          ),
        ),
      ),
    );
  }
}
