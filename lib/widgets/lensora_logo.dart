import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lensora/theme/app_colors.dart';

/// Logo Viewfinder resmi Lensora Minimalism (`minimalism.figcraft` & `lensora_splash_animation.html`).
///
/// Konstruksi geometris: 4 sudut viewfinder melengkung `#111315`, cincin fokus `#DCE1E6`,
/// siluet subjek utama solid `#111315` + siluet subjek sekunder `#F6F7F7` bergaris `#111315`,
/// serta titik kunci fokus Emerald `#047857`.
class LensoraViewfinderLogo extends StatelessWidget {
  const LensoraViewfinderLogo({
    super.key,
    this.size = 160,
    this.bracketProgress = 1.0,
    this.ringProgress = 1.0,
    this.primarySubjectProgress = 1.0,
    this.secondarySubjectProgress = 1.0,
    this.focusDotOpacity = 1.0,
    this.focusDotScale = 1.0,
    this.semanticLabel = 'Logo Lensora',
  });

  final double size;
  final double bracketProgress;
  final double ringProgress;
  final double primarySubjectProgress;
  final double secondarySubjectProgress;
  final double focusDotOpacity;
  final double focusDotScale;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      image: true,
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _ViewfinderLogoPainter(
            bracketProgress: bracketProgress.clamp(0.0, 1.0),
            ringProgress: ringProgress.clamp(0.0, 1.0),
            primarySubjectProgress: primarySubjectProgress.clamp(0.0, 1.0),
            secondarySubjectProgress: secondarySubjectProgress.clamp(0.0, 1.0),
            focusDotOpacity: focusDotOpacity.clamp(0.0, 1.0),
            focusDotScale: focusDotScale.clamp(0.0, 2.0),
          ),
        ),
      ),
    );
  }
}

class _ViewfinderLogoPainter extends CustomPainter {
  const _ViewfinderLogoPainter({
    required this.bracketProgress,
    required this.ringProgress,
    required this.primarySubjectProgress,
    required this.secondarySubjectProgress,
    required this.focusDotOpacity,
    required this.focusDotScale,
  });

  final double bracketProgress;
  final double ringProgress;
  final double primarySubjectProgress;
  final double secondarySubjectProgress;
  final double focusDotOpacity;
  final double focusDotScale;

  @override
  void paint(Canvas canvas, Size size) {
    // Basis koordinat 160x160 dari SVG resmi (x: 115..275, y: 252..412)
    final s = size.shortestSide / 160.0;
    canvas.save();
    canvas.scale(s, s);

    // 1. 4 Rounded Viewfinder Corner Brackets (dengan animasi snap ke dalam)
    if (bracketProgress > 0.001) {
      final bAlpha = bracketProgress < 0.7
          ? (bracketProgress / 0.7).clamp(0.0, 1.0)
          : 1.0;
      double offsetMag;
      double bScale;
      if (bracketProgress < 0.7) {
        final t = Curves.easeOutCubic.transform(bracketProgress / 0.7);
        offsetMag = 20.0 * (1.0 - t) - 1.5 * t;
        bScale = 1.06 + (0.99 - 1.06) * t;
      } else {
        final t = (bracketProgress - 0.7) / 0.3;
        offsetMag = -1.5 * (1.0 - t);
        bScale = 0.99 + 0.01 * t;
      }

      final bracketPaint = Paint()
        ..color = AppColors.ink.withValues(alpha: bAlpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      void drawBracket(Path path, Offset dir, Offset pivot) {
        canvas.save();
        canvas.translate(dir.dx * offsetMag, dir.dy * offsetMag);
        canvas.translate(pivot.dx, pivot.dy);
        canvas.scale(bScale, bScale);
        canvas.translate(-pivot.dx, -pivot.dy);
        canvas.drawPath(path, bracketPaint);
        canvas.restore();
      }

      // TL: M 0 28 L 0 10 C 0 4, 4 0, 10 0 L 28 0
      final tl = Path()
        ..moveTo(0, 28)
        ..lineTo(0, 10)
        ..cubicTo(0, 4, 4, 0, 10, 0)
        ..lineTo(28, 0);
      drawBracket(tl, const Offset(-1, -1), const Offset(14, 14));

      // TR: M 132 0 L 150 0 C 156 0, 160 4, 160 10 L 160 28
      final tr = Path()
        ..moveTo(132, 0)
        ..lineTo(150, 0)
        ..cubicTo(156, 0, 160, 4, 160, 10)
        ..lineTo(160, 28);
      drawBracket(tr, const Offset(1, -1), const Offset(146, 14));

      // BL: M 0 132 L 0 150 C 0 156, 4 160, 10 160 L 28 160
      final bl = Path()
        ..moveTo(0, 132)
        ..lineTo(0, 150)
        ..cubicTo(0, 156, 4, 160, 10, 160)
        ..lineTo(28, 160);
      drawBracket(bl, const Offset(-1, 1), const Offset(14, 146));

      // BR: M 160 132 L 160 150 C 160 156, 156 160, 150 160 L 132 160
      final br = Path()
        ..moveTo(160, 132)
        ..lineTo(160, 150)
        ..cubicTo(160, 156, 156, 160, 150, 160)
        ..lineTo(132, 160);
      drawBracket(br, const Offset(1, 1), const Offset(146, 146));
    }

    // 2. Optical Focus Ring (cx=80, cy=80, r=51)
    if (ringProgress > 0.001) {
      final rScale = 0.92 + 0.08 * ringProgress;
      final ringPaint = Paint()
        ..color = AppColors.borderControl.withValues(alpha: ringProgress)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round;

      canvas.save();
      canvas.translate(80, 80);
      canvas.scale(rScale, rScale);
      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: 51),
        -math.pi / 2,
        math.pi * 2 * ringProgress,
        false,
        ringPaint,
      );
      canvas.restore();
    }

