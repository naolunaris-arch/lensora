import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lensora/models/entities.dart';
import 'package:lensora/models/enums.dart';
import 'package:lensora/models/order_state_machine.dart';
import 'package:lensora/repositories/mock_mitra_repository.dart';
import 'package:lensora/services/lensora_api_client.dart';
import 'package:lensora/services/session_storage.dart';
import 'package:lensora/utils/formatters.dart';

final sessionStorageProvider = Provider<SessionStorage>(
  (_) => SessionStorage(),
);

final apiClientProvider = Provider<LensoraApiClient>((ref) {
  final client = LensoraApiClient();
  ref.onDispose(client.dispose);
  return client;
});

/// State sesi autentikasi, profil KYC 4 langkah, dan kepatuhan Mitra.
class MitraSessionState {
  const MitraSessionState({
    required this.isAuthenticated,
    required this.user,
    required this.profile,
    required this.onboardingPortfolios,
  });

  final bool isAuthenticated;
  final UserAccount user;
  final MitraProfile profile;
  final List<PortfolioItem> onboardingPortfolios;

  bool get canAccessOperational =>
      isAuthenticated &&
      OrderStateMachine.canAccessOperationalFeatures(
        verificationStatus: profile.statusVerifikasi,
        agreedToTerms: profile.setujuKetentuan,
        sanctionStatus: profile.statusSanksi,
      );

  MitraSessionState copyWith({
    bool? isAuthenticated,
    UserAccount? user,
    MitraProfile? profile,
    List<PortfolioItem>? onboardingPortfolios,
  }) {
    return MitraSessionState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      user: user ?? this.user,
      profile: profile ?? this.profile,
      onboardingPortfolios: onboardingPortfolios ?? this.onboardingPortfolios,
    );
  }
}

class MitraSessionNotifier extends Notifier<MitraSessionState> {
  @override
  MitraSessionState build() {
    return MitraSessionState(
      isAuthenticated: false,
      user: MockMitraRepository.emptyUser(),
      profile: MockMitraRepository.emptyProfile(),
      onboardingPortfolios: const <PortfolioItem>[],
    );
  }

  Future<void> _persistCurrentSession() async {
    final storage = ref.read(sessionStorageProvider);
    final p = state.profile;
    final u = state.user;
    await storage.save(
      PersistedMitraSession(
        isAuthenticated: state.isAuthenticated,
        nama: u.nama,
        email: u.email,
        noHp: u.noHp,
        namaUsaha: p.namaUsaha,
        kota: p.kota,
        deskripsi: p.deskripsi,
        jenisLayanan: p.jenisLayanan,
        namaBank: p.namaBank,
        noRekening: p.noRekening,
        atasNamaRekening: p.atasNamaRekening,
        statusVerifikasi: p.statusVerifikasi,
        statusSanksi: p.statusSanksi,
        setujuKetentuan: p.setujuKetentuan,
        avatarBase64:
            p.avatarBytes != null ? base64Encode(p.avatarBytes!) : null,
        avatarUrl: p.avatarUrl,
        accessToken: ref.read(apiClientProvider).bearerToken,
        refreshToken: ref.read(apiClientProvider).refreshToken,
        pendingBankChange: p.pendingBankChange,
      ),
    );
  }

  /// Memulihkan sesi tersimpan dari `SharedPreferences` saat aplikasi dibuka.
  Future<bool> restoreSession() async {
    final saved = await ref.read(sessionStorageProvider).load();
    if (saved == null || !saved.isAuthenticated) return false;

    if (saved.accessToken != null && saved.accessToken!.isNotEmpty) {
      ref.read(apiClientProvider).setTokens(
            accessToken: saved.accessToken,
            refreshToken: saved.refreshToken,
          );
    }

    state = state.copyWith(
      isAuthenticated: true,
      user: state.user.copyWith(
        nama: saved.nama,
        email: saved.email,
        noHp: saved.noHp,
      ),
      profile: state.profile.copyWith(
        namaUsaha: saved.namaUsaha,
        kota: saved.kota,
        deskripsi: saved.deskripsi,
        jenisLayanan: saved.jenisLayanan,
        namaBank: saved.namaBank,
        noRekening: saved.noRekening,
        atasNamaRekening: saved.atasNamaRekening,
        pendingBankChange: saved.pendingBankChange,
        statusVerifikasi: saved.statusVerifikasi,
        statusSanksi: saved.statusSanksi,
        setujuKetentuan: saved.setujuKetentuan,
        clearAvatar: true,
        avatarUrl: saved.avatarUrl,
        avatarBytes: saved.avatarBytes,
        ratingRata2: 0,
        totalUlasan: 0,
        daftarPeralatan: const <GearItem>[],
      ),
    );
    _applyCleanWorkspace(initialPortfolios: const <PortfolioItem>[]);
    return true;
  }

