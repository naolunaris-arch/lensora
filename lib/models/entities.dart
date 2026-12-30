import 'dart:typed_data';

import 'package:lensora/models/enums.dart';

/// Seluruh model entitas immutable sesuai 15 tabel di `PRD.md` Bagian 6.
/// Seluruh nominal uang menggunakan `int` Rupiah (dilarang `double`).

/// 1. `PENGGUNA` (`users`)
class UserAccount {
  const UserAccount({
    required this.idPengguna,
    required this.nama,
    required this.email,
    required this.noHp,
    required this.peran,
    required this.statusAktif,
    required this.createdAt,
  });

  final String idPengguna;
  final String nama;
  final String email;
  final String noHp;
  final UserRole peran;
  final bool statusAktif;
  final DateTime createdAt;

  UserAccount copyWith({
    String? nama,
    String? email,
    String? noHp,
    bool? statusAktif,
  }) {
    return UserAccount(
      idPengguna: idPengguna,
      nama: nama ?? this.nama,
      email: email ?? this.email,
      noHp: noHp ?? this.noHp,
      peran: peran,
      statusAktif: statusAktif ?? this.statusAktif,
      createdAt: createdAt,
    );
  }
}

/// Elemen `daftar_peralatan` (JSONB pada `PROFIL_PENYEDIA`) — Layar `M11`
class GearItem {
  const GearItem({
    required this.id,
    required this.nama,
    required this.kategori,
    required this.spesifikasi,
    required this.aktif,
  });

  final String id;
  final String nama;
  final GearCategory kategori;
  final String spesifikasi;
  final bool aktif;

  GearItem copyWith({
    String? nama,
    GearCategory? kategori,
    String? spesifikasi,
    bool? aktif,
  }) {
    return GearItem(
      id: id,
      nama: nama ?? this.nama,
      kategori: kategori ?? this.kategori,
      spesifikasi: spesifikasi ?? this.spesifikasi,
      aktif: aktif ?? this.aktif,
    );
  }
}

/// Permintaan perubahan rekening bank pasca-KYC yang menunggu OTP & approval Admin (`M08E` / `M14`).
class PendingBankChange {
  const PendingBankChange({
    required this.namaBank,
    required this.noRekening,
    required this.atasNamaRekening,
    required this.otpVerified,
    required this.requestedAt,
  });

  final String namaBank;
  final String noRekening;
  final String atasNamaRekening;
  final bool otpVerified;
  final DateTime requestedAt;

  String get maskedRekening {
    final cleaned = noRekening.replaceAll(' ', '');
    if (cleaned.length <= 4) return '$namaBank $cleaned';
    return '$namaBank •••• ${cleaned.substring(cleaned.length - 4)}';
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'nama_bank': namaBank,
        'no_rekening': noRekening,
        'atas_nama_rekening': atasNamaRekening,
        'otp_verified': otpVerified,
        'requested_at': requestedAt.toIso8601String(),
      };

