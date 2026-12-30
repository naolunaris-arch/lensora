// Seluruh enumerasi domain Lensora sesuai `PRD.md` v1.6 Bagian 5 & 6
// lengkap dengan pemetaan wire JSON Laravel (`SCREAMING_SNAKE_CASE`).

enum UserRole {
  client('client'),
  mitra('mitra'),
  admin('admin');

  const UserRole(this.wireValue);
  final String wireValue;
}

enum ServiceType {
  foto('Fotografi', 'FOTO'),
  video('Videografi', 'VIDEO'),
  keduanya('Keduanya', 'KEDUANYA');

  const ServiceType(this.label, this.wireValue);
  final String label;
  final String wireValue;

  static ServiceType fromWire(String? raw) {
    final normalized = (raw ?? '').trim().toUpperCase();
    return switch (normalized) {
      'FOTO' => ServiceType.foto,
      'VIDEO' => ServiceType.video,
      _ => ServiceType.keduanya,
    };
  }
}

enum VerificationStatus {
  draft('DRAFT', 'DRAFT'),
  pendingKyc('MENUNGGU VERIFIKASI', 'PENDING_KYC'),
  approved('APPROVED', 'APPROVED'),
  rejected('REJECTED', 'REJECTED');

  const VerificationStatus(this.label, this.wireValue);
  final String label;
  final String wireValue;

  static VerificationStatus fromWire(String? raw) {
    final normalized = (raw ?? '').trim().toUpperCase();
    return switch (normalized) {
      'PENDING_KYC' || 'PENDINGKYC' => VerificationStatus.pendingKyc,
      'APPROVED' => VerificationStatus.approved,
      'REJECTED' => VerificationStatus.rejected,
      _ => VerificationStatus.draft,
    };
  }
}

enum SanctionStatus {
  normal('NORMAL', 'NORMAL'),
  warning('WARNING', 'WARNING'),
  suspended('SUSPENDED', 'SUSPENDED'),
  banned('BANNED', 'BANNED');

  const SanctionStatus(this.label, this.wireValue);
  final String label;
  final String wireValue;

  static SanctionStatus fromWire(String? raw) {
    final normalized = (raw ?? '').trim().toUpperCase();
    return switch (normalized) {
      'WARNING' => SanctionStatus.warning,
      'SUSPENDED' => SanctionStatus.suspended,
      'BANNED' => SanctionStatus.banned,
      _ => SanctionStatus.normal,
    };
  }
}

enum AppealStatus {
  none('NONE'),
  submitted('SUBMITTED'),
  approved('APPROVED'),
  rejected('REJECTED');

  const AppealStatus(this.wireValue);
  final String wireValue;

  static AppealStatus fromWire(String? raw) {
    final normalized = (raw ?? '').trim().toUpperCase();
    return switch (normalized) {
      'SUBMITTED' => AppealStatus.submitted,
      'APPROVED' => AppealStatus.approved,
      'REJECTED' => AppealStatus.rejected,
      _ => AppealStatus.none,
    };
  }
}

enum MediaType {
  photo('PHOTO'),
  video('VIDEO');

  const MediaType(this.wireValue);
  final String wireValue;

  static MediaType fromWire(String? raw) =>
      (raw ?? '').trim().toUpperCase() == 'VIDEO'
          ? MediaType.video
          : MediaType.photo;
}

enum AvailabilityStatus {
  available('Tersedia', 'AVAILABLE'),
  locked('Menunggu DP (60 mnt)', 'LOCKED'),
  booked('Dipesan', 'BOOKED'),
  offline('Diblokir / Order Offline', 'OFFLINE');

  const AvailabilityStatus(this.label, this.wireValue);
  final String label;
  final String wireValue;

  static AvailabilityStatus fromWire(String? raw) {
    final normalized = (raw ?? '').trim().toUpperCase();
    return switch (normalized) {
      'LOCKED' => AvailabilityStatus.locked,
      'BOOKED' => AvailabilityStatus.booked,
      'OFFLINE' => AvailabilityStatus.offline,
      _ => AvailabilityStatus.available,
    };
  }
}

enum OrderStatus {
  awaitingDp('AWAITING_DP'),
  dpPaid('DP_PAID'),
  cancelled('CANCELLED'),
  reassignmentPending('REASSIGNMENT_PENDING'),
  refundRequested('REFUND_REQUESTED'),
  refunded('REFUNDED'),
  onShoot('ON_SHOOT'),
  editing('EDITING'),
  previewReady('PREVIEW_READY'),
  paidFull('PAID_FULL'),
  completed('COMPLETED'),
  disputed('DISPUTED');

  const OrderStatus(this.wireValue);
  final String wireValue;