  /// Login ke akun Mitra terverifikasi dalam keadaan bersih (tanpa data dummy demo).
  void signInApproved({String? email, bool persist = true}) {
    final cleanEmail = (email ?? '').trim();
    final derivedName = cleanEmail.contains('@')
        ? cleanEmail.split('@').first.replaceAll('.', ' ').trim()
        : (cleanEmail.isNotEmpty ? cleanEmail : 'Mitra Lensora');
    final displayName =
        derivedName.isEmpty ? 'Mitra Lensora' : derivedName;
    final emptyUser = MockMitraRepository.emptyUser();
    final emptyProfile = MockMitraRepository.emptyProfile();

    state = state.copyWith(
      isAuthenticated: true,
      user: emptyUser.copyWith(
        nama: state.user.nama.isNotEmpty ? state.user.nama : displayName,
        email: cleanEmail.isNotEmpty ? cleanEmail : state.user.email,
        noHp: state.user.noHp,
      ),
      profile: emptyProfile.copyWith(
        namaUsaha: state.profile.namaUsaha.isNotEmpty
            ? state.profile.namaUsaha
            : displayName,
        kota: state.profile.kota,
        deskripsi: state.profile.deskripsi,
        jenisLayanan: state.profile.jenisLayanan,
        namaBank: state.profile.namaBank,
        noRekening: state.profile.noRekening,
        atasNamaRekening: state.profile.atasNamaRekening,
        avatarBytes: state.profile.avatarBytes,
        daftarPeralatan: state.profile.daftarPeralatan,
        statusVerifikasi: VerificationStatus.approved,
        setujuKetentuan: true,
        statusSanksi: SanctionStatus.normal,
      ),
      onboardingPortfolios: const <PortfolioItem>[],
    );
    _applyCleanWorkspace(initialPortfolios: const <PortfolioItem>[]);
    if (persist) {
      unawaited(_persistCurrentSession());
    }
  }

  /// Daftar akun baru → masuk alur verifikasi KYC 4 langkah (`DRAFT`) dalam keadaan bersih.
  void registerAndStartKyc({
    required String nama,
    required String email,
    required String noHp,
  }) {
    state = state.copyWith(
      isAuthenticated: true,
      user: state.user.copyWith(
        nama: nama.trim(),
        email: email.trim(),
        noHp: noHp.trim(),
      ),
      profile: state.profile.copyWith(
        namaUsaha: '',
        kota: '',
        deskripsi: '',
        peralatanUtamaRingkas: '',
        daftarPeralatan: const <GearItem>[],
        namaBank: '',
        noRekening: '',
        atasNamaRekening: '',
        clearAvatar: true,
        clearKycDocs: true,
        statusVerifikasi: VerificationStatus.draft,
        setujuKetentuan: false,
        statusSanksi: SanctionStatus.normal,
        jumlahPelanggaran: 0,
        ratingRata2: 0,
        totalUlasan: 0,
      ),
      onboardingPortfolios: const <PortfolioItem>[],
    );
    unawaited(_persistCurrentSession());
  }

  void updateKycStep1({
    required String namaUsaha,
    required String kota,
    required ServiceType jenisLayanan,
    required String deskripsi,
    required String peralatanUtama,
  }) {
    final parsedGears = peralatanUtama
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final gearItems = List<GearItem>.generate(parsedGears.length, (i) {
      final name = parsedGears[i];
      final lower = name.toLowerCase();
      final cat = lower.contains('mm') || lower.contains('lensa')
          ? GearCategory.lensa
          : lower.contains('godox') ||
                  lower.contains('light') ||
                  lower.contains('gimbal') ||
                  lower.contains('flash')
              ? GearCategory.lighting
              : GearCategory.kamera;
      return GearItem(
        id: 'gear-kyc-$i',
        nama: name,
        kategori: cat,
        spesifikasi: 'Peralatan Utama Mitra',
        aktif: true,
      );
    });

    state = state.copyWith(
      profile: state.profile.copyWith(
        namaUsaha: namaUsaha.trim(),
        kota: kota.trim(),
        jenisLayanan: jenisLayanan,
        deskripsi: deskripsi.trim(),
        peralatanUtamaRingkas: peralatanUtama.trim(),
        daftarPeralatan: gearItems,
      ),
    );
    unawaited(_persistCurrentSession());
  }

  void updateKycStep2({
    String? urlKtp,
    String? ktpFileInfo,
    Uint8List? ktpBytes,
    String? urlSwafotoKtp,
    String? swafotoFileInfo,
    Uint8List? fotoDiriBytes,
    String? urlBukuTabungan,
    String? bukuTabunganFileInfo,
    String? urlNpwpNib,
    String? npwpFileInfo,
    required String namaBank,
    required String noRekening,
    required String atasNamaRekening,
  }) {
    state = state.copyWith(
      profile: state.profile.copyWith(
        urlKtp: urlKtp,
        ktpFileInfo: ktpFileInfo,
        ktpBytes: ktpBytes,
        urlSwafotoKtp: urlSwafotoKtp,
        swafotoFileInfo: swafotoFileInfo,
        fotoDiriBytes: fotoDiriBytes,
        urlBukuTabungan: urlBukuTabungan,
        bukuTabunganFileInfo: bukuTabunganFileInfo,
        urlNpwpNib: urlNpwpNib,
        npwpFileInfo: npwpFileInfo,
        clearNpwp: urlNpwpNib == null,
        namaBank: namaBank.trim(),
        noRekening: noRekening.trim(),
        atasNamaRekening: atasNamaRekening.trim(),
      ),
    );
    unawaited(_persistCurrentSession());
  }

  void addOnboardingPortfolio(PortfolioItem item) {
    state = state.copyWith(
      onboardingPortfolios: <PortfolioItem>[
        ...state.onboardingPortfolios,
        item,
      ],
    );
  }

  void removeOnboardingPortfolio(String idPortofolio) {
    state = state.copyWith(
      onboardingPortfolios: state.onboardingPortfolios
          .where((p) => p.idPortofolio != idPortofolio)
          .toList(),
    );
  }

