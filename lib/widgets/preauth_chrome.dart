import 'package:flutter/material.dart';
import 'package:lensora/theme/app_colors.dart';
import 'package:lensora/theme/app_spacing.dart';
import 'package:lensora/theme/app_typography.dart';
import 'package:lensora/widgets/kyc_progress_bar.dart';

/// Aura radial datar lembut khas `minimalism.figcraft` (tanpa drop shadow, 0% biru).
class MinimalismAmbientAura extends StatelessWidget {
  const MinimalismAmbientAura({
    super.key,
    required this.diameter,
    required this.color,
    this.peakOpacity = 0.85,
  });

  final double diameter;
  final Color color;
  final double peakOpacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: Container(
          width: diameter,
          height: diameter,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: <Color>[
                color.withValues(alpha: peakOpacity),
                color.withValues(alpha: peakOpacity * 0.55),
                color.withValues(alpha: 0),
              ],
              stops: const <double>[0.0, 0.48, 1.0],
            ),
          ),
        ),
      ),
    );
  }
}

/// AppBar editorial minimalis untuk Seksi 01 (`M01`, `M01B`, `M02A`–`M02E`):
/// - Chevron kembali kiri (`>= 48x48dp`)
/// - Judul tengah huruf kapital tracked `Inter SemiBold 11px #5C6473`
/// - Aksi kanan opsional (counter langkah `1/4` atau tautan `Keluar`)
/// - Garis batas bawah `1px #E8EBEE` atau progress bar `2px #047857` penuh
class MinimalismPreAuthAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const MinimalismPreAuthAppBar({
    super.key,
    required this.title,
    this.onBack,
    this.trailing,
    this.kycStep,
    this.backgroundColor = AppColors.bgCanvas,
  });

  final String title;
  final VoidCallback? onBack;
  final Widget? trailing;
  final int? kycStep;
  final Color backgroundColor;

  @override
  Size get preferredSize => Size.fromHeight(kycStep != null ? 58 : 57);

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    final showBack = onBack != null || canPop;

    return Material(
      color: backgroundColor,
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox(
              height: 56,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: <Widget>[
                    SizedBox(
                      width: 64,
                      child: showBack
                          ? Align(
                              alignment: Alignment.centerLeft,
                              child: IconButton(
                                onPressed:
                                    onBack ?? () => Navigator.of(context).pop(),
                                tooltip: 'Kembali',
                                icon: const Icon(
                                  Icons.chevron_left_rounded,
                                  size: 26,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            )
                          : null,
                    ),
                    Expanded(
                      child: Text(
                        title.toUpperCase(),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.captionMicro(
                          
                        ).copyWith(letterSpacing: 1.4),
                      ),
                    ),
                    SizedBox(
                      width: 64,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: trailing,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (kycStep != null)
              KycProgressBar(currentStep: kycStep!)
            else
              const Divider(height: 1, thickness: 1, color: AppColors.hairline),
          ],
        ),
      ),
    );
  }
}

/// Label kicker langkah KYC (`LANGKAH 1 DARI 4` — `Inter SemiBold 11px #065F46`).
class MinimalismStepKicker extends StatelessWidget {
  const MinimalismStepKicker({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: AppTypography.captionMicro(
        color: AppColors.emeraldDeep,
      ).copyWith(letterSpacing: 1.2),
    );
  }
}

/// Footer menempel di bawah dengan garis tipis `1px #E8EBEE` (`minimalism.figcraft`).
class MinimalismStickyFooter extends StatelessWidget {
  const MinimalismStickyFooter({
    super.key,
    required this.child,
    this.backgroundColor = AppColors.bgCanvas,
    this.verticalPadding = AppSpacing.md,
  });

  final Widget child;
  final Color backgroundColor;
  final double verticalPadding;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        border: const Border(top: BorderSide(color: AppColors.hairline)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            28,
            verticalPadding,
            28,
            verticalPadding,
          ),
          child: child,
        ),
      ),
    );
  }
}
