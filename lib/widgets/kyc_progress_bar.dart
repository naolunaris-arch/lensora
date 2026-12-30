import 'package:flutter/material.dart';
import 'package:lensora/theme/app_colors.dart';

/// Indikator progres edge-to-edge 2px gaya `minimalism.figcraft` untuk `M02A`–`M02D`.
class KycProgressBar extends StatelessWidget {
  const KycProgressBar({super.key, required this.currentStep});

  final int currentStep;

  @override
  Widget build(BuildContext context) {
    final progress = (currentStep.clamp(1, 4)) / 4.0;
    return Semantics(
      label: 'Progres verifikasi langkah $currentStep dari 4',
      child: SizedBox(
        height: 2,
        width: double.infinity,
        child: Stack(
          children: <Widget>[
            const Positioned.fill(
              child: ColoredBox(color: AppColors.hairline),
            ),
            FractionallySizedBox(
              widthFactor: progress,
              child: const SizedBox.expand(
                child: ColoredBox(color: AppColors.emerald),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