  /// Submit KYC 4/4 (validasi strict `AGENTS.md` §4.4).
  void submitKyc({required bool agreedToTerms}) {
    final p = state.profile;
    OrderStateMachine.assertKycSubmission(
      namaBank: p.namaBank,
      noRekening: p.noRekening,
      atasNamaRekening: p.atasNamaRekening,
      portfolioCount: state.onboardingPortfolios.length,
      setujuKetentuan: agreedToTerms,
    );
    state = state.copyWith(
      profile: p.copyWith(
        setujuKetentuan: true,
        tanggalSetujuKetentuan: DateTime.now(),
        statusVerifikasi: VerificationStatus.pendingKyc,
      ),
    );
    unawaited(
      ref.read(apiClientProvider).submitKycPayload(<String, Object?>{
        'nama_usaha': p.namaUsaha,
        'kota': p.kota,
        'jenis_layanan': p.jenisLayanan.wireValue,
        'nama_bank': p.namaBank,
        'no_rekening': p.noRekening,
        'atas_nama_rekening': p.atasNamaRekening,
        'setuju_ketentuan': true,
      }),
    );
    unawaited(_persistCurrentSession());
  }

  /// Mengubah status gate verifikasi/kepatuhan (`APPROVED` mengisolasi data akun baru vs demo).
  void simulateGateStatus({
    required VerificationStatus verificationStatus,
    required SanctionStatus sanctionStatus,
  }) {
    state = state.copyWith(
      isAuthenticated: true,
      profile: state.profile.copyWith(
        statusVerifikasi: verificationStatus,
        statusSanksi: sanctionStatus,
        setujuKetentuan: verificationStatus == VerificationStatus.approved
            ? true
            : state.profile.setujuKetentuan,
        jumlahPelanggaran: sanctionStatus == SanctionStatus.suspended ? 2 : 0,
      ),
    );

    if (verificationStatus == VerificationStatus.approved) {
      _applyCleanWorkspace(
        initialPortfolios: List<PortfolioItem>.from(state.onboardingPortfolios),
      );
    }
    unawaited(_persistCurrentSession());
  }

  void _applyCleanWorkspace({
    required List<PortfolioItem> initialPortfolios,
  }) {
    ref.read(ordersProvider.notifier).resetForNewAccount();
    ref.read(walletProvider.notifier).resetForNewAccount();
    ref.read(packagesProvider.notifier).resetForNewAccount();
    ref.read(portfolioProvider.notifier).setItems(initialPortfolios);
    ref.read(feedbacksProvider.notifier).resetForNewAccount();
    ref.read(chatProvider.notifier).resetForNewAccount();
    ref.read(notificationsProvider.notifier).resetForNewAccount();
    ref.read(calendarProvider.notifier).resetForNewAccount();
  }

  void updateProfileAndBank({
    required String namaUsaha,
    required String kota,
    required ServiceType jenisLayanan,
    required String deskripsi,
    required String noHp,
    required String namaBank,
    required String noRekening,
    required String atasNamaRekening,
  }) {
    state = state.copyWith(
      user: state.user.copyWith(noHp: noHp.trim()),
      profile: state.profile.copyWith(
        namaUsaha: namaUsaha.trim(),
        kota: kota.trim(),
        jenisLayanan: jenisLayanan,
        deskripsi: deskripsi.trim(),
        namaBank: namaBank.trim(),
        noRekening: noRekening.trim(),
        atasNamaRekening: atasNamaRekening.trim(),
      ),
    );
    unawaited(_persistCurrentSession());
  }

  void submitSanctionAppeal(String reason) {
    state = state.copyWith(
      profile: state.profile.copyWith(
        alasanBanding: reason.trim(),
        statusBanding: AppealStatus.submitted,
      ),
    );
  }

  void toggleGearActive(String gearId) {
    final updated = state.profile.daftarPeralatan
        .map((g) => g.id == gearId ? g.copyWith(aktif: !g.aktif) : g)
        .toList();
    state = state.copyWith(
      profile: state.profile.copyWith(daftarPeralatan: updated),
    );
  }

  void addGear({
    required String nama,
    required GearCategory kategori,
    required String spesifikasi,
  }) {
    final newItem = GearItem(
      id: 'gear-${DateTime.now().millisecondsSinceEpoch}',
      nama: nama.trim(),
      kategori: kategori,
      spesifikasi: spesifikasi.trim(),
      aktif: true,
    );
    state = state.copyWith(
      profile: state.profile.copyWith(
        daftarPeralatan: <GearItem>[...state.profile.daftarPeralatan, newItem],
      ),
    );
  }

  void updateGear(GearItem item) {
    final updated = state.profile.daftarPeralatan
        .map((g) => g.id == item.id ? item : g)
        .toList();
    state = state.copyWith(
      profile: state.profile.copyWith(daftarPeralatan: updated),
    );
  }

  void deleteGear(String gearId) {
    final updated = state.profile.daftarPeralatan
        .where((g) => g.id != gearId)
        .toList();
    state = state.copyWith(
      profile: state.profile.copyWith(daftarPeralatan: updated),
    );
  }

  void updateProfilePhoto(Uint8List bytes) {
    state = state.copyWith(
      profile: state.profile.copyWith(
        clearAvatar: true,
        avatarBytes: bytes,
      ),
    );
    unawaited(_persistCurrentSession());
  }

  void removeProfilePhoto() {
    state = state.copyWith(
      profile: state.profile.copyWith(clearAvatar: true),
    );
    unawaited(_persistCurrentSession());
  }

  /// Ajukan perubahan rekening pasca-KYC (rekening aktif tetap terkunci sampai OTP + Admin approve).
  void requestBankChange({
    required String namaBank,
    required String noRekening,
    required String atasNamaRekening,
    required bool otpVerified,
  }) {
    final pending = PendingBankChange(
      namaBank: namaBank.trim(),
      noRekening: noRekening.trim(),
      atasNamaRekening: atasNamaRekening.trim(),
      otpVerified: otpVerified,
      requestedAt: DateTime.now(),
    );
    state = state.copyWith(
      profile: state.profile.copyWith(pendingBankChange: pending),
    );
    unawaited(
      ref.read(apiClientProvider).requestBankChange(pending.toJson()),
    );
    unawaited(_persistCurrentSession());
  }