  static PendingBankChange? fromJson(Map<String, dynamic>? map) {
    if (map == null) return null;
    final bank = map['nama_bank'] as String? ?? '';
    final rek = map['no_rekening'] as String? ?? '';
    if (bank.isEmpty || rek.isEmpty) return null;
    return PendingBankChange(
      namaBank: bank,
      noRekening: rek,
      atasNamaRekening: map['atas_nama_rekening'] as String? ?? '',
      otpVerified: map['otp_verified'] as bool? ?? false,
      requestedAt: DateTime.tryParse(map['requested_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

/// Perangkat & sesi login aktif untuk push notification FCM & manajemen sesi (`M14`).
class ActiveDeviceSession {
  const ActiveDeviceSession({
    required this.id,
    required this.deviceName,
    required this.platform,
    required this.location,
    required this.lastActiveLabel,
    required this.isCurrentDevice,
  });

  final String id;
  final String deviceName;
  final String platform;
  final String location;
  final String lastActiveLabel;
  final bool isCurrentDevice;

  factory ActiveDeviceSession.fromJson(Map<String, dynamic> map) {
    return ActiveDeviceSession(
      id: '${map['id'] ?? map['id_token'] ?? ''}',
      deviceName: map['device_name'] as String? ?? 'Perangkat Mobile',
      platform: map['platform'] as String? ?? 'Android',
      location: map['location'] as String? ?? 'Indonesia',
      lastActiveLabel: map['last_active_label'] as String? ?? 'Aktif baru saja',
      isCurrentDevice: map['is_current'] as bool? ?? false,
    );
  }
}

/// 2. `PROFIL_PENYEDIA` (`mitra_profiles`)
class MitraProfile {
  const MitraProfile({
    required this.idPenyedia,
    required this.idPengguna,
    required this.slug,
    required this.namaUsaha,
    required this.jenisLayanan,
    required this.deskripsi,
    required this.kota,
    required this.alamat,
    this.radiusLayananKm = 25,
    this.avatarUrl,
    this.avatarAsset,
    this.avatarBytes,
    required this.daftarPeralatan,
    required this.peralatanUtamaRingkas,
    this.urlKtp,
    this.ktpFileInfo,
    this.ktpBytes,
    this.urlSwafotoKtp,
    this.swafotoFileInfo,
    this.fotoDiriBytes,
    this.urlBukuTabungan,
    this.bukuTabunganFileInfo,
    this.urlNpwpNib,
    this.npwpFileInfo,
    required this.namaBank,
    required this.noRekening,
    required this.atasNamaRekening,
    this.pendingBankChange,
    required this.statusVerifikasi,
    this.catatanVerifikasi,
    required this.setujuKetentuan,
    required this.versiKetentuan,
    this.tanggalSetujuKetentuan,
    required this.jumlahPelanggaran,
    required this.statusSanksi,
    this.alasanBanding,
    required this.statusBanding,
    required this.ratingRata2,
    required this.totalUlasan,
  });

  final String idPenyedia;
  final String idPengguna;
  final String slug;
  final String namaUsaha;
  final ServiceType jenisLayanan;
  final String deskripsi;
  final String kota;
  final String alamat;
  final int radiusLayananKm;
  final String? avatarUrl;
  final String? avatarAsset;
  final Uint8List? avatarBytes;
  final List<GearItem> daftarPeralatan;
  final String peralatanUtamaRingkas;

  // 3 berkas privat KYC (maks 5 MB)
  final String? urlKtp;
  final String? ktpFileInfo;
  final Uint8List? ktpBytes;
  final String? urlSwafotoKtp;
  final String? swafotoFileInfo;
  final Uint8List? fotoDiriBytes;
  final String? urlBukuTabungan;
  final String? bukuTabunganFileInfo;
  final String? urlNpwpNib;
  final String? npwpFileInfo;

  final String namaBank;
  final String noRekening;
  final String atasNamaRekening;
  final PendingBankChange? pendingBankChange;

  final VerificationStatus statusVerifikasi;
  final String? catatanVerifikasi;
  final bool setujuKetentuan;
  final String versiKetentuan;
  final DateTime? tanggalSetujuKetentuan;

  final int jumlahPelanggaran;
  final SanctionStatus statusSanksi;
  final String? alasanBanding;
  final AppealStatus statusBanding;
  final double ratingRata2;
  final int totalUlasan;

  String get maskedRekening {
    final cleaned = noRekening.replaceAll(' ', '');
    if (cleaned.length <= 4) return '$namaBank $cleaned';
    return '$namaBank ****${cleaned.substring(cleaned.length - 4)}';
  }

  MitraProfile copyWith({
    String? namaUsaha,
    ServiceType? jenisLayanan,
    String? deskripsi,
    String? kota,
    String? alamat,
    int? radiusLayananKm,
    String? avatarUrl,
    String? avatarAsset,
    Uint8List? avatarBytes,
    bool clearAvatar = false,
    List<GearItem>? daftarPeralatan,
    String? peralatanUtamaRingkas,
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
    bool clearKycDocs = false,
    bool clearNpwp = false,
    String? namaBank,
    String? noRekening,
    String? atasNamaRekening,
    PendingBankChange? pendingBankChange,
    bool clearPendingBankChange = false,
    VerificationStatus? statusVerifikasi,
    String? catatanVerifikasi,
    bool? setujuKetentuan,
    DateTime? tanggalSetujuKetentuan,
    int? jumlahPelanggaran,
    SanctionStatus? statusSanksi,
    String? alasanBanding,
    AppealStatus? statusBanding,
    double? ratingRata2,
    int? totalUlasan,
  }) {
    return MitraProfile(
      idPenyedia: idPenyedia,
      idPengguna: idPengguna,
      slug: slug,
      namaUsaha: namaUsaha ?? this.namaUsaha,
      jenisLayanan: jenisLayanan ?? this.jenisLayanan,
      deskripsi: deskripsi ?? this.deskripsi,
      kota: kota ?? this.kota,
      alamat: alamat ?? this.alamat,
      radiusLayananKm: radiusLayananKm ?? this.radiusLayananKm,
      avatarUrl: clearAvatar ? avatarUrl : (avatarUrl ?? this.avatarUrl),
      avatarAsset: clearAvatar ? avatarAsset : (avatarAsset ?? this.avatarAsset),
      avatarBytes: clearAvatar ? avatarBytes : (avatarBytes ?? this.avatarBytes),
      daftarPeralatan: daftarPeralatan ?? this.daftarPeralatan,
      peralatanUtamaRingkas:
          peralatanUtamaRingkas ?? this.peralatanUtamaRingkas,
      urlKtp: clearKycDocs ? urlKtp : (urlKtp ?? this.urlKtp),
      ktpFileInfo: clearKycDocs ? ktpFileInfo : (ktpFileInfo ?? this.ktpFileInfo),
      ktpBytes: clearKycDocs ? ktpBytes : (ktpBytes ?? this.ktpBytes),
      urlSwafotoKtp:
          clearKycDocs ? urlSwafotoKtp : (urlSwafotoKtp ?? this.urlSwafotoKtp),
      swafotoFileInfo: clearKycDocs
          ? swafotoFileInfo
          : (swafotoFileInfo ?? this.swafotoFileInfo),
      fotoDiriBytes:
          clearKycDocs ? fotoDiriBytes : (fotoDiriBytes ?? this.fotoDiriBytes),
      urlBukuTabungan: clearKycDocs
          ? urlBukuTabungan
          : (urlBukuTabungan ?? this.urlBukuTabungan),
      bukuTabunganFileInfo: clearKycDocs
          ? bukuTabunganFileInfo
          : (bukuTabunganFileInfo ?? this.bukuTabunganFileInfo),
      urlNpwpNib:
          (clearKycDocs || clearNpwp) ? urlNpwpNib : (urlNpwpNib ?? this.urlNpwpNib),
      npwpFileInfo: (clearKycDocs || clearNpwp)
          ? npwpFileInfo
          : (npwpFileInfo ?? this.npwpFileInfo),
      namaBank: namaBank ?? this.namaBank,
      noRekening: noRekening ?? this.noRekening,
      atasNamaRekening: atasNamaRekening ?? this.atasNamaRekening,
      pendingBankChange: clearPendingBankChange
          ? null
          : (pendingBankChange ?? this.pendingBankChange),
      statusVerifikasi: statusVerifikasi ?? this.statusVerifikasi,
      catatanVerifikasi: catatanVerifikasi ?? this.catatanVerifikasi,
      setujuKetentuan: setujuKetentuan ?? this.setujuKetentuan,
      versiKetentuan: versiKetentuan,
      tanggalSetujuKetentuan:
          tanggalSetujuKetentuan ?? this.tanggalSetujuKetentuan,
      jumlahPelanggaran: jumlahPelanggaran ?? this.jumlahPelanggaran,
      statusSanksi: statusSanksi ?? this.statusSanksi,
      alasanBanding: alasanBanding ?? this.alasanBanding,
      statusBanding: statusBanding ?? this.statusBanding,
      ratingRata2: ratingRata2 ?? this.ratingRata2,
      totalUlasan: totalUlasan ?? this.totalUlasan,
    );
  }
}

/// 3. `KATEGORI` (`categories`)
class CategoryItem {
  const CategoryItem({
    required this.idKategori,
    required this.namaKategori,
    required this.slug,
    required this.deskripsi,
    required this.aktif,
  });

  final String idKategori;
  final String namaKategori;
  final String slug;
  final String deskripsi;
  final bool aktif;
}

/// 4. `PORTOFOLIO` (`portfolios`)
class PortfolioItem {
  const PortfolioItem({
    required this.idPortofolio,
    required this.idPenyedia,
    required this.idKategori,
    required this.kategoriLabel,
    required this.judul,
    required this.urlMedia,
    required this.urlWatermark,
    required this.jenisMedia,
    required this.createdAt,
    this.mediaBytes,
  });

  final String idPortofolio;
  final String idPenyedia;
  final String idKategori;
  final String kategoriLabel;
  final String judul;
  final String urlMedia;
  final String urlWatermark;
  final MediaType jenisMedia;
  final DateTime createdAt;
  final Uint8List? mediaBytes;

  PortfolioItem copyWith({
    String? judul,
    String? kategoriLabel,
  }) {
    return PortfolioItem(
      idPortofolio: idPortofolio,
      idPenyedia: idPenyedia,
      idKategori: kategoriLabel != null
          ? 'cat-${kategoriLabel.toLowerCase()}'
          : idKategori,
      kategoriLabel: kategoriLabel ?? this.kategoriLabel,
      judul: judul ?? this.judul,
      urlMedia: urlMedia,
      urlWatermark: urlWatermark,
      jenisMedia: jenisMedia,
      createdAt: createdAt,
      mediaBytes: mediaBytes,
    );
  }
}

/// 5. `PAKET_LAYANAN` (`service_packages`)
class ServicePackage {
  const ServicePackage({
    required this.idPaket,
    required this.idPenyedia,
    required this.idKategori,
    required this.namaPaket,
    required this.jenisJasa,
    required this.durasiJam,
    required this.estimasiSelesaiHari,
    required this.harga,
    required this.biayaTransport,
    this.persenDp = 30,
    required this.deskripsi,
    required this.aktif,
  });

  final String idPaket;
  final String idPenyedia;
  final String idKategori;
  final String namaPaket;
  final ServiceType jenisJasa;
  final int durasiJam;
  final int estimasiSelesaiHari;

  /// Harga paket dalam `int` Rupiah.
  final int harga;

  /// Biaya transport dalam `int` Rupiah (`0` = Gratis).
  final int biayaTransport;
  final int persenDp;
  final String deskripsi;
  final bool aktif;

  String get jenisJasaDisplay => switch (jenisJasa) {
        ServiceType.foto => 'Fotografi',
        ServiceType.video => 'Videografi',
        ServiceType.keduanya => 'Foto & Video',
      };

  ServicePackage copyWith({
    String? namaPaket,
    ServiceType? jenisJasa,
    int? durasiJam,
    int? estimasiSelesaiHari,
    int? harga,
    int? biayaTransport,
    String? deskripsi,
    bool? aktif,
  }) {
    return ServicePackage(
      idPaket: idPaket,
      idPenyedia: idPenyedia,
      idKategori: idKategori,
      namaPaket: namaPaket ?? this.namaPaket,
      jenisJasa: jenisJasa ?? this.jenisJasa,
      durasiJam: durasiJam ?? this.durasiJam,
      estimasiSelesaiHari: estimasiSelesaiHari ?? this.estimasiSelesaiHari,
      harga: harga ?? this.harga,
      biayaTransport: biayaTransport ?? this.biayaTransport,
      persenDp: persenDp,
      deskripsi: deskripsi ?? this.deskripsi,
      aktif: aktif ?? this.aktif,
    );
  }
}

/// 6. `KETERSEDIAAN` (`availabilities`)
class AvailabilitySlot {
  const AvailabilitySlot({
    required this.idKetersediaan,
    required this.idPenyedia,
    required this.tanggal,
    required this.jamMulai,
    required this.jamSelesai,
    required this.status,
    this.idPemesanan,
    this.dikunciSampai,
  });

  final String idKetersediaan;
  final String idPenyedia;
  final DateTime tanggal;
  final String jamMulai;
  final String jamSelesai;
  final AvailabilityStatus status;
  final String? idPemesanan;
  final DateTime? dikunciSampai;

  String get rentangJam => '$jamMulai - $jamSelesai WIB';

  AvailabilitySlot copyWith({
    AvailabilityStatus? status,
    String? idPemesanan,
  }) {
    return AvailabilitySlot(
      idKetersediaan: idKetersediaan,
      idPenyedia: idPenyedia,
      tanggal: tanggal,
      jamMulai: jamMulai,
      jamSelesai: jamSelesai,
      status: status ?? this.status,
      idPemesanan: idPemesanan ?? this.idPemesanan,
      dikunciSampai: dikunciSampai,
    );
  }
}

/// Riwayat progres ber-timestamp pada layar `M05A`.
class OrderProgressEntry {
  const OrderProgressEntry({
    required this.title,
    this.timestamp,
    required this.completed,
  });

  final String title;
  final DateTime? timestamp;
  final bool completed;
}

/// 7. `PEMESANAN` (`orders`)
class OrderRecord {
  const OrderRecord({
    required this.idPemesanan,
    required this.kodePesanan,
    required this.idPelanggan,
    required this.namaPelanggan,
    required this.avatarPelanggan,
    required this.idPenyedia,
    required this.idPaket,
    required this.namaPaket,
    required this.idKetersediaan,
    required this.tanggalAcara,
    required this.jamMulai,
    required this.jamSelesai,
    required this.durasiJam,
    required this.estimasiSelesaiHari,
    required this.lokasi,
    required this.requestTemaJudul,
    required this.requestTemaCatatan,
    this.referensiTemaUrl,
    required this.totalHarga,
    required this.nominalDp,
    required this.sisaPelunasan,
    required this.komisiPlatform,
    required this.status,
    required this.batasBayarDp,
    this.tenggatPengiriman,
    this.sisaHariTenggat,
    this.kodeCheckin,
    this.checkinPada,
    this.batasPelunasan,
    this.autoCompletePada,
    this.jumlahRevisi = 0,
    this.snapshotPersenKomisi = 5,
    required this.riwayatProgres,
    this.deliverable,
  });

  final String idPemesanan;
  final String kodePesanan;
  final String idPelanggan;
  final String namaPelanggan;
  final String avatarPelanggan;
  final String idPenyedia;
  final String idPaket;
  final String namaPaket;
  final String idKetersediaan;
  final DateTime tanggalAcara;
  final String jamMulai;
  final String jamSelesai;
  final int durasiJam;
  final int estimasiSelesaiHari;
  final String lokasi;
  final String requestTemaJudul;
  final String requestTemaCatatan;
  final String? referensiTemaUrl;

  /// Semua nominal uang dalam `int` Rupiah.
  final int totalHarga;
  final int nominalDp;
  final int sisaPelunasan;
  final int komisiPlatform;

  final OrderStatus status;
  final DateTime batasBayarDp;
  final DateTime? tenggatPengiriman;
  final int? sisaHariTenggat;
  final String? kodeCheckin;
  final DateTime? checkinPada;
  final DateTime? batasPelunasan;
  final DateTime? autoCompletePada;
  final int jumlahRevisi;
  final int snapshotPersenKomisi;
  final List<OrderProgressEntry> riwayatProgres;
  final DeliverableRecord? deliverable;

  /// Estimasi dana bersih setelah potongan komisi platform 5% (int Rupiah).
  int get estimasiBersih => totalHarga - komisiPlatform;

  String get rentangWaktuWib => '$jamMulai-$jamSelesai WIB';

  OrderRecord copyWith({
    OrderStatus? status,
    List<OrderProgressEntry>? riwayatProgres,
    DeliverableRecord? deliverable,
    DateTime? tenggatPengiriman,
    int? sisaHariTenggat,
    DateTime? checkinPada,
    DateTime? batasPelunasan,
    DateTime? autoCompletePada,
    int? jumlahRevisi,
  }) {
    return OrderRecord(
      idPemesanan: idPemesanan,
      kodePesanan: kodePesanan,
      idPelanggan: idPelanggan,
      namaPelanggan: namaPelanggan,
      avatarPelanggan: avatarPelanggan,
      idPenyedia: idPenyedia,
      idPaket: idPaket,
      namaPaket: namaPaket,
      idKetersediaan: idKetersediaan,
      tanggalAcara: tanggalAcara,
      jamMulai: jamMulai,
      jamSelesai: jamSelesai,
      durasiJam: durasiJam,
      estimasiSelesaiHari: estimasiSelesaiHari,
      lokasi: lokasi,
      requestTemaJudul: requestTemaJudul,
      requestTemaCatatan: requestTemaCatatan,
      referensiTemaUrl: referensiTemaUrl,
      totalHarga: totalHarga,
      nominalDp: nominalDp,
      sisaPelunasan: sisaPelunasan,
      komisiPlatform: komisiPlatform,
      status: status ?? this.status,
      batasBayarDp: batasBayarDp,
      tenggatPengiriman: tenggatPengiriman ?? this.tenggatPengiriman,
      sisaHariTenggat: sisaHariTenggat ?? this.sisaHariTenggat,
      kodeCheckin: kodeCheckin,
      checkinPada: checkinPada ?? this.checkinPada,
      batasPelunasan: batasPelunasan ?? this.batasPelunasan,
      autoCompletePada: autoCompletePada ?? this.autoCompletePada,
      jumlahRevisi: jumlahRevisi ?? this.jumlahRevisi,
      snapshotPersenKomisi: snapshotPersenKomisi,
      riwayatProgres: riwayatProgres ?? this.riwayatProgres,
      deliverable: deliverable ?? this.deliverable,
    );
  }

  factory OrderRecord.fromJson(Map<String, dynamic> map) {
    final total = (map['total_harga'] as num?)?.toInt() ?? 0;
    final komisi = (map['komisi_platform'] as num?)?.toInt() ??
        ((total * ((map['snapshot_persen_komisi'] as num?)?.toInt() ?? 5)) ~/
            100);
    final dp = (map['nominal_dp'] as num?)?.toInt() ?? ((total * 30) ~/ 100);
    return OrderRecord(
      idPemesanan: '${map['id_pemesanan'] ?? map['id'] ?? ''}',
      kodePesanan: map['kode_pesanan'] as String? ?? '#LNS-000000',
      idPelanggan: '${map['id_pelanggan'] ?? ''}',
      namaPelanggan: map['nama_pelanggan'] as String? ?? 'Klien Lensora',
      avatarPelanggan: map['avatar_pelanggan'] as String? ?? '',
      idPenyedia: '${map['id_penyedia'] ?? ''}',
      idPaket: '${map['id_paket'] ?? ''}',
      namaPaket: (map['snapshot_nama_paket'] as String?) ??
          (map['nama_paket'] as String?) ??
          'Paket Layanan',
      idKetersediaan: '${map['id_ketersediaan'] ?? ''}',
      tanggalAcara:
          DateTime.tryParse(map['tanggal_acara'] as String? ?? '') ??
              DateTime.now(),
      jamMulai: map['jam_mulai'] as String? ?? '09:00',
      jamSelesai: map['jam_selesai'] as String? ?? '13:00',
      durasiJam: (map['durasi_jam'] as num?)?.toInt() ?? 4,
      estimasiSelesaiHari:
          (map['snapshot_estimasi_selesai_hari'] as num?)?.toInt() ??
              (map['estimasi_selesai_hari'] as num?)?.toInt() ??
              5,
      lokasi: map['lokasi'] as String? ?? '',
      requestTemaJudul: map['request_tema_judul'] as String? ??
          (map['request_tema'] as String? ?? 'Custom'),
      requestTemaCatatan: map['request_tema'] as String? ?? '',
      referensiTemaUrl: map['referensi_tema_url'] as String?,
      totalHarga: total,
      nominalDp: dp,
      sisaPelunasan:
          (map['sisa_pelunasan'] as num?)?.toInt() ?? (total - dp),
      komisiPlatform: komisi,
      status: OrderStatus.fromWire(map['status'] as String?),
      batasBayarDp:
          DateTime.tryParse(map['batas_bayar_dp'] as String? ?? '') ??
              DateTime.now(),
      tenggatPengiriman:
          DateTime.tryParse(map['tenggat_pengiriman'] as String? ?? ''),
      kodeCheckin: map['kode_checkin'] as String?,
      checkinPada: DateTime.tryParse(map['checkin_pada'] as String? ?? ''),
      batasPelunasan:
          DateTime.tryParse(map['batas_pelunasan'] as String? ?? ''),
      autoCompletePada:
          DateTime.tryParse(map['auto_complete_pada'] as String? ?? ''),
      jumlahRevisi: (map['jumlah_revisi'] as num?)?.toInt() ?? 0,
      snapshotPersenKomisi:
          (map['snapshot_persen_komisi'] as num?)?.toInt() ?? 5,
      riwayatProgres: const <OrderProgressEntry>[],
    );
  }
}

/// 8. `PENGALIHAN_PENYEDIA` (`order_reassignments`)
class OrderReassignment {
  const OrderReassignment({
    required this.idPengalihan,
    required this.idPemesanan,
    required this.idPenyediaLama,
    this.idPenyediaBaru,
    this.idAdmin,
    required this.kategoriAlasan,
    required this.alasanBerhalangan,
    required this.urlBuktiDarurat,
    required this.statusPersetujuan,
    required this.tanggalPengalihan,
  });

  final String idPengalihan;
  final String idPemesanan;
  final String idPenyediaLama;
  final String? idPenyediaBaru;
  final String? idAdmin;
  final EmergencyReasonCategory kategoriAlasan;
  final String alasanBerhalangan;
  final String urlBuktiDarurat;
  final ReassignmentApprovalStatus statusPersetujuan;
  final DateTime tanggalPengalihan;
}

/// 9. `PEMBAYARAN` (`payments`)
class PaymentRecord {
  const PaymentRecord({
    required this.idPembayaran,
    required this.idPemesanan,
    required this.tipe,
    required this.jumlah,
    required this.metode,
    required this.referensiGateway,
    required this.status,
    required this.statusPenahananDana,
    required this.tanggalPembayaran,
  });

  final String idPembayaran;
  final String idPemesanan;
  final PaymentType tipe;
  final int jumlah;
  final String metode;
  final String referensiGateway;
  final PaymentStatus status;
  final FundHoldStatus statusPenahananDana;
  final DateTime tanggalPembayaran;
}

/// 10. `REFUND` (`refunds`)
class RefundRecord {
  const RefundRecord({
    required this.idRefund,
    required this.idPembayaran,
    required this.idPemesanan,
    this.idAdmin,
    required this.alasanPembatalan,
    required this.persentaseRefund,
    required this.jumlahRefund,
    required this.metodeRefund,
    required this.referensiGateway,
    required this.statusRefund,
    required this.tanggalPengajuan,
    this.tanggalSelesai,
  });

  final String idRefund;
  final String idPembayaran;
  final String idPemesanan;
  final String? idAdmin;
  final String alasanPembatalan;
  final int persentaseRefund;
  final int jumlahRefund;
  final String metodeRefund;
  final String referensiGateway;
  final RefundStatus statusRefund;
  final DateTime tanggalPengajuan;
  final DateTime? tanggalSelesai;
}

/// 11. `HASIL_DOKUMENTASI` (`deliverables`)
class DeliverableRecord {
  const DeliverableRecord({
    required this.idHasil,
    required this.idPemesanan,
    this.versi = 1,
    required this.urlPratinjauWatermark,
    this.previewBytes = const <Uint8List?>[],
    required this.urlBerkasAsli,
    this.ukuranBytes,
    this.checksumSha256,
    required this.catatanMitra,
    required this.tanggalUnggah,
    this.dikonfirmasiPada,
  });

  final String idHasil;
  final String idPemesanan;
  final int versi;
  final List<String> urlPratinjauWatermark;
  final List<Uint8List?> previewBytes;
  final String urlBerkasAsli;
  final int? ukuranBytes;
  final String? checksumSha256;
  final String catatanMitra;
  final DateTime tanggalUnggah;
  final DateTime? dikonfirmasiPada;
}

/// 12. `ULASAN_KELUHAN` (`order_feedbacks`)
class OrderFeedback {
  const OrderFeedback({
    required this.idFeedback,
    required this.idPemesanan,
    required this.kodePesanan,
    required this.idPelanggan,
    required this.namaPelanggan,
    required this.namaPaket,
    required this.idPenyedia,
    required this.jenis,
    this.penilaian,
    required this.isiPesan,
    this.urlBukti,
    required this.status,
    this.catatanAdmin,
    this.balasanMitra,
    required this.createdAt,
  });

  final String idFeedback;
  final String idPemesanan;
  final String kodePesanan;
  final String idPelanggan;
  final String namaPelanggan;
  final String namaPaket;
  final String idPenyedia;
  final FeedbackType jenis;
  final double? penilaian;
  final String isiPesan;
  final String? urlBukti;
  final FeedbackStatus status;
  final String? catatanAdmin;
  final String? balasanMitra;
  final DateTime createdAt;

  OrderFeedback copyWith({
    FeedbackStatus? status,
    String? balasanMitra,
  }) {
    return OrderFeedback(
      idFeedback: idFeedback,
      idPemesanan: idPemesanan,
      kodePesanan: kodePesanan,
      idPelanggan: idPelanggan,
      namaPelanggan: namaPelanggan,
      namaPaket: namaPaket,
      idPenyedia: idPenyedia,
      jenis: jenis,
      penilaian: penilaian,
      isiPesan: isiPesan,
      urlBukti: urlBukti,
      status: status ?? this.status,
      catatanAdmin: catatanAdmin,
      balasanMitra: balasanMitra ?? this.balasanMitra,
      createdAt: createdAt,
    );
  }
}

/// 13. `NOTIFIKASI` (`notifications`)
class NotificationItem {
  const NotificationItem({
    required this.idNotifikasi,
    required this.idPengguna,
    required this.kategori,
    required this.judul,
    required this.pesan,
    required this.tautan,
    required this.sudahDibaca,
    required this.waktuSingkat,
    required this.tanggal,
  });

  final String idNotifikasi;
  final String idPengguna;
  final NotificationCategory kategori;
  final String judul;
  final String pesan;
  final String tautan;
  final bool sudahDibaca;
  final String waktuSingkat;
  final DateTime tanggal;

  NotificationItem copyWith({bool? sudahDibaca}) {
    return NotificationItem(
      idNotifikasi: idNotifikasi,
      idPengguna: idPengguna,
      kategori: kategori,
      judul: judul,
      pesan: pesan,
      tautan: tautan,
      sudahDibaca: sudahDibaca ?? this.sudahDibaca,
      waktuSingkat: waktuSingkat,
      tanggal: tanggal,
    );
  }
}

/// 14. `PENCAIRAN_DANA` (`payouts`)
class PayoutRecord {
  const PayoutRecord({
    required this.idPayout,
    required this.kodePayout,
    required this.idPenyedia,
    required this.jumlah,
    this.biayaTransfer = 0,
    required this.namaBank,
    required this.noRekening,
    required this.status,
    this.disetujuiOleh,
    this.referensiTransfer,
    required this.tanggalPengajuan,
    this.tanggalTransfer,
  });

  final String idPayout;
  final String kodePayout;
  final String idPenyedia;
  final int jumlah;
  final int biayaTransfer;
  final String namaBank;
  final String noRekening;
  final PayoutStatus status;
  final String? disetujuiOleh;
  final String? referensiTransfer;
  final DateTime tanggalPengajuan;
  final DateTime? tanggalTransfer;
}

/// 15. `PESAN_CHAT` (`chat_messages`)
class ChatMessage {
  const ChatMessage({
    required this.idPesan,
    required this.idPemesanan,
    required this.pengirimId,
    required this.penerimaId,
    required this.isFromMitra,
    required this.isiPesan,
    required this.dibaca,
    required this.waktuWib,
    required this.createdAt,
    this.imageBytes,
    this.imageName,
  });

  final String idPesan;
  final String idPemesanan;
  final String pengirimId;
  final String penerimaId;
  final bool isFromMitra;
  final String isiPesan;
  final bool dibaca;
  final String waktuWib;
  final DateTime createdAt;
  final Uint8List? imageBytes;
  final String? imageName;

  ChatMessage copyWith({bool? dibaca}) {
    return ChatMessage(
      idPesan: idPesan,
      idPemesanan: idPemesanan,
      pengirimId: pengirimId,
      penerimaId: penerimaId,
      isFromMitra: isFromMitra,
      isiPesan: isiPesan,
      dibaca: dibaca ?? this.dibaca,
      waktuWib: waktuWib,
      createdAt: createdAt,
      imageBytes: imageBytes,
      imageName: imageName,
    );
  }
}

/// Entri ledger riwayat transaksi Dompet Mitra (`M08B`).
enum WalletTransactionKind { credit, payout, held }

class WalletTransaction {
  const WalletTransaction({
    required this.id,
    required this.judul,
    required this.subjudul,
    required this.badgeLabel,
    required this.nominal,
    required this.kind,
    required this.tanggal,
  });

  final String id;
  final String judul;
  final String subjudul;
  final String badgeLabel;
  final int nominal;
  final WalletTransactionKind kind;
  final DateTime tanggal;
}
