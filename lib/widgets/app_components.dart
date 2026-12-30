import 'package:flutter/material.dart';
import 'package:lensora/theme/app_colors.dart';
import 'package:lensora/theme/app_spacing.dart';
import 'package:lensora/theme/app_typography.dart';

enum FixxCardStyle { soft, outlined, emeraldSoft, warn, danger }

/// Kartu datar Lensora FIXX — **Nol Drop Shadow** (`elevation: 0`).
class FixxCard extends StatelessWidget {
  const FixxCard({
    super.key,
    required this.child,
    this.style = FixxCardStyle.soft,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.radius = AppRadius.card,
    this.onTap,
  });

  final Widget child;
  final FixxCardStyle style;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color border) = switch (style) {
      FixxCardStyle.soft => (AppColors.cardSoftBg, AppColors.hairline),
      FixxCardStyle.outlined => (AppColors.white, AppColors.borderControl),
      FixxCardStyle.emeraldSoft => (
          AppColors.emeraldSoft,
          AppColors.emeraldBorder,
        ),
      FixxCardStyle.warn => (AppColors.warnBg, AppColors.warnBorder),
      FixxCardStyle.danger => (AppColors.dangerBg, AppColors.dangerBorder),
    };

    final decoration = BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: border),
    );

    if (onTap == null) {
      return Container(padding: padding, decoration: decoration, child: child);
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: Ink(padding: padding, decoration: decoration, child: child),
      ),
    );
  }
}

enum FixxBadgeTone { emerald, warning, danger, neutral, ink }

/// Status badge / pill FIXX dengan optional status dot `7x7px`.
class FixxStatusBadge extends StatelessWidget {
  const FixxStatusBadge({
    super.key,
    required this.label,
    this.tone = FixxBadgeTone.emerald,
    this.showDot = false,
  });

  final String label;
  final FixxBadgeTone tone;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, Color dotColor, Color? border) = switch (tone) {
      FixxBadgeTone.emerald => (
          AppColors.emeraldSoft,
          AppColors.emeraldDeep,
          AppColors.emerald,
          null,
        ),
      FixxBadgeTone.warning => (
          AppColors.warnBg,
          AppColors.ink,
          AppColors.warnFg,
          null,
        ),
      FixxBadgeTone.danger => (
          AppColors.white,
          AppColors.dangerFg,
          AppColors.dangerFg,
          AppColors.borderControl,
        ),
      FixxBadgeTone.neutral => (
          AppColors.alabaster,
          AppColors.secondary,
          AppColors.muted,
          AppColors.borderControl,
        ),
      FixxBadgeTone.ink => (
          AppColors.ink,
          AppColors.white,
          AppColors.white,
          null,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: border == null ? null : Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (showDot) ...<Widget>[
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              style: AppTypography.captionMicro(
                color: fg,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// Filter chip resmi FIXX (`r=16px`) dengan area sentuh minimal `48dp`.
class FixxFilterChip extends StatelessWidget {
  const FixxFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.full),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
            minWidth: AppSpacing.minTouchTarget,
          ),
          child: Center(
            widthFactor: 1.0,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: selected ? AppColors.ink : AppColors.white,
                borderRadius: BorderRadius.circular(AppRadius.full),
                border: selected
                    ? null
                    : Border.all(color: AppColors.borderControl),
              ),
              child: Text(
                label,
                style: AppTypography.bodySmall(
                  color: selected ? AppColors.white : AppColors.textSecondary,
                  weight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Top App Bar datar tanpa shadow, dipisahkan hairline 1px `#E8EBEE`.
class FixxAppBar extends StatelessWidget implements PreferredSizeWidget {
  const FixxAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.showBack = true,
    this.onBack,
    this.leading,
    this.trailing,
    this.showBottomHairline = true,
  });

  final String title;
  final String? subtitle;
  final bool showBack;
  final VoidCallback? onBack;
  final Widget? leading;
  final Widget? trailing;
  final bool showBottomHairline;

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgCanvas,
        border: showBottomHairline
            ? const Border(bottom: BorderSide(color: AppColors.hairline))
            : null,
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 60,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              children: <Widget>[
                if (leading != null)
                  leading!
                else if (showBack)
                  IconButton(
                    onPressed: onBack ?? () => Navigator.of(context).maybePop(),
                    tooltip: 'Kembali',
                    icon: const Icon(
                      Icons.chevron_left_rounded,
                      size: 26,
                      color: AppColors.textPrimary,
                    ),
                  )
                else
                  const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: AppTypography.headingSection(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: AppTypography.captionMicro(
                            weight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                if (trailing != null) ...<Widget>[
                  const SizedBox(width: AppSpacing.xs),
                  trailing!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Header seksi dengan tautan aksi kanan opsional (`Semua`, `Kalender`, dll.).
class FixxSectionHeader extends StatelessWidget {
  const FixxSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Semantics(
            header: true,
            child: Text(title, style: AppTypography.headingSection()),
          ),
        ),
        if (actionLabel != null && onAction != null)
          InkWell(
            onTap: onAction,
            borderRadius: BorderRadius.circular(AppRadius.mini),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppSpacing.minTouchTarget,
                minWidth: AppSpacing.minTouchTarget,
              ),
              child: Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    actionLabel!,
                    style: AppTypography.bodySmall(
                      color: AppColors.emerald,
                      weight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