  /// Hapus & anonimisasi akun sesuai UU PDP (ditolak 422 bila ada pesanan aktif / saldo tertahan).
  void deleteAccountWithOtp({required String otpCode}) {
    final orders = ref.read(ordersProvider);
    final wallet = ref.read(walletProvider);
    final hasActiveOrder = orders.any(
      (o) =>
          o.status == OrderStatus.dpPaid ||
          o.status == OrderStatus.reassignmentPending ||
          o.status == OrderStatus.onShoot ||
          o.status == OrderStatus.editing ||
          o.status == OrderStatus.previewReady ||
          o.status == OrderStatus.paidFull ||
          o.status == OrderStatus.disputed,
    );
    if (hasActiveOrder) {
      throw const DomainRuleException(
        statusCode: 422,
        message:
            'Penghapusan akun belum dapat diproses karena masih terdapat pesanan aktif.',
      );
    }
    if (wallet.danaTertahan > 0) {
      throw const DomainRuleException(
        statusCode: 422,
        message:
            'Penghapusan akun belum dapat diproses selama masih ada saldo tertahan.',
      );
    }
    unawaited(
      ref.read(apiClientProvider).requestDeleteAccount(otpCode: otpCode),
    );
    signOut();
  }

  void signOut() {
    state = state.copyWith(isAuthenticated: false);
    unawaited(ref.read(apiClientProvider).logout());
    unawaited(ref.read(sessionStorageProvider).clear());
  }
}

final mitraSessionProvider =
    NotifierProvider<MitraSessionNotifier, MitraSessionState>(
  MitraSessionNotifier.new,
);

// -----------------------------------------------------------------------------
// Orders Provider (M03, M04, M05, M05A, M05B, M06)
// -----------------------------------------------------------------------------

class OrdersNotifier extends Notifier<List<OrderRecord>> {
  @override
  List<OrderRecord> build() => const <OrderRecord>[];

  void resetForNewAccount() => state = const <OrderRecord>[];

