import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:lensora/theme/app_colors.dart';
import 'package:lensora/theme/app_spacing.dart';
import 'package:lensora/theme/app_typography.dart';

/// Foto/video portofolio & pratinjau dengan *auto-watermark* non-destruktif (`LENSORA` / `WM`).
///
/// Mendukung gambar dari aset lokal (`assets/...`), byte file pilihan perangkat (`imageBytes`),
/// maupun tampilan video (`isVideo`).
class WatermarkPhoto extends StatelessWidget {
  const WatermarkPhoto({
    super.key,
    required this.assetPath,
    required this.semanticLabel,
    this.imageBytes,
    this.isVideo = false,
    this.watermarkText = 'LENSORA',
    this.categoryBadge,
    this.radius = AppRadius.card,
    this.height = 132,
  });

  final String assetPath;
  final String semanticLabel;
  final Uint8List? imageBytes;
  final bool isVideo;
  final String? watermarkText;
  final String? categoryBadge;
  final double radius;
  final double height;

  Widget _buildMedia() {
    if (isVideo) {
      return Container(
        color: AppColors.ink,
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Icon(
              Icons.play_circle_outline_rounded,
              size: 32,
              color: AppColors.white,
            ),
            const SizedBox(height: 4),
            Text(
              'VIDEO MP4',
              style: AppTypography.micro(
                color: AppColors.white,
                weight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    if (imageBytes != null && imageBytes!.isNotEmpty) {
      return Image.memory(
        imageBytes!,
        fit: BoxFit.cover,
        semanticLabel: semanticLabel,
        errorBuilder: (context, error, stackTrace) => _fallbackIcon(),
      );
    }

    if (assetPath.startsWith('assets/')) {
      return Image.asset(
        assetPath,
        fit: BoxFit.cover,
        semanticLabel: semanticLabel,
        errorBuilder: (context, error, stackTrace) => _fallbackIcon(),
      );
    }

    return _fallbackIcon();
  }

  Widget _fallbackIcon() {
    return const Center(
      child: Icon(
        Icons.photo_camera_outlined,
        size: 28,
        color: AppColors.textMuted,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        height: height,
        width: double.infinity,
        color: AppColors.bgSurfaceSoft,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            _buildMedia(),
            if (categoryBadge != null)
              Positioned(
                top: 8,
                left: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.watermarkOverlayBg,
                    borderRadius: BorderRadius.circular(AppRadius.skeleton),
                  ),
                  child: Text(
                    categoryBadge!,
                    style: AppTypography.micro(
                      color: AppColors.white,
                      weight: FontWeight.w600,
                      tabular: false,
                    ),
                  ),
                ),
              ),
            if (watermarkText != null)
              Positioned(
                right: 8,
                bottom: 8,
                child: ExcludeSemantics(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.watermarkOverlayBg,
                      borderRadius: BorderRadius.circular(AppRadius.skeleton),
                    ),
                    child: Text(
                      watermarkText!,
                      style: AppTypography.micro(
                        color: AppColors.white,
                        weight: FontWeight.w700,
                        tabular: false,
                      ).copyWith(letterSpacing: 0.8),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
