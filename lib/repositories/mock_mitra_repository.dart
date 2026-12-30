import 'package:lensora/models/entities.dart';
import 'package:lensora/models/enums.dart';

/// Konstanta identitas default, template akun bersih, dan 6 Poin Ketentuan
/// Penyedia Jasa v1.2 (tanpa data demo dummy di aplikasi).
abstract final class MockMitraRepository {
  static const String mitraUserId = 'usr-mitra-01';
  static const String mitraProfileId = 'mtr-mitra-01';

  static UserAccount emptyUser() {
    return UserAccount(
      idPengguna: mitraUserId,
      nama: '',
      email: '',
      noHp: '',
      peran: UserRole.mitra,
      statusAktif: true,
      createdAt: DateTime.now(),
    );
  }

  static MitraProfile emptyProfile() {
    return const MitraProfile(
      idPenyedia: mitraProfileId,
      idPengguna: mitraUserId,
      slug: 'mitra-lensora',
      namaUsaha: '',
      jenisLayanan: ServiceType.keduanya,
      deskripsi: '',
      kota: '',
      alamat: '',
      daftarPeralatan: <GearItem>[],
      peralatanUtamaRingkas: '',
      namaBank: '',
      noRekening: '',
      atasNamaRekening: '',
      statusVerifikasi: VerificationStatus.draft,
      setujuKetentuan: false,
      versiKetentuan: 'v1.2',
      jumlahPelanggaran: 0,
      statusSanksi: SanctionStatus.normal,
      statusBanding: AppealStatus.none,
      ratingRata2: 0,
      totalUlasan: 0,
    );
  }

  /// 6 Poin Ketentuan Penyedia Jasa v1.2 (`M02D` & `M10`).
  static const List<({String title, String body})> termsV12Points =
      <({String title, String body})>[
    (
      title: '1. Keaslian Data & Karya',
      body:
          'Profil usaha, rekening bank, dan min. 3 portofolio wajib asli milik sendiri.',
    ),
    (
      title: '2. Akurasi Slot Real-Time',
      body:
          'Wajib blokir jadwal libur/offline. Slot kosong yang sudah dipesan mengikat.',
    ),
    (
      title: '3. Lapor Darurat & Sanksi',
      body:
          'Berhalangan wajib lapor min. 12 jam dengan bukti. Sanksi: WARNING, SUSPENDED 14 hari, BANNED.',
    ),
    (
      title: '4. Durasi & Request Tema',
      body: 'Hadir tepat waktu sesuai durasi paket dan tema klien.',
    ),
    (
      title: '5. Batas Pengiriman Hasil',
      body: 'Unggah pratinjau dan file penuh sebelum estimasi hari paket.',
    ),
    (
      title: '6. Kerahasiaan Media',
      body: 'Dilarang memublikasikan karya klien tanpa izin tertulis.',
    ),
  ];
}
