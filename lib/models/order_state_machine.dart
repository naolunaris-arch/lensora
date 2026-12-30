import 'package:lensora/models/enums.dart';

/// Exception terstruktur untuk pelanggaran transisi state atau aturan guard (HTTP 422/400).
class DomainRuleException implements Exception {
  const DomainRuleException({
    required this.statusCode,
    required this.message,
  });

  final int statusCode;
  final String message;

  @override
  String toString() => 'DomainRuleException($statusCode): $message';
}

/// Mesin Status Pesanan (Order State Machine) & Guard Pra-Liputan (`PRD.md` §5, `AGENTS.md` §4).
abstract final class OrderStateMachine {
  static const Map<OrderStatus, Set<OrderStatus>> allowedTransitions =
      <OrderStatus, Set<OrderStatus>>{
    OrderStatus.awaitingDp: <OrderStatus>{
      OrderStatus.dpPaid,
      OrderStatus.cancelled,
    },
    OrderStatus.dpPaid: <OrderStatus>{
      OrderStatus.refundRequested,
      OrderStatus.reassignmentPending,
      OrderStatus.onShoot,
    },
    OrderStatus.reassignmentPending: <OrderStatus>{
      OrderStatus.dpPaid,
      OrderStatus.refundRequested,
    },
    OrderStatus.refundRequested: <OrderStatus>{
      OrderStatus.refunded,
    },
    OrderStatus.onShoot: <OrderStatus>{
      OrderStatus.editing,
    },
    OrderStatus.editing: <OrderStatus>{
      OrderStatus.previewReady,
    },
    OrderStatus.previewReady: <OrderStatus>{
      OrderStatus.paidFull,
      OrderStatus.disputed,
    },
    OrderStatus.paidFull: <OrderStatus>{
      OrderStatus.completed,
      OrderStatus.disputed,
    },
    OrderStatus.disputed: <OrderStatus>{
      OrderStatus.previewReady,
      OrderStatus.completed,
      OrderStatus.refundRequested,
    },
    OrderStatus.cancelled: <OrderStatus>{},
    OrderStatus.refunded: <OrderStatus>{},
    OrderStatus.completed: <OrderStatus>{},
  };

  /// Memeriksa apakah transisi `from -> to` diizinkan.
  static bool canTransition(OrderStatus from, OrderStatus to) {
    return allowedTransitions[from]?.contains(to) ?? false;
  }

  /// Memvalidasi transisi atau melempar [DomainRuleException] `422 Unprocessable Entity`.
  static void assertTransition(OrderStatus from, OrderStatus to) {
    if (!canTransition(from, to)) {
      throw DomainRuleException(
        statusCode: 422,
        message: 'Transisi status tidak diizinkan: ${from.name} -> ${to.name}.',
      );
    }
  }

  /// Guard Pra-Liputan (`AGENTS.md` §4.5):
  /// Lapor berhalangan darurat hanya diizinkan saat `DP_PAID`.
  static bool canReportUnavailable(OrderStatus status) {
    return status == OrderStatus.dpPaid;
  }

  /// Memvalidasi syarat lapor berhalangan darurat (`M05B`).
  static void assertReportUnavailable({
    required OrderStatus status,
    required EmergencyReasonCategory? category,
    required String chronology,
    required String? evidencePath,
  }) {
    if (!canReportUnavailable(status)) {
      throw const DomainRuleException(
        statusCode: 422,
        message:
            'Lapor berhalangan hanya diizinkan pada tahap Pra-Liputan (Terkonfirmasi).',
      );
    }
    if (category == null) {
      throw const DomainRuleException(
        statusCode: 400,
        message: 'Kategori alasan darurat wajib dipilih.',
      );
    }
    if (chronology.trim().length < 10) {
      throw const DomainRuleException(
        statusCode: 400,
        message: 'Kronologi singkat wajib diisi minimal 10 karakter.',
      );
    }
    if (evidencePath == null || evidencePath.trim().isEmpty) {
      throw const DomainRuleException(
        statusCode: 400,
        message: 'Bukti pendukung darurat (maks. 5 MB) wajib diunggah.',
      );
    }
  }

