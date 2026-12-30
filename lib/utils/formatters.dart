import 'package:flutter/services.dart';

/// Utilitas pemformatan nominal uang (int Rupiah) & waktu WIB (Asia/Jakarta).
abstract final class AppFormatters {
  /// Format integer rupiah menjadi `Rp4.275.000` atau `-Rp2.000.000`.
  static String rupiah(int amount, {bool showPlusSign = false}) {
    final isNegative = amount < 0;
    final absVal = amount.abs();
    final digits = absVal.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final reverseIndex = digits.length - i;
      buffer.write(digits[i]);
      if (reverseIndex > 1 && reverseIndex % 3 == 1) {
        buffer.write('.');
      }
    }
    final prefix = isNegative
        ? '-Rp'
        : showPlusSign && amount > 0
            ? '+Rp'
            : 'Rp';
    return '$prefix$buffer';
  }

  /// Format ringkas seperti `Rp4,27 jt`, `Rp1,5 jt`, `Rp75rb`.
  static String rupiahCompact(int amount) {
    final isNegative = amount < 0;
    final absVal = amount.abs();
    final sign = isNegative ? '-' : '';
    if (absVal >= 1000000) {
      final millions = absVal ~/ 1000000;
      final remainder = (absVal % 1000000) ~/ 10000;
      if (remainder == 0) {
        return '${sign}Rp$millions jt';
      }
      final decimalStr = remainder % 10 == 0
          ? (remainder ~/ 10).toString()
          : remainder.toString().padLeft(2, '0');
      return '${sign}Rp$millions,$decimalStr jt';
    }
    if (absVal >= 1000) {
      final thousands = absVal ~/ 1000;
      return '${sign}Rp${thousands}rb';
    }
    return '${sign}Rp$absVal';
  }

  /// Format angka input dengan pemisah titik ribuan (`2.000.000`).
  static String thousandSeparated(int amount) {
    final digits = amount.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final reverseIndex = digits.length - i;
      buffer.write(digits[i]);
      if (reverseIndex > 1 && reverseIndex % 3 == 1) {
        buffer.write('.');
      }
    }
    return buffer.toString();
  }

  /// Parse string rupiah/titik menjadi integer rupiah aman.
  static int parseRupiah(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleaned.isEmpty) return 0;
    return int.tryParse(cleaned) ?? 0;
  }

  static const List<String> _monthsShort = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static const List<String> _monthsFull = <String>[
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  /// Contoh: `24 Des 2026`.
  static String dateShort(DateTime date) {
    return '${date.day} ${_monthsShort[date.month - 1]} ${date.year}';
  }

  /// Contoh: `24 Des`.
  static String dateDayMonth(DateTime date) {
    return '${date.day} ${_monthsShort[date.month - 1]}';
  }

  /// Contoh: `Desember 2026`.
  static String monthYear(DateTime date) {
    return '${_monthsFull[date.month - 1]} ${date.year}';
  }

  /// Contoh: `21 Des 2026, 21:00 WIB`.
  static String dateTimeWib(DateTime date) {
    final hh = date.hour.toString().padLeft(2, '0');
    final mm = date.minute.toString().padLeft(2, '0');
    return '${dateShort(date)}, $hh:$mm WIB';
  }
}

/// TextInputFormatter otomatis menambahkan pemisah ribuan titik (`2.000.000`).
class RupiahInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      return const TextEditingValue();
    }
    final parsed = int.tryParse(digits) ?? 0;
    final formatted = AppFormatters.thousandSeparated(parsed);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
