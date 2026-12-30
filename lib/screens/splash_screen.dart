import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lensora/providers/mitra_providers.dart';
import 'package:lensora/theme/app_colors.dart';
import 'package:lensora/theme/app_spacing.dart';
import 'package:lensora/theme/app_typography.dart';
import 'package:lensora/widgets/lensora_logo.dart';
import 'package:lensora/widgets/preauth_chrome.dart';

/// M00A — Splash Screen Mitra (`minimalism.figcraft` + `lensora_splash_animation.html`).
///
/// Koreografi 1800ms:
/// - `0–900ms`: Ambient Emerald Mist & Warm Aura bernapas masuk
/// - `60–540ms`: 4 sudut viewfinder snap ke dalam (autofocus)
/// - `240–790ms`: Cincin fokus optik tergambar melingkar
/// - `340–920ms`: Siluet subjek utama & sekunder naik ke dalam bingkai
/// - `620–1140ms`: Titik kunci fokus Emerald berkedip ganda lalu terkunci
/// - `680–900ms`: Kilatan shutter putih tipis
/// - `760–1240ms`: Wordmark `LENSORA` naik halus
/// - `920–1700ms`: Progress bar bawah terisi penuh lalu masuk ke `/welcome` atau `/beranda`
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const int _totalMs = 2200;

  late final AnimationController _controller;
  late final Animation<double> _auraOpacity;
  late final Animation<double> _bracketAnim;
  late final Animation<double> _ringAnim;
  late final Animation<double> _sub1Anim;
  late final Animation<double> _sub2Anim;
  late final Animation<double> _dotOpacity;
  late final Animation<double> _dotScale;
  late final Animation<double> _shutterFlash;
  late final Animation<double> _wordmarkOpacity;
  late final Animation<double> _wordmarkDy;
  late final Animation<double> _progressFill;
  Timer? _startDelayTimer;
  Timer? _navTimer;
  bool _navigated = false;

  static Interval _msInterval(int startMs, int endMs, [Curve curve = Curves.linear]) {
    return Interval(
      (startMs / _totalMs).clamp(0.0, 1.0),
      (endMs / _totalMs).clamp(0.0, 1.0),
      curve: curve,
    );
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _totalMs),
    );

    const easeOutExpo = Cubic(0.22, 1.0, 0.36, 1.0);

    _auraOpacity = CurvedAnimation(
      parent: _controller,
      curve: _msInterval(0, 1000, Curves.easeOut),
    );
    _bracketAnim = CurvedAnimation(
      parent: _controller,
      curve: _msInterval(80, 680),
    );
    _ringAnim = CurvedAnimation(
      parent: _controller,
      curve: _msInterval(300, 960, easeOutExpo),
    );
    _sub1Anim = CurvedAnimation(
      parent: _controller,
      curve: _msInterval(420, 1000, easeOutExpo),
    );
    _sub2Anim = CurvedAnimation(
      parent: _controller,
      curve: _msInterval(540, 1120, easeOutExpo),
    );

    final dotClock = CurvedAnimation(
      parent: _controller,
      curve: _msInterval(760, 1380),
    );
    _dotOpacity = TweenSequence<double>(<TweenSequenceItem<double>>[
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 0.0, end: 1.0),
        weight: 28,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1.0, end: 0.25),
        weight: 18,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 0.25, end: 1.0),
        weight: 22,
      ),
      TweenSequenceItem<double>(
        tween: ConstantTween<double>(1.0),
        weight: 32,
      ),
    ]).animate(dotClock);
    _dotScale = TweenSequence<double>(<TweenSequenceItem<double>>[
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 0.0, end: 1.32),
        weight: 28,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1.32, end: 0.95),
        weight: 18,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 0.95, end: 1.15),
        weight: 22,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1.15, end: 1.0),
        weight: 32,
      ),
    ]).animate(dotClock);

    final flashClock = CurvedAnimation(
      parent: _controller,
      curve: _msInterval(840, 1100, Curves.easeOut),
    );
    _shutterFlash = TweenSequence<double>(<TweenSequenceItem<double>>[
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 0.0, end: 0.45),
        weight: 35,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 0.45, end: 0.0),
        weight: 65,
      ),
    ]).animate(flashClock);

    final wordClock = CurvedAnimation(
      parent: _controller,
      curve: _msInterval(940, 1520, easeOutExpo),
    );
    _wordmarkOpacity = wordClock;
    _wordmarkDy = Tween<double>(begin: 14.0, end: 0.0).animate(wordClock);

    _progressFill = CurvedAnimation(
      parent: _controller,
      curve: _msInterval(1120, 2120, Curves.easeInOutCubic),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted && !_navigated) {
        _navTimer?.cancel();
        _navTimer = Timer(const Duration(milliseconds: 550), _navigateNext);
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final disableAnim = MediaQuery.of(context).disableAnimations;
      if (disableAnim) {
        _controller.value = 1.0;
        _navTimer = Timer(const Duration(milliseconds: 650), _navigateNext);
      } else {
        _startDelayTimer = Timer(const Duration(milliseconds: 160), () {
          if (mounted && !_navigated) {
            _controller.forward(from: 0.0);
          }
        });
      }
    });

    unawaited(ref.read(mitraSessionProvider.notifier).restoreSession());
  }

  void _navigateNext() {
    if (!mounted || _navigated) return;
    _navigated = true;
    final session = ref.read(mitraSessionProvider);
    if (session.canAccessOperational) {
      context.go('/beranda');
    } else {
      context.go('/welcome');
    }
  }

  @override
  void dispose() {
    _startDelayTimer?.cancel();
    _navTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disableAnim = MediaQuery.of(context).disableAnimations;

    return Scaffold(
      backgroundColor: AppColors.bgSurfaceSoft,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _navigateNext,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final auraAlpha = disableAnim ? 1.0 : _auraOpacity.value;
            final flashAlpha = disableAnim ? 0.0 : _shutterFlash.value;
            final wordOpacity = disableAnim ? 1.0 : _wordmarkOpacity.value;
            final wordDy = disableAnim ? 0.0 : _wordmarkDy.value;
            final prog = disableAnim ? 1.0 : _progressFill.value;

            return Stack(
              fit: StackFit.expand,
              children: <Widget>[
                // Ambient Emerald Mist (top-left)
                Positioned(
                  left: -90,
                  top: -60,
                  child: Opacity(
                    opacity: auraAlpha,
                    child: const MinimalismAmbientAura(
                      diameter: 260,
                      color: AppColors.emeraldSoft,
                      peakOpacity: 0.93,
                    ),
                  ),
                ),
                // Ambient Warm Aura (bottom-right)
                Positioned(
                  right: -60,
                  bottom: -30,
                  child: Opacity(
                    opacity: auraAlpha,
                    child: const MinimalismAmbientAura(
                      diameter: 340,
                      color: AppColors.warnBg,
                      peakOpacity: 0.95,
                    ),
                  ),
                ),

                // Center Viewfinder Mark + Wordmark + Bottom Progress Track
                SafeArea(
                  child: Column(
                    children: <Widget>[
                      const Spacer(flex: 5),
                      LensoraViewfinderLogo(
                        bracketProgress: disableAnim ? 1.0 : _bracketAnim.value,
                        ringProgress: disableAnim ? 1.0 : _ringAnim.value,
                        primarySubjectProgress:
                            disableAnim ? 1.0 : _sub1Anim.value,
                        secondarySubjectProgress:
                            disableAnim ? 1.0 : _sub2Anim.value,
                        focusDotOpacity:
                            disableAnim ? 1.0 : _dotOpacity.value,
                        focusDotScale: disableAnim ? 1.0 : _dotScale.value,
                        semanticLabel: 'Logo Lensora Mitra',
                      ),
                      const SizedBox(height: 54),
                      Opacity(
                        opacity: wordOpacity,
                        child: Transform.translate(
                          offset: Offset(0, wordDy),
                          child: Text(
                            'LENSORA',
                            textAlign: TextAlign.center,
                            style: AppTypography.displayH1().copyWith(
                              fontSize: 26,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 6.0,
                            ),
                          ),
                        ),
                      ),
                      const Spacer(flex: 6),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 42),
                        child: Semantics(
                          label: 'Memuat aplikasi Lensora Mitra',
                          child: Container(
                            width: 68,
                            height: 3,
                            decoration: BoxDecoration(
                              color: AppColors.hairline,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.indicator),
                            ),
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: prog.clamp(0.0, 1.0),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppColors.emerald,
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.indicator,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Subtle White Shutter Flash Overlay
                if (flashAlpha > 0.001)
                  IgnorePointer(
                    child: ColoredBox(
                      color: AppColors.white.withValues(alpha: flashAlpha),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