  /// Guard Pra-Liputan untuk pembatalan & refund klien (`422` bila `>= ON_SHOOT`).
  static bool canCancelRefund(OrderStatus status) {
    return status == OrderStatus.dpPaid;
  }

  /// Guard pengalihan mitra oleh admin.
  static bool canOfferReassignment(OrderStatus status) {
    return status == OrderStatus.dpPaid ||
        status == OrderStatus.reassignmentPending;
  }

  /// Fase Pra-Liputan (`M05`): hanya menampilkan aksi mulai liputan & lapor darurat.
  static bool isPreShootPhase(OrderStatus status) {
    return status == OrderStatus.dpPaid ||
        status == OrderStatus.reassignmentPending;
  }

  /// Fase Berjalan / Pasca-Liputan (`M05A`): dilarang merender tombol lapor berhalangan.
  static bool isRunningOrPostShootPhase(OrderStatus status) {
    return status == OrderStatus.onShoot ||
        status == OrderStatus.editing ||
        status == OrderStatus.previewReady ||
        status == OrderStatus.paidFull ||
        status == OrderStatus.completed ||
        status == OrderStatus.disputed;
  }

  /// Validasi aturan pemesanan minimal H-1 (`tanggal_acara >= hari ini + 1`).
  static void assertBookingDateH1({
    required DateTime eventDate,
    required DateTime now,
  }) {
    final today = DateTime(now.year, now.month, now.day);
    final eventDay = DateTime(eventDate.year, eventDate.month, eventDate.day);
    if (!eventDay.isAfter(today)) {
      throw const DomainRuleException(
        statusCode: 422,
        message: 'Tanggal pemesanan minimal H-1 (esok hari).',
      );
    }
  }

  /// Pemetaan 1..5 untuk stepper 5 tahap (`Terjadwal → Liputan → Editing → Pratinjau → Selesai`).
  static int stepperStage(OrderStatus status) {
    return switch (status) {
      OrderStatus.awaitingDp ||
      OrderStatus.dpPaid ||
      OrderStatus.reassignmentPending ||
      OrderStatus.refundRequested ||
      OrderStatus.refunded ||
      OrderStatus.cancelled =>
        1,
      OrderStatus.onShoot => 2,
      OrderStatus.editing => 3,
      OrderStatus.previewReady ||
      OrderStatus.paidFull ||
      OrderStatus.disputed =>
        4,
      OrderStatus.completed => 5,
    };
  }

  /// Label status ramah Mitra (0% istilah teknis "Escrow").
  static String statusLabel(OrderStatus status) {
    return switch (status) {
      OrderStatus.awaitingDp => 'Menunggu Bayar DP',
      OrderStatus.dpPaid => 'Terkonfirmasi',
      OrderStatus.cancelled => 'Dibatalkan',
      OrderStatus.reassignmentPending => 'Pengalihan Mitra',
      OrderStatus.refundRequested => 'Menunggu Pengembalian Dana',
      OrderStatus.refunded => 'Dana Dikembalikan',
      OrderStatus.onShoot => 'Sedang Liputan',
      OrderStatus.editing => 'Sedang Editing',
      OrderStatus.previewReady => 'Pratinjau Siap',
      OrderStatus.paidFull => 'Lunas • Menunggu Konfirmasi',
      OrderStatus.completed => 'Selesai',
      OrderStatus.disputed => 'Keluhan / Revisi',
    };
  }

