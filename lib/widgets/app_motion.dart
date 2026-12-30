import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lensora/theme/app_colors.dart';
import 'package:lensora/theme/app_spacing.dart';

/// 6 Jenis Transisi Halaman resmi Lensora FIXX (tanpa Flip & Circle Reveal):
/// 1. [slide]         — Geser horizontal linear (Login, Register, KYC 1–4, Daftar Chat)
/// 2. [fade]          — Cross-fade hening (Splash, Welcome, Status Verifikasi, 4 Tab Utama)
/// 3. [zoom]          — Skala ekspansif halus (Notifikasi, Ulasan & Keluhan)
/// 4. [sharedElement] — Fade-through halus pendamping `Hero` (Dompet, Ruang Chat)
/// 5. [modalSheet]    — Slide vertikal dari bawah + scrim backdrop (Lapor Darurat, Unggah Hasil, Payout)
/// 6. [cardStack]     — Tumpukan kartu dengan depth scale halaman belakang (Detail Pesanan, Peralatan, Ketentuan)
enum FixxPageTransitionType {
  slide,
  fade,
  zoom,
  sharedElement,
  modalSheet,
  cardStack,
}

/// Primitif animasi masuk halus (`fade + slide`) untuk blok konten & kartu.
class FixxFadeSlideIn extends StatefulWidget {
  const FixxFadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 240),
    this.offsetY = 12,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final double offsetY;

  @override
  State<FixxFadeSlideIn> createState() => _FixxFadeSlideInState();
}

class _FixxFadeSlideInState extends State<FixxFadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _opacity = curved;
    _slide = Tween<Offset>(
      begin: Offset(0, widget.offsetY),
      end: Offset.zero,
    ).animate(curved);

    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      Future<void>.delayed(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) {
      return widget.child;
    }
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _opacity.value,
          child: Transform.translate(
            offset: _slide.value,
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// Indikator loading geometris Lensora (3 bar horison berdenyut bergantian).
/// Patuh palet Emerald/Ink/White, 0% biru, menghormati `disableAnimations`.
class FixxHorizonLoader extends StatefulWidget {
  const FixxHorizonLoader({
    super.key,
    this.color = AppColors.emerald,
    this.size = 24,
    this.semanticLabel = 'Memuat data',
  });

  final Color color;
  final double size;
  final String semanticLabel;

  @override
  State<FixxHorizonLoader> createState() => _FixxHorizonLoaderState();
}

class _FixxHorizonLoaderState extends State<FixxHorizonLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 960),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final barHeight = widget.size * 0.14;
    final gap = widget.size * 0.12;
    const widths = <double>[1.0, 0.72, 0.44];

    return Semantics(
      label: widget.semanticLabel,
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List<Widget>.generate(3, (i) {
                final phase = (_controller.value - i * 0.18) % 1.0;
                final wave = reduceMotion
                    ? 1.0
                    : 0.35 + 0.65 * (0.5 + 0.5 * math.sin(phase * 2 * math.pi));
                return Padding(
                  padding: EdgeInsets.only(bottom: i < 2 ? gap : 0),
                  child: Opacity(
                    opacity: wave.clamp(0.3, 1.0),
                    child: Container(
                      width: widget.size * widths[i],
                      height: barHeight,
                      decoration: BoxDecoration(
                        color: widget.color,
                        borderRadius: BorderRadius.circular(barHeight / 2),
                      ),
                    ),
                  ),
                );
              }),
            );
          },
        ),
      ),
    );
  }
}

/// Builder `CustomTransitionPage` untuk 6 transisi bersih Lensora FIXX.
CustomTransitionPage<void> buildFixxTransitionPage({
  required LocalKey key,
  required Widget child,
  FixxPageTransitionType type = FixxPageTransitionType.slide,
}) {
  final (Duration forward, Duration reverse) = switch (type) {
    FixxPageTransitionType.fade => (
        const Duration(milliseconds: 220),
        const Duration(milliseconds: 180),
      ),
    FixxPageTransitionType.slide => (
        const Duration(milliseconds: 250),
        const Duration(milliseconds: 200),
      ),
    FixxPageTransitionType.zoom => (
        const Duration(milliseconds: 250),
        const Duration(milliseconds: 200),
      ),
    FixxPageTransitionType.sharedElement => (
        const Duration(milliseconds: 280),
        const Duration(milliseconds: 220),
      ),
    FixxPageTransitionType.modalSheet => (
        const Duration(milliseconds: 280),
        const Duration(milliseconds: 220),
      ),
    FixxPageTransitionType.cardStack => (
        const Duration(milliseconds: 280),
        const Duration(milliseconds: 220),
      ),
  };

  return CustomTransitionPage<void>(
    key: key,
    child: child,
    opaque: type != FixxPageTransitionType.modalSheet,
    barrierColor: type == FixxPageTransitionType.modalSheet
        ? AppColors.ink.withValues(alpha: 0.36)
        : null,
    transitionDuration: forward,
    reverseTransitionDuration: reverse,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (MediaQuery.of(context).disableAnimations) {
        return child;
      }

      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      final secondaryCurved = CurvedAnimation(
        parent: secondaryAnimation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );

      switch (type) {
        case FixxPageTransitionType.fade:
          return FadeTransition(opacity: curved, child: child);

        case FixxPageTransitionType.slide:
          final incoming = SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.18, 0),
              end: Offset.zero,
            ).animate(curved),
            child: FadeTransition(opacity: curved, child: child),
          );
          return SlideTransition(
            position: Tween<Offset>(
              begin: Offset.zero,
              end: const Offset(-0.06, 0),
            ).animate(secondaryCurved),
            child: incoming,
          );

        case FixxPageTransitionType.zoom:
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.92, end: 1.0).animate(curved),
              child: child,
            ),
          );

        case FixxPageTransitionType.sharedElement:
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: const Interval(0.12, 1.0, curve: Curves.easeOutCubic),
            ),
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.98, end: 1.0).animate(curved),
              child: child,
            ),
          );

        case FixxPageTransitionType.modalSheet:
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1.0),
              end: Offset.zero,
            ).animate(curved),
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppRadius.card),
              ),
              child: child,
            ),
          );

        case FixxPageTransitionType.cardStack:
          // Horizontal parallax card deck — tegas berbeda dari Modal Sheet vertikal.
          final pushedIn = SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1.0, 0),
              end: Offset.zero,
            ).animate(curved),
            child: DecoratedBox(
              decoration: const BoxDecoration(
                border: Border(left: BorderSide(color: AppColors.hairline)),
              ),
              child: child,
            ),
          );
          return SlideTransition(
            position: Tween<Offset>(
              begin: Offset.zero,
              end: const Offset(-0.18, 0),
            ).animate(secondaryCurved),
            child: ScaleTransition(
              scale:
                  Tween<double>(begin: 1.0, end: 0.94).animate(secondaryCurved),
              child: pushedIn,
            ),
          );
      }
    },
  );
}
