import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lensora/theme/app_colors.dart';
import 'package:lensora/theme/app_spacing.dart';
import 'package:lensora/theme/app_typography.dart';
import 'package:lensora/widgets/app_buttons.dart';
import 'package:lensora/widgets/lensora_logo.dart';
import 'package:lensora/widgets/preauth_chrome.dart';

class _WelcomeSlideSpec {
  const _WelcomeSlideSpec({
    required this.kicker,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
  });

  final String kicker;
  final String title;
  final String subtitle;
  final String ctaLabel;
}

/// M00B1, M00B2, M00B3 — 3 Layar Welcome Onboarding (`minimalism.figcraft`).
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const List<_WelcomeSlideSpec> _slides = <_WelcomeSlideSpec>[
    _WelcomeSlideSpec(
      kicker: '01 / LIPUTAN',
      title: 'Abadikan Setiap Momen\nTanpa Ribet',
      subtitle:
          'Dari akad hingga resepsi, jadwal dan detail liputan tersusun rapi sejak awal.',
      ctaLabel: 'Lanjut',
    ),
    _WelcomeSlideSpec(
      kicker: '02 / JADWAL & KATALOG',
      title: 'Fokus Berkarya,\nUrusan Jadwal Kami Bantu',
      subtitle:
          'Atur paket, portofolio, dan waktu luangmu langsung dari satu aplikasi.',
      ctaLabel: 'Lanjut',
    ),
    _WelcomeSlideSpec(
      kicker: '03 / JANGKAUAN',
      title: 'Jangkau Klien\ndi Mana Saja',
      subtitle:
          'Temukan klien di berbagai kota dan terima pesanan sesuai lokasi liputanmu.',
      ctaLabel: 'Daftar Jadi Mitra',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _handlePrimaryCta() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
      return;
    }
    context.push('/register');
  }

  @override
  Widget build(BuildContext context) {
    final slide = _slides[_currentPage];
    final isLast = _currentPage == _slides.length - 1;

    return Scaffold(
      backgroundColor: AppColors.bgSurfaceSoft,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          // Ambient radial auras per slide (`minimalism.figcraft`)
          if (_currentPage == 0)
            const Positioned(
              right: -65,
              top: -65,
              child: MinimalismAmbientAura(
                diameter: 280,
                color: AppColors.warnBg,
              ),
            )
          else if (_currentPage == 1) ...<Widget>[
            const Positioned(
              left: -75,
              top: 210,
              child: MinimalismAmbientAura(
                diameter: 280,
                color: AppColors.emeraldSoft,
                peakOpacity: 0.92,
              ),
            ),
            const Positioned(
              right: -40,
              bottom: 65,
              child: MinimalismAmbientAura(
                diameter: 220,
                color: AppColors.warnBg,
              ),
            ),
          ] else
            const Positioned(
              left: 60,
              top: 140,
              child: MinimalismAmbientAura(
                diameter: 270,
                color: AppColors.warnBg,
              ),
            ),

          SafeArea(
            child: Column(
              children: <Widget>[
                // Top Brand + Lewati / Masuk
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 10, 20, 4),
                  child: Row(
                    children: <Widget>[
                      const LensoraViewfinderLogo(
                        size: 26,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'LENSORA',
                        style: AppTypography.labelButton().copyWith(
                          fontSize: 11,
                          letterSpacing: 2.0,
                        ),
                      ),
                      const Spacer(),
                      InkWell(
                        onTap: () => context.push('/login'),
                        borderRadius: BorderRadius.circular(AppRadius.mini),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minHeight: AppSpacing.minTouchTarget,
                            minWidth: AppSpacing.minTouchTarget,
                          ),
                          child: Align(
                            alignment: Alignment.centerRight,
                            widthFactor: 1.0,
                            heightFactor: 1.0,
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              child: Text(
                                isLast ? 'Masuk' : 'Lewati',
                                style: AppTypography.bodySmall(
                                  color: isLast
                                      ? AppColors.emeraldDeep
                                      : AppColors.textSecondary,
                                  weight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Upper Minimalist Vector Hero Canvas (swipeable)
                Expanded(
                  flex: 52,
                  child: PageView(
                    controller: _pageController,
                    onPageChanged: (index) =>
                        setState(() => _currentPage = index),
                    children: const <Widget>[
                      _WelcomeHeroViewfinder(),
                      _WelcomeHeroCalendar(),
                      _WelcomeHeroRadarMap(),
                    ],
                  ),
                ),

                // Full-bleed `HeroRule` 1px #DCE1E6
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: AppColors.borderControl,
                ),

                // Lower Editorial Copy + Indicator Dots + Pill CTA
                Expanded(
                  flex: 48,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(28, 28, 28, 24),
                    child: Column(
                      children: <Widget>[
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          child: Column(
                            key: ValueKey<int>(_currentPage),
                            children: <Widget>[
                              Text(
                                slide.kicker,
                                textAlign: TextAlign.center,
                                style: AppTypography.captionMicro(
                                  color: AppColors.emeraldDeep,
                                ).copyWith(fontSize: 10, letterSpacing: 1.5),
                              ),
                              const SizedBox(height: 14),
                              Semantics(
                                header: true,
                                child: Text(
                                  slide.title,
                                  textAlign: TextAlign.center,
                                  style: AppTypography.headingH2().copyWith(
                                    height: 1.32,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 10),
                                child: Text(
                                  slide.subtitle,
                                  textAlign: TextAlign.center,
                                  style: AppTypography.bodyMedium(
                                    
                                  ).copyWith(height: 1.55),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        // Indicator dots (`22x4` active, `8x4` inactive)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List<Widget>.generate(_slides.length, (i) {
                            final active = i == _currentPage;
                            final activeColor = isLast
                                ? AppColors.emerald
                                : AppColors.ink;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOutCubic,
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              width: active ? 22 : 8,
                              height: 4,
                              decoration: BoxDecoration(
                                color: active
                                    ? activeColor
                                    : AppColors.borderControl,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 24),
                        FixxButton(
                          label: slide.ctaLabel,
                          pill: true,
                          variant: isLast
                              ? FixxButtonVariant.primary
                              : FixxButtonVariant.secondaryInk,
                          onPressed: _handlePrimaryCta,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Slide 1 (`M00B1`) — Minimalist Camera Viewfinder (`REC • 4K RAW • 1/250 f/1.8 ISO 200`).
class _WelcomeHeroViewfinder extends StatelessWidget {
  const _WelcomeHeroViewfinder();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Center(
        child: SizedBox(
          width: 270,
          height: 202,
          child: CustomPaint(painter: _WelcomeViewfinderHeroPainter()),
        ),
      ),
    );
  }
}

class _WelcomeViewfinderHeroPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cardRect = Rect.fromLTWH(8, 8, size.width - 16, size.height - 16);
    final cardRRect = RRect.fromRectAndRadius(cardRect, const Radius.circular(16));

    // White viewfinder card + 1px #DCE1E6 border
    canvas.drawRRect(cardRRect, Paint()..color = AppColors.white);
    canvas.drawRRect(
      cardRRect,
      Paint()
        ..color = AppColors.borderControl
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // 4 External Corner Brackets (#111315)
    final bp = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    const arm = 18.0;
    const r = 6.0;
    // TL
    canvas.drawPath(
      Path()
        ..moveTo(0, arm)
        ..lineTo(0, r)
        ..quadraticBezierTo(0, 0, r, 0)
        ..lineTo(arm, 0),
      bp,
    );
    // TR
    canvas.drawPath(
      Path()
        ..moveTo(size.width - arm, 0)
        ..lineTo(size.width - r, 0)
        ..quadraticBezierTo(size.width, 0, size.width, r)
        ..lineTo(size.width, arm),
      bp,
    );
    // BL
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height - arm)
        ..lineTo(0, size.height - r)
        ..quadraticBezierTo(0, size.height, r, size.height)
        ..lineTo(arm, size.height),
      bp,
    );
    // BR
    canvas.drawPath(
      Path()
        ..moveTo(size.width - arm, size.height)
        ..lineTo(size.width - r, size.height)
        ..quadraticBezierTo(
          size.width,
          size.height,
          size.width,
          size.height - r,
        )
        ..lineTo(size.width, size.height - arm),
      bp,
    );

    // REC dot + label + 4K • RAW
    canvas.drawCircle(
      const Offset(29, 30),
      3.5,
      Paint()..color = AppColors.emerald,
    );
    _paintText(
      canvas,
      'REC',
      const Offset(38, 24),
      AppTypography.captionMicro(color: AppColors.emeraldDeep)
          .copyWith(fontSize: 10),
    );
    _paintText(
      canvas,
      '4K • RAW',
      Offset(size.width - 78, 24),
      AppTypography.captionMicro()
          .copyWith(fontSize: 9.5),
    );

    // Couple Silhouettes clipped nicely above exposure text
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(16, 46, size.width - 32, 114));
    // Primary Ink silhouette
    canvas.drawCircle(
      const Offset(106, 76),
      14,
      Paint()..color = AppColors.ink,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(72, 96, 68, 68),
        const Radius.circular(34),
      ),
      Paint()..color = AppColors.ink,
    );
    // Secondary Alabaster + Ink stroke silhouette
    final secFill = Paint()..color = AppColors.alabaster;
    final secStroke = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;
    canvas.drawCircle(const Offset(157, 81), 13, secFill);
    canvas.drawCircle(const Offset(157, 81), 13, secStroke);
    final secBody = RRect.fromRectAndRadius(
      const Rect.fromLTWH(126, 100, 62, 64),
      const Radius.circular(31),
    );
    canvas.drawRRect(secBody, secFill);
    canvas.drawRRect(secBody, secStroke);
    canvas.restore();

    // Emerald Focus Crosshair
    final crossPaint = Paint()
      ..color = AppColors.emerald
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(128, 90), const Offset(142, 90), crossPaint);
    canvas.drawLine(const Offset(135, 83), const Offset(135, 97), crossPaint);

    // Exposure metadata bar
    _paintText(
      canvas,
      '1/250   f/1.8   ISO 200',
      const Offset(0, 170),
      AppTypography.captionMicro()
          .copyWith(fontSize: 9.5),
      maxWidth: size.width,
      align: TextAlign.center,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Slide 2 (`M00B2`) — Minimalist Calendar Sheet (`JADWAL LIPUTAN`) + `PAKET & VIDEO` Card.
class _WelcomeHeroCalendar extends StatelessWidget {
  const _WelcomeHeroCalendar();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Center(
        child: SizedBox(
          width: 248,
          height: 224,
          child: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              // Main Calendar Sheet
              Positioned(
                left: 8,
                top: 14,
                child: Container(
                  width: 192,
                  height: 176,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.ink, width: 1.5),
                  ),
                  child: Column(
                    children: <Widget>[
                      Container(
                        height: 36,
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          color: AppColors.ink,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(16),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'JADWAL LIPUTAN',
                          style: AppTypography.captionMicro(
                            color: AppColors.white,
                          ).copyWith(fontSize: 10, letterSpacing: 1.1),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                          child: GridView.count(
                            crossAxisCount: 4,
                            mainAxisSpacing: 8,
                            crossAxisSpacing: 8,
                            childAspectRatio: 1.25,
                            physics: const NeverScrollableScrollPhysics(),
                            children: <Widget>[
                              _calCell(AppColors.alabaster, AppColors.hairline),
                              _calCell(AppColors.emerald, null),
                              _calCell(AppColors.alabaster, AppColors.hairline),
                              _calCell(AppColors.alabaster, AppColors.hairline),
                              _calCell(AppColors.alabaster, AppColors.hairline),
                              _calCell(AppColors.alabaster, AppColors.hairline),
                              _calCell(AppColors.ink, null),
                              _calCell(AppColors.alabaster, AppColors.hairline),
                              _calCell(AppColors.warnBg, AppColors.warnBorder),
                              _calCell(AppColors.alabaster, AppColors.hairline),
                              _calCell(AppColors.emerald, null),
                              _calCell(AppColors.alabaster, AppColors.hairline),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Two Top Ring Pins
              Positioned(
                left: 50,
                top: 5,
                child: _ringPin(),
              ),
              Positioned(
                left: 150,
                top: 5,
                child: _ringPin(),
              ),
              // Overlapping `PAKET & VIDEO` Card
              Positioned(
                right: 4,
                bottom: 4,
                child: Container(
                  width: 120,
                  height: 96,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.ink, width: 1.5),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Container(
                        width: 38,
                        height: 38,
                        decoration: const BoxDecoration(
                          color: AppColors.ink,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          size: 22,
                          color: AppColors.white,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'PAKET & VIDEO',
                        style: AppTypography.captionMicro(
                          color: AppColors.emeraldDeep,
                        ).copyWith(fontSize: 9.5, letterSpacing: 0.6),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _ringPin() {
    return Container(
      width: 7,
      height: 18,
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(3.5),
        border: Border.all(color: AppColors.alabaster, width: 1.2),
      ),
    );
  }

  Widget _calCell(Color fill, Color? border) {
    return Container(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(6),
        border: border == null ? null : Border.all(color: border),
      ),
    );
  }
}

/// Slide 3 (`M00B3`) — Minimalist Geo Radar (`JAKARTA`, `YOGYAKARTA`, `BALI`, `BANDUNG • 1,2 KM`).
class _WelcomeHeroRadarMap extends StatelessWidget {
  const _WelcomeHeroRadarMap();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Center(
        child: SizedBox(
          width: 334,
          height: 290,
          child: CustomPaint(painter: _WelcomeRadarHeroPainter()),
        ),
      ),
    );
  }
}

class _WelcomeRadarHeroPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    const cy = 136.0;

    // Subtle Geo Lat/Lon Hairlines
    final gridPaint = Paint()
      ..color = AppColors.hairline
      ..strokeWidth = 1.0;
    canvas.drawLine(const Offset(0, cy - 60), Offset(size.width, cy - 60), gridPaint);
    canvas.drawLine(const Offset(0, cy + 66), Offset(size.width, cy + 66), gridPaint);
    canvas.drawLine(Offset(cx - 81, 4), Offset(cx - 81, 272), gridPaint);
    canvas.drawLine(Offset(cx + 81, 4), Offset(cx + 81, 272), gridPaint);

    // Outer & Inner Radar Orbits
    canvas.drawCircle(
      Offset(cx, cy),
      110,
      Paint()
        ..color = AppColors.borderControl
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.drawCircle(
      Offset(cx, cy),
      66,
      Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    // Curved Route Arc connecting cities
    final arcPath = Path()
      ..moveTo(44, cy - 42)
      ..quadraticBezierTo(cx, cy + 20, size.width - 44, cy - 38);
    canvas.drawPath(
      arcPath,
      Paint()
        ..color = AppColors.ink.withValues(alpha: 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // City Nodes (JAKARTA, YOGYAKARTA, BALI)
    canvas.drawCircle(const Offset(44, cy - 42), 3.5, Paint()..color = AppColors.ink);
    _paintText(
      canvas,
      'JAKARTA',
      const Offset(18, cy - 64),
      AppTypography.captionMicro(color: AppColors.textSecondary)
          .copyWith(fontSize: 10),
    );

    canvas.drawCircle(
      Offset(size.width - 44, cy - 38),
      3.5,
      Paint()..color = AppColors.ink,
    );
    _paintText(
      canvas,
      'YOGYAKARTA',
      Offset(size.width - 96, cy - 60),
      AppTypography.captionMicro(color: AppColors.textSecondary)
          .copyWith(fontSize: 10),
    );

    canvas.drawCircle(
      Offset(cx - 81, cy + 66),
      3.5,
      Paint()..color = AppColors.emerald,
    );
    _paintText(
      canvas,
      'BALI',
      Offset(cx - 69, cy + 60),
      AppTypography.captionMicro(color: AppColors.textSecondary)
          .copyWith(fontSize: 10),
    );

    // Center Ink Map Pin + White Inner Ring + Emerald Core Dot
    final pinCenter = Offset(cx, cy - 12);
    final pinPath = Path()
      ..moveTo(pinCenter.dx, pinCenter.dy + 28)
      ..cubicTo(
        pinCenter.dx - 18,
        pinCenter.dy + 10,
        pinCenter.dx - 20,
        pinCenter.dy - 2,
        pinCenter.dx - 20,
        pinCenter.dy - 8,
      )
      ..arcTo(
        Rect.fromCircle(
          center: Offset(pinCenter.dx, pinCenter.dy - 8),
          radius: 20,
        ),
        math.pi,
        math.pi,
        false,
      )
      ..cubicTo(
        pinCenter.dx + 20,
        pinCenter.dy - 2,
        pinCenter.dx + 18,
        pinCenter.dy + 10,
        pinCenter.dx,
        pinCenter.dy + 28,
      )
      ..close();
    canvas.drawPath(pinPath, Paint()..color = AppColors.ink);
    canvas.drawCircle(
      Offset(pinCenter.dx, pinCenter.dy - 8),
      10,
      Paint()..color = AppColors.white,
    );
    canvas.drawCircle(
      Offset(pinCenter.dx, pinCenter.dy - 8),
      4,
      Paint()..color = AppColors.emerald,
    );

    // Center Location Readout
    _paintText(
      canvas,
      'BANDUNG • 1,2 KM',
      const Offset(0, cy + 40),
      AppTypography.labelButton(color: AppColors.ink)
          .copyWith(fontSize: 11, letterSpacing: 0.8),
      maxWidth: size.width,
      align: TextAlign.center,
    );
    _paintText(
      canvas,
      'Siap terima liputan di berbagai kota',
      const Offset(0, 264),
      AppTypography.captionMicro(
        weight: FontWeight.w400,
      ),
      maxWidth: size.width,
      align: TextAlign.center,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

void _paintText(
  Canvas canvas,
  String text,
  Offset offset,
  TextStyle style, {
  double maxWidth = 140,
  TextAlign align = TextAlign.left,
}) {
  final tp = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
    textAlign: align,
  )..layout(minWidth: align == TextAlign.center ? maxWidth : 0, maxWidth: maxWidth);
  tp.paint(canvas, offset);
}