  Future<void> refresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
  }

  OrderRecord? byId(String id) {
    for (final o in state) {
      if (o.idPemesanan == id) return o;
    }
    return null;
  }

  /// `DP_PAID -> ON_SHOOT` dengan Guard Check-in Hari-H kode 6 digit dari Klien (`M05C`).
  void verifyCheckInAndStartShoot({
    required String orderId,
    required String checkinCode,
    DateTime? nowOverride,
    bool enforceSameDay = true,
  }) {
    final order = byId(orderId);
    if (order == null) return;
    final now = nowOverride ?? DateTime.now();
    OrderStateMachine.assertCheckInHariH(
      status: order.status,
      eventDate: order.tanggalAcara,
      now: now,
      inputCode: checkinCode,
      expectedCode: order.kodeCheckin,
      enforceSameDay: enforceSameDay,
    );
    OrderStateMachine.assertTransition(order.status, OrderStatus.onShoot);
    final cleaned = checkinCode.replaceAll(RegExp(r'\s+'), '');
    state = state.map((o) {
      if (o.idPemesanan != orderId) return o;
      return o.copyWith(
        status: OrderStatus.onShoot,
        checkinPada: now,
        riwayatProgres: <OrderProgressEntry>[
          ...o.riwayatProgres.where((e) => e.completed),
          OrderProgressEntry(
            title: 'Check-in Hari-H terverifikasi • Liputan dimulai',
            timestamp: now,
            completed: true,
          ),
          const OrderProgressEntry(
            title: 'Menunggu selesai liputan & mulai editing',
            completed: false,
          ),
        ],
      );
    }).toList();
    unawaited(
      ref.read(apiClientProvider).verifyOrderCheckIn(
            orderId: orderId,
            checkinCode: cleaned,
          ),
    );
  }

  /// `DP_PAID -> ON_SHOOT` (fallback kompatibilitas internal).
  void startShoot(String orderId) {
    final order = byId(orderId);
    if (order == null) return;
    OrderStateMachine.assertTransition(order.status, OrderStatus.onShoot);
    final now = DateTime.now();
    state = state.map((o) {
      if (o.idPemesanan != orderId) return o;
      return o.copyWith(
        status: OrderStatus.onShoot,
        riwayatProgres: <OrderProgressEntry>[
          ...o.riwayatProgres.where((e) => e.completed),
          OrderProgressEntry(
            title: 'Liputan dimulai sesuai durasi & tema',
            timestamp: now,
            completed: true,
          ),
          const OrderProgressEntry(
            title: 'Menunggu selesai liputan & mulai editing',
            completed: false,
          ),
        ],
      );
    }).toList();
    unawaited(
      ref.read(apiClientProvider).updateOrderProgress(orderId, 'ON_SHOOT'),
    );
  }

  /// `ON_SHOOT -> EDITING` (Selesai Liputan & Mulai Editing pada `M05A`).
  void startEditing(String orderId) {
    final order = byId(orderId);
    if (order == null) return;
    OrderStateMachine.assertTransition(order.status, OrderStatus.editing);
    final now = DateTime.now();
    state = state.map((o) {
      if (o.idPemesanan != orderId) return o;
      return o.copyWith(
        status: OrderStatus.editing,
        riwayatProgres: <OrderProgressEntry>[
          ...o.riwayatProgres.where((e) => e.completed),
          OrderProgressEntry(
            title: 'Editing dimulai',
            timestamp: now,
            completed: true,
          ),
          const OrderProgressEntry(
            title: 'Menunggu unggah pratinjau',
            completed: false,
          ),
        ],
      );
    }).toList();
    unawaited(
      ref.read(apiClientProvider).updateOrderProgress(orderId, 'EDITING'),
    );
  }

  /// `DP_PAID -> REASSIGNMENT_PENDING` (`M05B` Lapor Berhalangan Darurat).
  void reportUnavailable({
    required String orderId,
    required EmergencyReasonCategory? category,
    required String chronology,
    required String? evidencePath,
  }) {
    final order = byId(orderId);
    if (order == null) return;
    OrderStateMachine.assertReportUnavailable(
      status: order.status,
      category: category,
      chronology: chronology,
      evidencePath: evidencePath,
    );
    OrderStateMachine.assertTransition(
      order.status,
      OrderStatus.reassignmentPending,
    );
    final now = DateTime.now();
    state = state.map((o) {
      if (o.idPemesanan != orderId) return o;
      return o.copyWith(
        status: OrderStatus.reassignmentPending,
        riwayatProgres: <OrderProgressEntry>[
          ...o.riwayatProgres.where((e) => e.completed),
          OrderProgressEntry(
            title: 'Laporan berhalangan terkirim (${category!.title})',
            timestamp: now,
            completed: true,
          ),
          const OrderProgressEntry(
            title: 'Admin mencarikan mitra pengganti',
            completed: false,
          ),
        ],
      );
    }).toList();
    unawaited(
      ref.read(apiClientProvider).reportOrderUnavailable(
        orderId,
        <String, Object?>{
          'kategori_alasan': category!.wireValue,
          'kronologi': chronology.trim(),
          'url_bukti_darurat': evidencePath,
        },
      ),
    );
  }

  /// `EDITING` atau `DISPUTED` -> `PREVIEW_READY` (`M06` Unggah Hasil Dokumentasi).
  void uploadDeliverables({
    required String orderId,
    required List<String> previewAssets,
    List<Uint8List?> previewBytes = const <Uint8List?>[],
    required String masterArchiveInfo,
    required String notes,
  }) {
    final order = byId(orderId);
    if (order == null) return;
    if (order.status == OrderStatus.disputed) {
      OrderStateMachine.assertRevisionAllowed(order.jumlahRevisi);
    }
    OrderStateMachine.assertTransition(order.status, OrderStatus.previewReady);
    final now = DateTime.now();
    final nextRevision = order.status == OrderStatus.disputed
        ? order.jumlahRevisi + 1
        : order.jumlahRevisi;
    final deliverable = DeliverableRecord(
      idHasil: 'del-${now.millisecondsSinceEpoch}',
      idPemesanan: orderId,
      versi: nextRevision + 1,
      urlPratinjauWatermark: previewAssets,
      previewBytes: previewBytes,
      urlBerkasAsli: masterArchiveInfo.trim(),
      catatanMitra: notes.trim(),
      tanggalUnggah: now,
    );
    state = state.map((o) {
      if (o.idPemesanan != orderId) return o;
      return o.copyWith(
        status: OrderStatus.previewReady,
        jumlahRevisi: nextRevision,
        batasPelunasan: now.add(const Duration(days: 7)),
        deliverable: deliverable,
        riwayatProgres: <OrderProgressEntry>[
          ...o.riwayatProgres.where((e) => e.completed),
          OrderProgressEntry(
            title: nextRevision > 0
                ? 'Revisi ke-$nextRevision & pratinjau ber-watermark diunggah'
                : 'Pratinjau ber-watermark & berkas penuh diunggah',
            timestamp: now,
            completed: true,
          ),
          const OrderProgressEntry(
            title: 'Menunggu pelunasan 70% (batas 7 hari) & konfirmasi klien',
            completed: false,
          ),
        ],
      );
    }).toList();
    unawaited(
      ref.read(apiClientProvider).uploadDeliverables(
        orderId,
        <String, Object?>{
          'versi': deliverable.versi,
          'url_berkas_asli': masterArchiveInfo.trim(),
          'catatan_mitra': notes.trim(),
        },
      ),
    );
  }
}

final ordersProvider = NotifierProvider<OrdersNotifier, List<OrderRecord>>(
  OrdersNotifier.new,
);

// -----------------------------------------------------------------------------
// Catalog Providers: Calendar (M07), Packages (M07B), Portfolio (M07C)
// -----------------------------------------------------------------------------

class CalendarNotifier extends Notifier<List<AvailabilitySlot>> {
  @override
  List<AvailabilitySlot> build() => _buildInitialSlots();

  static List<AvailabilitySlot> _buildInitialSlots() {
    final now = DateTime.now();
    final base = DateTime(now.year, now.month, now.day).add(
      const Duration(days: 1),
    );
    final slots = <AvailabilitySlot>[];
    for (var i = 0; i < 7; i++) {
      final date = base.add(Duration(days: i));
      slots.addAll(_defaultSlotsForDate(date));
    }
    return slots;
  }

  void resetForNewAccount() => state = _buildInitialSlots();

  static List<AvailabilitySlot> _defaultSlotsForDate(DateTime date) {
    final key = '${date.year}-${date.month}-${date.day}';
    return <AvailabilitySlot>[
      AvailabilitySlot(
        idKetersediaan: 'avl-$key-1',
        idPenyedia: MockMitraRepository.mitraProfileId,
        tanggal: date,
        jamMulai: '08:00',
        jamSelesai: '12:00',
        status: AvailabilityStatus.available,
      ),
      AvailabilitySlot(
        idKetersediaan: 'avl-$key-2',
        idPenyedia: MockMitraRepository.mitraProfileId,
        tanggal: date,
        jamMulai: '13:00',
        jamSelesai: '17:00',
        status: AvailabilityStatus.available,
      ),
    ];
  }

