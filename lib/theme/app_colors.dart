import 'package:flutter/material.dart';

/// Lensora FIXX Minimalist Design System — 3-Layer Color Tokens (Mode Terang).
///
/// Kontrak mutlak:
/// - 0% warna biru pada seluruh elemen UI Lensora.
/// - Pengecualian hukum merek tunggal: [googleBrandBlue] hanya dipakai untuk
///   ikon resmi multi-warna pada tombol OAuth Google di layar M01.
abstract final class AppColors {
  // ---------------------------------------------------------------------------
  // Layer 1: Primitive Tokens (FIXX Tokens)
  // ---------------------------------------------------------------------------
  static const Color white = Color(0xFFFFFFFF);
  static const Color alabaster = Color(0xFFF6F7F7);
  static const Color hairline = Color(0xFFE8EBEE);
  static const Color borderControl = Color(0xFFDCE1E6);
  static const Color muted = Color(0xFF5C6473);
  static const Color secondary = Color(0xFF4E5562);
  static const Color ink = Color(0xFF111315);
  static const Color inkPressed = Color(0xFF262A30);

  // Brand Accent — Emerald (0% Blue)
  static const Color emeraldSoft = Color(0xFFECFDF5);
  static const Color emeraldBorder = Color(0xFFA7F3D0);
  static const Color emerald = Color(0xFF047857);
  static const Color emeraldDeep = Color(0xFF065F46);

  // Semantic Status
  static const Color starAmber = Color(0xFFD97706);
  static const Color warnBg = Color(0xFFFEF3C7);
  static const Color warnBorder = Color(0xFFFDE68A);
  static const Color warnFg = Color(0xFF92400E);

  static const Color dangerBg = Color(0xFFFEF2F2);
  static const Color dangerBorder = Color(0xFFFECACA);
  static const Color dangerDot = Color(0xFFDC2626);
  static const Color dangerFg = Color(0xFFB91C1C);
  static const Color dangerPressed = Color(0xFF991B1B);

  // ---------------------------------------------------------------------------
  // Layer 2: Semantic Tokens
  // ---------------------------------------------------------------------------
  static const Color bgCanvas = white;
  static const Color bgSurfaceSoft = alabaster;
  static const Color textPrimary = ink;
  static const Color textSecondary = secondary;
  static const Color textMuted = muted;
  static const Color accentPrimary = emerald;
  static const Color accentHover = emeraldDeep;
  static const Color accentSoft = emeraldSoft;
  static const Color actionInk = ink;
  static const Color focusRing = emerald;

  // ---------------------------------------------------------------------------
  // Layer 3: Component Tokens
  // ---------------------------------------------------------------------------
  static const Color btnPrimaryBg = accentPrimary;
  static const Color btnPrimaryPressed = accentHover;
  static const Color btnPrimaryFg = white;

  static const Color btnInkBg = actionInk;
  static const Color btnInkPressed = inkPressed;
  static const Color btnInkFg = white;

  static const Color btnOutlineBg = white;
  static const Color btnOutlineBorder = borderControl;
  static const Color btnOutlineFg = textPrimary;

  static const Color btnDangerBg = dangerFg;
  static const Color btnDangerPressed = dangerPressed;
  static const Color btnDangerFg = white;

  static const Color btnDisabledBg = hairline;
  static const Color btnDisabledFg = muted;

  static const Color inputIdleBg = bgSurfaceSoft;
  static const Color inputFocusBg = white;
  static const Color inputFocusBorder = accentPrimary;
  static const Color inputErrorBorder = dangerFg;

  static const Color cardSoftBg = bgSurfaceSoft;
  static const Color cardOutlinedBg = white;
  static const Color cardOutlinedBorder = hairline;

  // Watermark overlay (non-destructive translucent ink)
  static const Color watermarkOverlayBg = Color(0x99111315);

  // Official third-party Google OAuth mark colors (ONLY used inside M01 G icon)
  static const Color googleMarkG1 = Color(0xFF4285F4);
  static const Color googleMarkG2 = Color(0xFF34A853);
  static const Color googleMarkG3 = Color(0xFFFBBC05);
  static const Color googleMarkG4 = Color(0xFFEA4335);
}