    // 3. Primary Subject Silhouette (solid Ink #111315)
    if (primarySubjectProgress > 0.001) {
      final dy = 16.0 * (1.0 - primarySubjectProgress);
      final sc = 0.95 + 0.05 * primarySubjectProgress;
      final pFill = Paint()
        ..color = AppColors.ink.withValues(alpha: primarySubjectProgress)
        ..style = PaintingStyle.fill;

      canvas.save();
      canvas.translate(68, 114 + dy);
      canvas.scale(sc, sc);
      canvas.translate(-68, -114);
      // Head: cx=183-115=68, cy=312-252=60, r=13
      canvas.drawCircle(const Offset(68, 60), 13, pFill);
      // Body: M 41 114 C 41 91, 52 77, 68 77 C 84 77, 95 91, 95 114 Z
      final body1 = Path()
        ..moveTo(41, 114)
        ..cubicTo(41, 91, 52, 77, 68, 77)
        ..cubicTo(84, 77, 95, 91, 95, 114)
        ..close();
      canvas.drawPath(body1, pFill);
      canvas.restore();
    }

    // 4. Secondary Subject Silhouette (Alabaster fill + Ink stroke)
    if (secondarySubjectProgress > 0.001) {
      final dy = 16.0 * (1.0 - secondarySubjectProgress);
      final sc = 0.95 + 0.05 * secondarySubjectProgress;
      final sFill = Paint()
        ..color =
            AppColors.alabaster.withValues(alpha: secondarySubjectProgress)
        ..style = PaintingStyle.fill;
      final sStroke = Paint()
        ..color = AppColors.ink.withValues(alpha: secondarySubjectProgress)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeJoin = StrokeJoin.round;

      canvas.save();
      canvas.translate(101, 114 + dy);
      canvas.scale(sc, sc);
      canvas.translate(-101, -114);
      // Head: cx=216-115=101, cy=320-252=68, r=11
      canvas.drawCircle(const Offset(101, 68), 11, sFill);
      canvas.drawCircle(const Offset(101, 68), 11, sStroke);
      // Body: M 79 114 C 79 95, 88 83, 101 83 C 114 83, 123 95, 123 114 Z
      final body2 = Path()
        ..moveTo(79, 114)
        ..cubicTo(79, 95, 88, 83, 101, 83)
        ..cubicTo(114, 83, 123, 95, 123, 114)
        ..close();
      canvas.drawPath(body2, sFill);
      canvas.drawPath(body2, sStroke);
      canvas.restore();
    }

    // 5. Emerald Focus-Lock Dot (cx=254.5-115=139.5, cy=272.5-252=20.5, r=4.5)
    if (focusDotOpacity > 0.001 && focusDotScale > 0.001) {
      final dotPaint = Paint()
        ..color = AppColors.emerald.withValues(alpha: focusDotOpacity)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
        const Offset(139.5, 20.5),
        4.5 * focusDotScale,
        dotPaint,
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ViewfinderLogoPainter oldDelegate) =>
      oldDelegate.bracketProgress != bracketProgress ||
      oldDelegate.ringProgress != ringProgress ||
      oldDelegate.primarySubjectProgress != primarySubjectProgress ||
      oldDelegate.secondarySubjectProgress != secondarySubjectProgress ||
      oldDelegate.focusDotOpacity != focusDotOpacity ||
      oldDelegate.focusDotScale != focusDotScale;
}

/// Logo Mark `Horizon` — Konstruksi geometris resmi Lensora (`DESIGN.md` §1).
///
/// Lingkaran solid `#111315` berisi matahari putih (33% diameter) dan
/// 3 garis horison menyusut ke bawah (76%, 54%, 32% lebar, tinggi bar 7.2%).
/// Parameter opsional [progress] (`0.0..1.0`) menggerakkan animasi terbit
/// matahari & 3 garis horison saat Splash Screen (`M00A`).
class HorizonLogo extends StatelessWidget {
  const HorizonLogo({
    super.key,
    this.size = 64,
    this.inverted = false,
    this.progress = 1.0,
    this.semanticLabel = 'Logo Lensora',
  });