  /// Mengembalikan slot untuk tanggal tertentu (otomatis inisialisasi slot default
  /// bila user memilih tanggal di bulan lain).
  void ensureSlotsForDate(DateTime date) {
    final exists = state.any(
      (s) =>
          s.tanggal.year == date.year &&
          s.tanggal.month == date.month &&
          s.tanggal.day == date.day,
    );
    if (!exists) {
      state = <AvailabilitySlot>[...state, ..._defaultSlotsForDate(date)];
    }
  }

  /// Menambah slot jam kustom pada tanggal `>= H-1`.
  void addCustomSlot({
    required DateTime date,
    required String jamMulai,
    required String jamSelesai,
  }) {
    if (jamMulai.compareTo(jamSelesai) >= 0) {
      throw const DomainRuleException(
        statusCode: 400,
        message: 'Jam selesai harus lebih akhir dari jam mulai.',
      );
    }
    final duplicate = state.any(
      (s) =>
          s.tanggal.year == date.year &&
          s.tanggal.month == date.month &&
          s.tanggal.day == date.day &&
          s.jamMulai == jamMulai &&
          s.jamSelesai == jamSelesai,
    );
    if (duplicate) {
      throw const DomainRuleException(
        statusCode: 409,
        message: 'Rentang jam tersebut sudah terdaftar pada tanggal ini.',
      );
    }
    final newSlot = AvailabilitySlot(
      idKetersediaan: 'avl-custom-${DateTime.now().millisecondsSinceEpoch}',
      idPenyedia: MockMitraRepository.mitraProfileId,
      tanggal: DateTime(date.year, date.month, date.day),
      jamMulai: jamMulai,
      jamSelesai: jamSelesai,
      status: AvailabilityStatus.available,
    );
    state = <AvailabilitySlot>[...state, newSlot];
  }

  /// Menghapus slot jam kustom/kosong (ditolak 422 bila `BOOKED` atau `LOCKED`).
  void deleteSlot(String slotId) {
    final target = state.firstWhere((s) => s.idKetersediaan == slotId);
    if (target.status == AvailabilityStatus.booked ||
        target.status == AvailabilityStatus.locked) {
      throw const DomainRuleException(
        statusCode: 422,
        message: 'Slot yang sudah terbooking atau terkunci tidak dapat dihapus.',
      );
    }
    state = state.where((s) => s.idKetersediaan != slotId).toList();
  }

  /// Toggle slot antara `AVAILABLE` dan `OFFLINE`.
  /// Menolak membuka paksa slot `BOOKED` atau `LOCKED` (`PRD.md` US-M03).
  void toggleSlotAvailability(String slotId) {
    final target = state.firstWhere((s) => s.idKetersediaan == slotId);
    if (target.status == AvailabilityStatus.booked) {
      throw const DomainRuleException(
        statusCode: 422,
        message: 'Slot BOOKED tidak dapat dibuka paksa.',
      );
    }
    if (target.status == AvailabilityStatus.locked) {
      throw const DomainRuleException(
        statusCode: 422,
        message: 'Slot sedang terkunci sementara menunggu pembayaran DP klien.',
      );
    }
    final nextStatus = target.status == AvailabilityStatus.available
        ? AvailabilityStatus.offline
        : AvailabilityStatus.available;
    state = state
        .map(
          (s) => s.idKetersediaan == slotId ? s.copyWith(status: nextStatus) : s,
        )
        .toList();
  }

  /// Blokir semua slot `AVAILABLE` pada tanggal tertentu (order offline / libur).
  /// Tidak menyentuh slot `BOOKED` / `LOCKED`.
  void blockRemainingSlotsForDate(DateTime date) {
    ensureSlotsForDate(date);
    state = state.map((s) {
      final sameDay = s.tanggal.year == date.year &&
          s.tanggal.month == date.month &&
          s.tanggal.day == date.day;
      if (sameDay && s.status == AvailabilityStatus.available) {
        return s.copyWith(status: AvailabilityStatus.offline);
      }
      return s;
    }).toList();
  }
}

final calendarProvider =
    NotifierProvider<CalendarNotifier, List<AvailabilitySlot>>(
  CalendarNotifier.new,
);

class PackagesNotifier extends Notifier<List<ServicePackage>> {
  @override
  List<ServicePackage> build() => const <ServicePackage>[];

  void resetForNewAccount() => state = const <ServicePackage>[];

  void upsertPackage(ServicePackage pkg) {
    final exists = state.any((p) => p.idPaket == pkg.idPaket);
    if (exists) {
      state = state.map((p) => p.idPaket == pkg.idPaket ? pkg : p).toList();
    } else {
      state = <ServicePackage>[pkg, ...state];
    }
  }

  void toggleActive(String idPaket) {
    state = state
        .map((p) => p.idPaket == idPaket ? p.copyWith(aktif: !p.aktif) : p)
        .toList();
  }

  void deletePackage(String idPaket) {
    state = state.where((p) => p.idPaket != idPaket).toList();
  }
}

final packagesProvider =
    NotifierProvider<PackagesNotifier, List<ServicePackage>>(
  PackagesNotifier.new,
);

class PortfolioNotifier extends Notifier<List<PortfolioItem>> {
  static const int maxPortfolioItems = 20;

