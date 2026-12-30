import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lensora/theme/app_colors.dart';

/// Skala tipografi 7 ukuran Lensora FIXX (`Poppins` + `Inter`).
///
/// Gunakan [tabular] pada semua nominal Rupiah, jam, durasi, tanggal,
/// dan kode `#LNS-XXXXXX` / `#PAY-XXXX`.
abstract final class AppTypography {
  static const List<FontFeature> tabularFeatures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  // Display / H1 — 28px Poppins Bold (1.20)
  static TextStyle displayH1({Color color = AppColors.textPrimary}) {
    return GoogleFonts.poppins(
      fontSize: 28,
      fontWeight: FontWeight.w700,
      height: 1.20,
      color: color,
      fontFeatures: tabularFeatures,
    );
  }

  // Heading / H2 — 22px Poppins Bold (1.30)
  static TextStyle headingH2({Color color = AppColors.textPrimary}) {
    return GoogleFonts.poppins(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      height: 1.30,
      color: color,
    );
  }

  // Heading / Bagian — 16px Poppins SemiBold / Bold (1.35)
  static TextStyle headingSection({
    Color color = AppColors.textPrimary,
    FontWeight weight = FontWeight.w600,
  }) {
    return GoogleFonts.poppins(
      fontSize: 16,
      fontWeight: weight,
      height: 1.35,
      color: color,
    );
  }

  // Label / Tombol & Harga — 14px Poppins SemiBold / Bold (1.40)
  static TextStyle labelButton({
    Color color = AppColors.white,
    FontWeight weight = FontWeight.w600,
  }) {
    return GoogleFonts.poppins(
      fontSize: 14,
      fontWeight: weight,
      height: 1.40,
      color: color,
    );
  }

  static TextStyle priceHighlight({
    Color color = AppColors.emerald,
    double fontSize = 14,
  }) {
    return GoogleFonts.poppins(
      fontSize: fontSize,
      fontWeight: FontWeight.w700,
      height: 1.35,
      color: color,
      fontFeatures: tabularFeatures,
    );
  }

  static TextStyle cardTitle({Color color = AppColors.textPrimary}) {
    return GoogleFonts.poppins(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 1.35,
      color: color,
    );
  }

  // Body / Utama — 14px Inter Regular / Medium (1.55)
  static TextStyle bodyMain({
    Color color = AppColors.textPrimary,
    FontWeight weight = FontWeight.w400,
    bool tabular = false,
  }) {
    return GoogleFonts.inter(
      fontSize: 14,
      fontWeight: weight,
      height: 1.55,
      color: color,
      fontFeatures: tabular ? tabularFeatures : null,
    );
  }

  // Body / Sedang — 13px Inter Regular / SemiBold (1.50)
  static TextStyle bodyMedium({
    Color color = AppColors.textSecondary,
    FontWeight weight = FontWeight.w400,
    bool tabular = false,
  }) {
    return GoogleFonts.inter(
      fontSize: 13,
      fontWeight: weight,
      height: 1.50,
      color: color,
      fontFeatures: tabular ? tabularFeatures : null,
    );
  }

  // Body / Kecil — 12px Inter Regular / Medium / SemiBold (1.40)
  static TextStyle bodySmall({
    Color color = AppColors.textSecondary,
    FontWeight weight = FontWeight.w400,
    bool tabular = false,
  }) {
    return GoogleFonts.inter(
      fontSize: 12,
      fontWeight: weight,
      height: 1.40,
      color: color,
      fontFeatures: tabular ? tabularFeatures : null,
    );
  }

  // Caption / Micro — 11px Inter Regular / Medium / SemiBold (1.30)
  static TextStyle captionMicro({
    Color color = AppColors.textMuted,
    FontWeight weight = FontWeight.w600,
    bool tabular = true,
  }) {
    return GoogleFonts.inter(
      fontSize: 11,
      fontWeight: weight,
      height: 1.30,
      color: color,
      fontFeatures: tabular ? tabularFeatures : null,
    );
  }

  // Timestamp / Watermark — 10px Inter Medium / SemiBold (1.30)
  static TextStyle micro({
    Color color = AppColors.textMuted,
    FontWeight weight = FontWeight.w500,
    bool tabular = true,
  }) {
    return GoogleFonts.inter(
      fontSize: 10,
      fontWeight: weight,
      height: 1.30,
      color: color,
      fontFeatures: tabular ? tabularFeatures : null,
    );
  }
}