  final double size;
  final bool inverted;
  final double progress;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      image: true,
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _HorizonLogoPainter(
            inverted: inverted,
            progress: progress.clamp(0.0, 1.0),
          ),
        ),
      ),
    );
  }
}

class _HorizonLogoPainter extends CustomPainter {
  const _HorizonLogoPainter({
    this.inverted = false,
    this.progress = 1.0,
  });

  final bool inverted;
  final double progress;

  static double _segment(double t, double begin, double end, Curve curve) {
    if (t <= begin) return 0.0;
    if (t >= end) return 1.0;
    return curve.transform((t - begin) / (end - begin));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final d = size.shortestSide;
    final center = Offset(size.width / 2, size.height / 2);

    // 1. Lingkaran dasar Ink `#111315` muncul ekspansif
    final discT = progress >= 1.0
        ? 1.0
        : _segment(progress, 0.0, 0.36, Curves.easeOutBack);
    final discRadius = (d / 2) * discT.clamp(0.0, 1.06);
    if (discRadius <= 0) return;

    final bgPaint = Paint()
      ..color = inverted ? AppColors.white : AppColors.ink
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, discRadius, bgPaint);

    // Clip konten internal agar matahari terbit rapi di dalam cakram & di atas garis horison
    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: center, radius: discRadius)),
    );

    final fgPaint = Paint()
      ..color = inverted ? AppColors.ink : AppColors.white
      ..style = PaintingStyle.fill;

    // 2. Matahari putih (33% diameter) terbit dari balik garis horison pertama
    final firstBarTop = d * 0.565;
    final sunT = progress >= 1.0
        ? 1.0
        : _segment(progress, 0.32, 0.82, Curves.easeOutCubic);
    if (sunT > 0) {
      final sunRadius = (d * 0.33) / 2;
      final startY = firstBarTop + sunRadius * 0.95;
      final endY = d * 0.35;
      final sunY = startY + (endY - startY) * sunT;

      canvas.save();
      canvas.clipRect(Rect.fromLTWH(0, 0, size.width, firstBarTop - d * 0.015));
      canvas.drawCircle(
        Offset(center.dx, sunY),
        sunRadius * (0.85 + 0.15 * sunT),
        fgPaint,
      );
      canvas.restore();
    }

    // 3. 3 garis horison melebar simetris beruntun dari tengah
    final barHeight = d * 0.072;
    final barRadius = Radius.circular(d * (2.3 / 64));
    final barGap = d * 0.055;
    const widthFactors = <double>[0.76, 0.54, 0.32];

    for (var i = 0; i < widthFactors.length; i++) {
      final start = 0.24 + i * 0.12;
      final end = start + 0.36;
      final barT = progress >= 1.0
          ? 1.0
          : _segment(progress, start, end, Curves.easeOutCubic);
      if (barT <= 0) continue;

      final w = d * widthFactors[i] * barT;
      final top = firstBarTop + i * (barHeight + barGap);
      final rect = Rect.fromLTWH(center.dx - w / 2, top, w, barHeight);
      canvas.drawRRect(RRect.fromRectAndRadius(rect, barRadius), fgPaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _HorizonLogoPainter oldDelegate) =>
      oldDelegate.inverted != inverted || oldDelegate.progress != progress;
}

/// Ikon resmi multi-warna Google OAuth khusus tombol `Lanjutkan dengan Google` di `M01`.
class GoogleOAuthMark extends StatelessWidget {
  const GoogleOAuthMark({super.key, this.size = 18});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _GoogleMarkPainter()),
      ),
    );
  }
}

class _GoogleMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.20;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );

    final pRed = Paint()
      ..color = AppColors.googleMarkG4
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;
    final pYellow = Paint()
      ..color = AppColors.googleMarkG3
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;
    final pGreen = Paint()
      ..color = AppColors.googleMarkG2
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;
    final pBlue = Paint()
      ..color = AppColors.googleMarkG1
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    const pi = 3.1415926535;
    canvas.drawArc(rect, -pi * 0.78, pi * 0.56, false, pRed);
    canvas.drawArc(rect, pi * 0.78, pi * 0.44, false, pYellow);
    canvas.drawArc(rect, pi * 0.18, pi * 0.60, false, pGreen);
    canvas.drawArc(rect, -pi * 0.12, pi * 0.34, false, pBlue);

    final barPaint = Paint()
      ..color = AppColors.googleMarkG1
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTWH(
        size.width * 0.50,
        size.height * 0.41,
        size.width * 0.46,
        stroke * 0.92,
      ),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
