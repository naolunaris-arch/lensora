import 'package:flutter/material.dart';
import 'package:lensora/theme/app_colors.dart';
import 'package:lensora/theme/app_spacing.dart';
import 'package:lensora/theme/app_typography.dart';

/// Stepper 5 Tahap resmi Lensora (`Terjadwal → Liputan → Editing → Pratinjau → Selesai`).
///
/// - `activeStep` berbasis 1..5 (`1` = Terjadwal, `2` = Liputan, `3` = Editing,
///   `4` = Pratinjau, `5` = Selesai).
/// - `isWarningActive` menandai tahap aktif dengan warna peringatan `#92400E`
///   (digunakan untuk Editing / Pengalihan Mitra / Keluhan).
class FixxOrderStepper extends StatelessWidget {
  const FixxOrderStepper({
    super.key,
    required this.activeStep,
    this.isWarningActive = false,
  });

  final int activeStep;
  final bool isWarningActive;

  static const List<String> _labels = <String>[
    'Terjadwal',
    'Liputan',
    'Editing',
    'Pratinjau',
    'Selesai',
  ];

  @override
  Widget build(BuildContext context) {
    final clamped = activeStep.clamp(1, 5);
    return Semantics(
      label: 'Tahap pesanan $clamped dari 5: ${_labels[clamped - 1]}',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List<Widget>.generate(_labels.length * 2 - 1, (index) {
          if (index.isOdd) {
            final leftStep = (index ~/ 2) + 1;
            final completed = leftStep < clamped;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 13),
                child: Container(
                  height: 2,
                  color: completed ? AppColors.emerald : AppColors.hairline,
                ),
              ),
            );
          }

          final stepNumber = (index ~/ 2) + 1;
          final isDone = stepNumber < clamped;
          final isCurrent = stepNumber == clamped;

          final Color circleBg;
          final Color circleFg;
          final Color labelColor;
          Color? circleBorder;

          if (isDone) {
            circleBg = AppColors.emerald;
            circleFg = AppColors.white;
            labelColor = AppColors.emeraldDeep;
          } else if (isCurrent) {
            circleBg = isWarningActive ? AppColors.ink : AppColors.emerald;
            circleFg = AppColors.white;
            labelColor = isWarningActive ? AppColors.ink : AppColors.emeraldDeep;
          } else {
            circleBg = AppColors.bgSurfaceSoft;
            circleFg = AppColors.textMuted;
            labelColor = AppColors.textMuted;
            circleBorder = AppColors.borderControl;
          }

          return SizedBox(
            width: 56,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: circleBg,
                    shape: BoxShape.circle,
                    border: circleBorder == null
                        ? null
                        : Border.all(color: circleBorder),
                  ),
                  alignment: Alignment.center,
                  child: isDone
                      ? Icon(Icons.check_rounded, size: 15, color: circleFg)
                      : Text(
                          '$stepNumber',
                          style: AppTypography.captionMicro(
                            color: circleFg,
                            weight: FontWeight.w700,
                          ),
                        ),
                ),
                const SizedBox(height: AppSpacing.xxs + 2),
                Text(
                  _labels[stepNumber - 1],
                  style: AppTypography.micro(
                    color: labelColor,
                    weight: isCurrent || isDone
                        ? FontWeight.w600
                        : FontWeight.w500,
                    tabular: false,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