  /// Guard penentuan apakah akun Mitra boleh mengakses fitur operasional (`AGENTS.md` §2).
  static bool canAccessOperationalFeatures({
    required VerificationStatus verificationStatus,
    required bool agreedToTerms,
    required SanctionStatus sanctionStatus,
  }) {
    if (verificationStatus != VerificationStatus.approved) return false;
    if (!agreedToTerms) return false;
    if (sanctionStatus == SanctionStatus.suspended ||
        sanctionStatus == SanctionStatus.banned) {
      return false;
    }
    return true;
  }

  /// Guard Check-in Hari-H (`PRD.md` v1.6 US-M04):
  /// Transisi `DP_PAID -> ON_SHOOT` wajib pada hari-H dengan kode 6 digit dari Klien
  /// agar hak pembatalan pra-liputan Klien terlindungi.
  static void assertCheckInHariH({
    required OrderStatus status,
    required DateTime eventDate,
    required DateTime now,
    required String inputCode,
    String? expectedCode,
    bool enforceSameDay = true,
  }) {
    if (status != OrderStatus.dpPaid) {
      throw const DomainRuleException(
        statusCode: 422,
        message: 'Check-in hanya diizinkan pada pesanan berstatus Terkonfirmasi.',
      );
    }
    final cleaned = inputCode.replaceAll(RegExp(r'\s+'), '');
    if (!RegExp(r'^\d{6}$').hasMatch(cleaned)) {
      throw const DomainRuleException(
        statusCode: 400,
        message: 'Kode Check-in wajib terdiri dari 6 digit angka.',
      );
    }
    if (enforceSameDay) {
      final today = DateTime(now.year, now.month, now.day);
      final eventDay = DateTime(eventDate.year, eventDate.month, eventDate.day);
      if (today.isBefore(eventDay)) {
        throw const DomainRuleException(
          statusCode: 422,
          message:
              'Check-in hanya dapat dilakukan mulai hari-H tanggal acara untuk melindungi hak pembatalan klien.',
        );
      }
    }
    if (expectedCode != null &&
        expectedCode.isNotEmpty &&
        cleaned != expectedCode.replaceAll(RegExp(r'\s+'), '')) {
      throw const DomainRuleException(
        statusCode: 422,
        message: 'Kode Check-in 6 digit tidak sesuai dengan kode pada halaman Klien.',
      );
    }
  }

  /// Guard batas revisi maksimal (`PRD.md` v1.6 US-C09/US-M05: maks. 2x revisi).
  static void assertRevisionAllowed(int currentRevisionCount) {
    if (currentRevisionCount >= 2) {
      throw const DomainRuleException(
        statusCode: 422,
        message:
            'Batas maksimal 2x revisi telah tercapai. Sengketa diteruskan ke putusan final Admin.',
      );
    }
  }

  /// Validasi pengiriman KYC 4 langkah (`PUT /mitra/kyc`).
  static void assertKycSubmission({
    String? urlKtp,
    String? urlSwafotoKtp,
    String? urlBukuTabungan,
    String? namaBank,
    String? noRekening,
    String? atasNamaRekening,
    required int portfolioCount,
    required bool setujuKetentuan,
  }) {
    final hasBankArgs =
        namaBank != null || noRekening != null || atasNamaRekening != null;
    if (hasBankArgs &&
        ((namaBank == null || namaBank.trim().isEmpty) ||
            (noRekening == null || noRekening.trim().isEmpty) ||
            (atasNamaRekening == null || atasNamaRekening.trim().isEmpty))) {
      throw const DomainRuleException(
        statusCode: 400,
        message: 'Bank tujuan, nomor rekening, dan nama pemilik wajib diisi.',
      );
    }
    if (portfolioCount < 3) {
      throw const DomainRuleException(
        statusCode: 400,
        message: 'Minimal 3 karya portofolio asli wajib diunggah.',
      );
    }
    if (!setujuKetentuan) {
      throw const DomainRuleException(
        statusCode: 400,
        message: 'Persetujuan 6 poin Ketentuan Penyedia Jasa v1.2 wajib dicentang.',
      );
    }
  }
}
