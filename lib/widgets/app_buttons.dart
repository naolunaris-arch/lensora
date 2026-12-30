import 'package:flutter/material.dart';
import 'package:lensora/theme/app_colors.dart';
import 'package:lensora/theme/app_spacing.dart';
import 'package:lensora/theme/app_typography.dart';
import 'package:lensora/widgets/app_motion.dart';

enum FixxButtonVariant {
  primary,
  secondaryInk,
  outline,
  dangerSolid,
  destructiveText,
}

/// 5 Varian Tombol resmi Lensora FIXX (`DESIGN.md` §5.1).
///
/// - Nol drop shadow (`elevation: 0`).
/// - Micro-interaction pressed scale `0.98` (110ms) agar responsif dan tidak kaku.
/// - Menjamin target sentuh minimum `48dp` pada seluruh kontrol.
class FixxButton extends StatefulWidget {
  const FixxButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = FixxButtonVariant.primary,
    this.fullWidth = true,
    this.compact = false,
    this.pill = false,
    this.leading,
    this.trailing,
    this.semanticLabel,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final FixxButtonVariant variant;
  final bool fullWidth;
  final bool compact;
  final bool pill;
  final Widget? leading;
  final Widget? trailing;
  final String? semanticLabel;
  final bool isLoading;

  @override
  State<FixxButton> createState() => _FixxButtonState();
}

class _FixxButtonState extends State<FixxButton> {
  bool _pressed = false;

  double get _visualHeight {
    if (widget.compact) return 44;
    if (widget.pill) {
      return widget.variant == FixxButtonVariant.outline ? 48 : 50;
    }
    return switch (widget.variant) {
      FixxButtonVariant.primary => 52,
      FixxButtonVariant.secondaryInk => 48,
      FixxButtonVariant.outline => 48,
      FixxButtonVariant.dangerSolid => 48,
      FixxButtonVariant.destructiveText => 48,
    };
  }

  double get _radius {
    if (widget.pill) return AppRadius.full;
    return widget.compact ? AppRadius.cardAction : AppRadius.control;
  }

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null && !widget.isLoading;
    final disableAnim = MediaQuery.of(context).disableAnimations;

    Color bgColor;
    Color pressedColor;
    Color fgColor;
    BorderSide borderSide = BorderSide.none;

    switch (widget.variant) {
      case FixxButtonVariant.primary:
        bgColor = enabled
            ? (_pressed ? AppColors.btnPrimaryPressed : AppColors.btnPrimaryBg)
            : AppColors.btnDisabledBg;
        pressedColor = AppColors.btnPrimaryPressed;
        fgColor = enabled ? AppColors.btnPrimaryFg : AppColors.btnDisabledFg;
      case FixxButtonVariant.secondaryInk:
        bgColor = enabled
            ? (_pressed ? AppColors.btnInkPressed : AppColors.btnInkBg)
            : AppColors.btnDisabledBg;
        pressedColor = AppColors.btnInkPressed;
        fgColor = enabled ? AppColors.btnInkFg : AppColors.btnDisabledFg;
      case FixxButtonVariant.outline:
        bgColor = _pressed ? AppColors.alabaster : AppColors.btnOutlineBg;
        pressedColor = AppColors.alabaster;
        fgColor = enabled ? AppColors.btnOutlineFg : AppColors.btnDisabledFg;
        borderSide = BorderSide(
          color: enabled
              ? (_pressed ? AppColors.ink : AppColors.btnOutlineBorder)
              : AppColors.hairline,
        );
      case FixxButtonVariant.dangerSolid:
        bgColor = enabled
            ? (_pressed ? AppColors.btnDangerPressed : AppColors.btnDangerBg)
            : AppColors.btnDisabledBg;
        pressedColor = AppColors.btnDangerPressed;
        fgColor = enabled ? AppColors.btnDangerFg : AppColors.btnDisabledFg;
      case FixxButtonVariant.destructiveText:
        bgColor = _pressed ? AppColors.dangerBg : Colors.transparent;
        pressedColor = AppColors.dangerBg;
        fgColor = enabled ? AppColors.dangerFg : AppColors.btnDisabledFg;
    }

    final textStyle = widget.variant == FixxButtonVariant.destructiveText
        ? AppTypography.bodyMain(
            color: fgColor,
            weight: FontWeight.w600,
          )
        : AppTypography.labelButton(color: fgColor).copyWith(
            fontSize: widget.compact ? 13 : 14,
          );

    final button = AnimatedScale(
      scale: (!disableAnim && enabled && _pressed) ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOutCubic,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: _visualHeight < AppSpacing.minTouchTarget
              ? AppSpacing.minTouchTarget
              : _visualHeight,
          minWidth:
              widget.fullWidth ? double.infinity : AppSpacing.minTouchTarget,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onPressed,
            onHighlightChanged: enabled ? _setPressed : null,
            borderRadius: BorderRadius.circular(_radius),
            splashColor: pressedColor.withValues(alpha: 0.14),
            highlightColor: Colors.transparent,
            child: Center(
              heightFactor: 1.0,
              widthFactor: widget.fullWidth ? null : 1.0,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                curve: Curves.easeOut,
                height: _visualHeight,
                width: widget.fullWidth ? double.infinity : null,
                padding: EdgeInsets.symmetric(
                  horizontal: widget.compact ? AppSpacing.lg : AppSpacing.xl,
                ),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(_radius),
                  border: borderSide == BorderSide.none
                      ? null
                      : Border.fromBorderSide(borderSide),
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 160),
                  child: widget.isLoading
                      ? Row(
                          key: const ValueKey<String>('loading'),
                          mainAxisSize: widget.fullWidth
                              ? MainAxisSize.max
                              : MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            FixxHorizonLoader(
                              size: 16,
                              color: fgColor,
                              semanticLabel: 'Memproses',
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Text(
                              'Memproses...',
                              style: textStyle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        )
                      : Row(
                          key: const ValueKey<String>('idle'),
                          mainAxisSize: widget.fullWidth
                              ? MainAxisSize.max
                              : MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            if (widget.leading != null) ...<Widget>[
                              widget.leading!,
                              const SizedBox(width: AppSpacing.xs),
                            ],
                            Flexible(
                              child: Text(
                                widget.label,
                                style: textStyle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                              ),
                            ),
                            if (widget.trailing != null) ...<Widget>[
                              const SizedBox(width: AppSpacing.xs),
                              widget.trailing!,
                            ],
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel ?? widget.label,
      child: button,
    );
  }
}
