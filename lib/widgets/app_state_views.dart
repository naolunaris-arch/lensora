import 'package:flutter/material.dart';
import 'package:lensora/theme/app_colors.dart';
import 'package:lensora/theme/app_spacing.dart';
import 'package:lensora/theme/app_typography.dart';
import 'package:lensora/widgets/app_buttons.dart';
import 'package:lensora/widgets/app_components.dart';
import 'package:lensora/widgets/app_motion.dart';

/// 3 State UI Wajib Lensora FIXX (`DESIGN.md` §5.4 & Layar `M13`):
/// 1. [FixxEmptyState] — Kosong
/// 2. [FixxLoadingSkeleton] — Memuat (dengan shimmer sweep halus & Horizon loader)
/// 3. [FixxErrorState] — Galat
class FixxEmptyState extends StatelessWidget {
  const FixxEmptyState({
    super.key,
    required this.title,
    required this.description,
    this.icon = Icons.calendar_today_outlined,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String description;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return FixxCard(
      style: FixxCardStyle.outlined,
      radius: 18,
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(
            width: 72,
            height: 46,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                Positioned(
                  left: 4,
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.ink, width: 1.25),
                    ),
                  ),
                ),
                Positioned(
                  right: 4,
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.ink, width: 1.25),
                    ),
                  ),
                ),
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.emerald,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            title,
            style: AppTypography.headingSection(),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            description,
            style: AppTypography.bodyMedium(),
            textAlign: TextAlign.center,
          ),
          if (actionLabel != null && onAction != null) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            FixxButton(
              label: actionLabel!,
              onPressed: onAction,
              compact: true,
              pill: true,
              fullWidth: false,
            ),
          ],
        ],
      ),
    );
  }
}

class FixxLoadingSkeleton extends StatefulWidget {
  const FixxLoadingSkeleton({
    super.key,
    this.caption = 'Memuat jadwal ketersediaan...',
  });

  final String caption;

  @override
  State<FixxLoadingSkeleton> createState() => _FixxLoadingSkeletonState();
}

class _FixxLoadingSkeletonState extends State<FixxLoadingSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1350),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _shimmerBox({
    required double height,
    double? width,
    double radius = AppRadius.skeleton,
    bool isCircle = false,
    required double slideValue,
    required bool reduceMotion,
  }) {
    final gradient = reduceMotion
        ? null
        : LinearGradient(
            begin: Alignment(-1.4 + slideValue * 2.8, 0),
            end: Alignment(-0.2 + slideValue * 2.8, 0),
            colors: const <Color>[
              AppColors.bgSurfaceSoft,
              AppColors.hairline,
              AppColors.bgSurfaceSoft,
            ],
          );

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.bgSurfaceSoft,
        gradient: gradient,
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircle ? null : BorderRadius.circular(radius),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return Semantics(
      container: true,
      liveRegion: true,
      label: widget.caption,
      child: FixxCard(
        style: FixxCardStyle.outlined,
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final v = _controller.value;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _shimmerBox(
                  height: 108,
                  width: double.infinity,
                  radius: AppRadius.control,
                  slideValue: v,
                  reduceMotion: reduceMotion,
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: <Widget>[
                    _shimmerBox(
                      height: 36,
                      width: 36,
                      isCircle: true,
                      slideValue: v,
                      reduceMotion: reduceMotion,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          _shimmerBox(
                            height: 12,
                            width: 160,
                            slideValue: v,
                            reduceMotion: reduceMotion,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          _shimmerBox(
                            height: 10,
                            width: 110,
                            radius: 5,
                            slideValue: v,
                            reduceMotion: reduceMotion,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    const FixxHorizonLoader(size: 16),
                    const SizedBox(width: AppSpacing.xs),
                    Flexible(
                      child: Text(
                        widget.caption,
                        style: AppTypography.bodyMedium(
                          weight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class FixxErrorState extends StatelessWidget {
  const FixxErrorState({
    super.key,
    this.title = 'Gagal memuat jadwal',
    this.description =
        'Koneksi terputus saat mengambil data. Coba lagi.',
    this.retryLabel = 'Coba Lagi',
    required this.onRetry,
  });

  final String title;
  final String description;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return FixxCard(
      style: FixxCardStyle.outlined,
      radius: 18,
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.dangerFg, width: 1.5),
            ),
            alignment: Alignment.center,
            child: Text(
              '!',
              style: AppTypography.headingSection(color: AppColors.dangerFg),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            title,
            style: AppTypography.headingSection(),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            description,
            style: AppTypography.bodyMedium(),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.lg),
          FixxButton(
            label: retryLabel,
            onPressed: onRetry,
            variant: FixxButtonVariant.outline,
            compact: true,
            pill: true,
            fullWidth: false,
          ),
        ],
      ),
    );
  }
}