  @override
  List<PortfolioItem> build() => const <PortfolioItem>[];

  void setItems(List<PortfolioItem> items) => state = items;

  void addPortfolio({
    required String judul,
    required String kategoriLabel,
    required String assetPath,
    MediaType jenisMedia = MediaType.photo,
    Uint8List? mediaBytes,
  }) {
    if (state.length >= maxPortfolioItems) {
      throw const DomainRuleException(
        statusCode: 400,
        message: 'Batas maksimal 20 karya portofolio aktif telah tercapai.',
      );
    }
    final newItem = PortfolioItem(
      idPortofolio: 'prt-${DateTime.now().millisecondsSinceEpoch}',
      idPenyedia: MockMitraRepository.mitraProfileId,
      idKategori: 'cat-${kategoriLabel.toLowerCase()}',
      kategoriLabel: kategoriLabel,
      judul: judul.trim(),
      urlMedia: assetPath,
      urlWatermark: assetPath,
      jenisMedia: jenisMedia,
      createdAt: DateTime.now(),
      mediaBytes: mediaBytes,
    );
    state = <PortfolioItem>[newItem, ...state];
  }

  void updatePortfolio({
    required String idPortofolio,
    required String judul,
    required String kategoriLabel,
  }) {
    state = state
        .map(
          (p) => p.idPortofolio == idPortofolio
              ? p.copyWith(judul: judul.trim(), kategoriLabel: kategoriLabel)
              : p,
        )
        .toList();
  }

  void removePortfolio(String idPortofolio) {
    state = state.where((p) => p.idPortofolio != idPortofolio).toList();
  }
}

final portfolioProvider =
    NotifierProvider<PortfolioNotifier, List<PortfolioItem>>(
  PortfolioNotifier.new,
);

// -----------------------------------------------------------------------------
// Wallet & Payout Provider (M08B, M08D)
// -----------------------------------------------------------------------------

class WalletState {
  const WalletState({
    required this.saldoSiapTarik,
    required this.danaTertahan,
    required this.transactions,
    required this.payouts,
    required this.nextPayoutSeq,
  });

  final int saldoSiapTarik;
  final int danaTertahan;
  final List<WalletTransaction> transactions;
  final List<PayoutRecord> payouts;
  final int nextPayoutSeq;

  String get nextPayoutCode =>
      '#PAY-${nextPayoutSeq.toString().padLeft(4, '0')}';

  WalletState copyWith({
    int? saldoSiapTarik,
    int? danaTertahan,
    List<WalletTransaction>? transactions,
    List<PayoutRecord>? payouts,
    int? nextPayoutSeq,
  }) {
    return WalletState(
      saldoSiapTarik: saldoSiapTarik ?? this.saldoSiapTarik,
      danaTertahan: danaTertahan ?? this.danaTertahan,
      transactions: transactions ?? this.transactions,
      payouts: payouts ?? this.payouts,
      nextPayoutSeq: nextPayoutSeq ?? this.nextPayoutSeq,
    );
  }
}

class WalletNotifier extends Notifier<WalletState> {
  @override
  WalletState build() => const WalletState(
        saldoSiapTarik: 0,
        danaTertahan: 0,
        transactions: <WalletTransaction>[],
        payouts: <PayoutRecord>[],
        nextPayoutSeq: 1,
      );

  void resetForNewAccount() {
    state = const WalletState(
      saldoSiapTarik: 0,
      danaTertahan: 0,
      transactions: <WalletTransaction>[],
      payouts: <PayoutRecord>[],
      nextPayoutSeq: 1,
    );
  }

  Future<void> refresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
  }

  static const int minPayoutAmount = 50000;

  PayoutRecord submitPayout({
    required int amount,
    required MitraProfile profile,
  }) {
    if (amount <= 0) {
      throw const DomainRuleException(
        statusCode: 400,
        message: 'Nominal pencairan harus lebih dari Rp0.',
      );
    }
    if (amount < minPayoutAmount && amount < state.saldoSiapTarik) {
      throw DomainRuleException(
        statusCode: 400,
        message:
            'Nominal pencairan minimal ${AppFormatters.rupiah(minPayoutAmount)}.',
      );
    }
    if (amount > state.saldoSiapTarik) {
      throw DomainRuleException(
        statusCode: 400,
        message:
            'Nominal melebihi Saldo Siap Tarik (${AppFormatters.rupiah(state.saldoSiapTarik)}).',
      );
    }

    final code = state.nextPayoutCode;
    final now = DateTime.now();
    final record = PayoutRecord(
      idPayout: 'pay-${state.nextPayoutSeq}',
      kodePayout: code,
      idPenyedia: profile.idPenyedia,
      jumlah: amount,
      namaBank: profile.namaBank,
      noRekening: profile.noRekening,
      status: PayoutStatus.pending,
      tanggalPengajuan: now,
    );

    final tx = WalletTransaction(
      id: 'wtx-${now.millisecondsSinceEpoch}',
      judul: 'Pencairan • $code',
      subjudul: '${profile.maskedRekening} • Biaya Rp0',
      badgeLabel: 'Diproses',
      nominal: -amount,
      kind: WalletTransactionKind.payout,
      tanggal: now,
    );

    state = state.copyWith(
      saldoSiapTarik: state.saldoSiapTarik - amount,
      transactions: <WalletTransaction>[tx, ...state.transactions],
      payouts: <PayoutRecord>[record, ...state.payouts],
      nextPayoutSeq: state.nextPayoutSeq + 1,
    );
    unawaited(
      ref.read(apiClientProvider).requestPayout(<String, Object?>{
        'kode_payout': code,
        'jumlah': amount,
        'nama_bank': profile.namaBank,
      }),
    );

    return record;
  }
}