  static OrderStatus fromWire(String? raw) {
    final normalized = (raw ?? '').trim().toUpperCase();
    return switch (normalized) {
      'AWAITING_DP' || 'AWAITINGDP' => OrderStatus.awaitingDp,
      'DP_PAID' || 'DPPAID' => OrderStatus.dpPaid,
      'CANCELLED' => OrderStatus.cancelled,
      'REASSIGNMENT_PENDING' ||
      'REASSIGNMENTPENDING' =>
        OrderStatus.reassignmentPending,
      'REFUND_REQUESTED' || 'REFUNDREQUESTED' => OrderStatus.refundRequested,
      'REFUNDED' => OrderStatus.refunded,
      'ON_SHOOT' || 'ONSHOOT' => OrderStatus.onShoot,
      'EDITING' => OrderStatus.editing,
      'PREVIEW_READY' || 'PREVIEWREADY' => OrderStatus.previewReady,
      'PAID_FULL' || 'PAIDFULL' => OrderStatus.paidFull,
      'COMPLETED' => OrderStatus.completed,
      'DISPUTED' => OrderStatus.disputed,
      _ => OrderStatus.dpPaid,
    };
  }
}

enum EmergencyReasonCategory {
  medis(
    'Medis / Kondisi Kesehatan Darurat',
    'Sertakan surat dokter atau rumah sakit.',
    'MEDIS',
  ),
  peralatan(
    'Kerusakan Peralatan Utama',
    'Foto kondisi kamera/lensa atau nota servis.',
    'PERALATAN',
  ),
  forceMajeure(
    'Force Majeure / Bencana Alam',
    'Bukti kondisi lokasi atau penutupan akses.',
    'FORCE_MAJEURE',
  );

  const EmergencyReasonCategory(this.title, this.subtitle, this.wireValue);
  final String title;
  final String subtitle;
  final String wireValue;
}

enum ReassignmentApprovalStatus {
  searching('SEARCHING'),
  offered('OFFERED'),
  accepted('ACCEPTED'),
  rejected('REJECTED'),
  expired('EXPIRED'),
  noCandidate('NO_CANDIDATE');

  const ReassignmentApprovalStatus(this.wireValue);
  final String wireValue;
}

enum OtpPurpose {
  register(
    'Verifikasi Pendaftaran',
    'Masukkan kode 6 digit untuk memverifikasi akun baru Anda.',
    'REGISTER',
  ),
  resetPassword(
    'Atur Ulang Kata Sandi',
    'Masukkan kode 6 digit lalu buat kata sandi baru untuk akun Mitra.',
    'RESET_PASSWORD',
  ),
  changeBank(
    'Re-verifikasi Ubah Rekening',
    'Konfirmasi OTP untuk mengajukan perubahan rekening pencairan ke Admin.',
    'CHANGE_BANK',
  ),
  deleteAccount(
    'Konfirmasi Hapus Akun (UU PDP)',
    'Masukkan kode 6 digit untuk mengonfirmasi penghapusan & anonimisasi akun permanen.',
    'DELETE_ACCOUNT',
  );

  const OtpPurpose(this.title, this.subtitle, this.wireValue);
  final String title;
  final String subtitle;
  final String wireValue;

  static OtpPurpose fromWire(String? raw) {
    final normalized = (raw ?? '').trim().toUpperCase();
    return switch (normalized) {
      'RESET_PASSWORD' || 'RESETPASSWORD' => OtpPurpose.resetPassword,
      'CHANGE_BANK' || 'CHANGEBANK' => OtpPurpose.changeBank,
      'DELETE_ACCOUNT' || 'DELETEACCOUNT' => OtpPurpose.deleteAccount,
      _ => OtpPurpose.register,
    };
  }
}

enum WalletLedgerType {
  hold('ESCROW_HOLD'),
  release('ESCROW_RELEASE'),
  platformFee('PLATFORM_FEE'),
  payoutDebit('PAYOUT_DEBIT'),
  payoutReversal('PAYOUT_REVERSAL'),
  refundReversal('REFUND_REVERSAL');

  const WalletLedgerType(this.wireValue);
  final String wireValue;
}

enum PaymentType { dp, pelunasan }

enum PaymentStatus { pending, paid, failed, expired }

/// Status penahanan dana pada lapisan data (UI selalu menampilkan
/// "Dana Tertahan" / "Dana Aman" / "Masuk Saldo", bebas jargon teknis).
enum FundHoldStatus { none, held, frozen, released, refunded }

enum RefundStatus { requested, processing, completed, rejected }

enum FeedbackType { review, complaint }

enum FeedbackStatus {
  published,
  hidden,
  open,
  inReview,
  resolvedMitra,
  resolvedRefund,
}

enum NotificationCategory {
  booking('Booking'),
  keuangan('Keuangan'),
  ulasan('Ulasan'),
  pengingat('Pengingat H-1');

  const NotificationCategory(this.label);
  final String label;
}

enum PayoutStatus {
  pending('Menunggu Otorisasi'),
  approved('Disetujui'),
  transferred('Terkirim'),
  rejected('Ditolak');

  const PayoutStatus(this.label);
  final String label;
}

enum GearCategory {
  kamera('Kamera'),
  lensa('Lensa'),
  lighting('Lighting');

  const GearCategory(this.label);
  final String label;
}