final walletProvider = NotifierProvider<WalletNotifier, WalletState>(
  WalletNotifier.new,
);

// -----------------------------------------------------------------------------
// Feedbacks (Ulasan & Keluhan Terpadu M08C)
// -----------------------------------------------------------------------------

class FeedbacksNotifier extends Notifier<List<OrderFeedback>> {
  @override
  List<OrderFeedback> build() => const <OrderFeedback>[];

  void resetForNewAccount() => state = const <OrderFeedback>[];

  void replyComplaint({required String idFeedback, required String reply}) {
    state = state.map((f) {
      if (f.idFeedback != idFeedback) return f;
      return f.copyWith(
        balasanMitra: reply.trim(),
        status: FeedbackStatus.resolvedMitra,
      );
    }).toList();
  }
}

final feedbacksProvider =
    NotifierProvider<FeedbacksNotifier, List<OrderFeedback>>(
  FeedbacksNotifier.new,
);

// -----------------------------------------------------------------------------
// Chat Provider (M09)
// -----------------------------------------------------------------------------

class ChatNotifier extends Notifier<Map<String, List<ChatMessage>>> {
  @override
  Map<String, List<ChatMessage>> build() => const <String, List<ChatMessage>>{};

  void resetForNewAccount() => state = const <String, List<ChatMessage>>{};

  void sendMessage({
    required String orderId,
    required String recipientId,
    required String text,
    Uint8List? imageBytes,
    String? imageName,
  }) {
    final trimmed = text.trim();
    if (trimmed.isEmpty && imageBytes == null) return;
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    final msg = ChatMessage(
      idPesan: 'msg-${now.millisecondsSinceEpoch}',
      idPemesanan: orderId,
      pengirimId: MockMitraRepository.mitraUserId,
      penerimaId: recipientId,
      isFromMitra: true,
      isiPesan: trimmed.isEmpty ? 'Foto referensi terlampir' : trimmed,
      dibaca: false,
      waktuWib: '$hh:$mm WIB • Terkirim',
      createdAt: now,
      imageBytes: imageBytes,
      imageName: imageName,
    );
    final current = state[orderId] ?? const <ChatMessage>[];
    state = <String, List<ChatMessage>>{
      ...state,
      orderId: <ChatMessage>[...current, msg],
    };
  }

  void markThreadRead(String orderId) {
    final current = state[orderId];
    if (current == null) return;
    final hasUnread = current.any((m) => !m.isFromMitra && !m.dibaca);
    if (!hasUnread) return;
    state = <String, List<ChatMessage>>{
      ...state,
      orderId: current
          .map(
            (m) => (!m.isFromMitra && !m.dibaca) ? m.copyWith(dibaca: true) : m,
          )
          .toList(),
    };
  }
}

final chatProvider =
    NotifierProvider<ChatNotifier, Map<String, List<ChatMessage>>>(
  ChatNotifier.new,
);

final unreadChatsCountProvider = Provider<int>((ref) {
  final threads = ref.watch(chatProvider);
  var total = 0;
  for (final msgs in threads.values) {
    total += msgs.where((m) => !m.isFromMitra && !m.dibaca).length;
  }
  return total;
});

// -----------------------------------------------------------------------------
// Notifications Provider (M12)
// -----------------------------------------------------------------------------

class NotificationsNotifier extends Notifier<List<NotificationItem>> {
  @override
  List<NotificationItem> build() => const <NotificationItem>[];

  void resetForNewAccount() {
    state = <NotificationItem>[
      NotificationItem(
        idNotifikasi: 'ntf-welcome',
        idPengguna: MockMitraRepository.mitraUserId,
        kategori: NotificationCategory.booking,
        judul: 'Akun Mitra Anda Disetujui',
        pesan:
            'Tambahkan paket layanan dan atur slot kalender agar klien dapat memesan jasa Anda.',
        tautan: '/katalog?tab=paket',
        sudahDibaca: false,
        waktuSingkat: 'Baru saja',
        tanggal: DateTime.now(),
      ),
    ];
  }

  Future<void> refresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
  }

  void markRead(String id) {
    state = state
        .map((n) => n.idNotifikasi == id ? n.copyWith(sudahDibaca: true) : n)
        .toList();
  }

  void markAllRead() {
    state = state.map((n) => n.copyWith(sudahDibaca: true)).toList();
  }
}

final notificationsProvider =
    NotifierProvider<NotificationsNotifier, List<NotificationItem>>(
  NotificationsNotifier.new,
);

// -----------------------------------------------------------------------------
// Active Devices & Sessions Provider (`M14` Keamanan & Privasi UU PDP)
// -----------------------------------------------------------------------------

class ActiveDevicesNotifier extends Notifier<List<ActiveDeviceSession>> {
  @override
  List<ActiveDeviceSession> build() => const <ActiveDeviceSession>[
        ActiveDeviceSession(
          id: 'dev-current',
          deviceName: 'Perangkat Mobile Mitra Ini',
          platform: 'Android / iOS • FCM Aktif',
          location: 'Indonesia',
          lastActiveLabel: 'Aktif sekarang',
          isCurrentDevice: true,
        ),
      ];

  void revokeDevice(String deviceId) {
    state = state
        .where((d) => d.id != deviceId || d.isCurrentDevice)
        .toList();
    unawaited(ref.read(apiClientProvider).revokeDevice(deviceId));
  }
}

final activeDevicesProvider =
    NotifierProvider<ActiveDevicesNotifier, List<ActiveDeviceSession>>(
  ActiveDevicesNotifier.new,
);
