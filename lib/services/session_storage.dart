import 'dart:convert';
import 'dart:typed_data';

import 'package:lensora/models/entities.dart';
import 'package:lensora/models/enums.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Snapshot sesi lokal Mitra yang dipersistensikan di `SharedPreferences`
/// agar login, token Sanctum, profil usaha, rekening, dan foto profil tidak hilang.
class PersistedMitraSession {
  const PersistedMitraSession({
    required this.isAuthenticated,
    required this.nama,
    required this.email,
    required this.noHp,
    required this.namaUsaha,
    required this.kota,
    required this.deskripsi,
    required this.jenisLayanan,
    required this.namaBank,
    required this.noRekening,
    required this.atasNamaRekening,
    required this.statusVerifikasi,
    required this.statusSanksi,
    required this.setujuKetentuan,
    this.avatarBase64,
    this.avatarUrl,
    this.accessToken,
    this.refreshToken,
    this.pendingBankChange,
  });

  final bool isAuthenticated;
  final String nama;
  final String email;
  final String noHp;
  final String namaUsaha;
  final String kota;
  final String deskripsi;
  final ServiceType jenisLayanan;
  final String namaBank;
  final String noRekening;
  final String atasNamaRekening;
  final VerificationStatus statusVerifikasi;
  final SanctionStatus statusSanksi;
  final bool setujuKetentuan;
  final String? avatarBase64;
  final String? avatarUrl;
  final String? accessToken;
  final String? refreshToken;
  final PendingBankChange? pendingBankChange;

  Uint8List? get avatarBytes {
    if (avatarBase64 == null || avatarBase64!.isEmpty) return null;
    try {
      return base64Decode(avatarBase64!);
    } catch (_) {
      return null;
    }
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'isAuthenticated': isAuthenticated,
        'nama': nama,
        'email': email,
        'noHp': noHp,
        'namaUsaha': namaUsaha,
        'kota': kota,
        'deskripsi': deskripsi,
        'jenisLayanan': jenisLayanan.name,
        'namaBank': namaBank,
        'noRekening': noRekening,
        'atasNamaRekening': atasNamaRekening,
        'statusVerifikasi': statusVerifikasi.name,
        'statusSanksi': statusSanksi.name,
        'setujuKetentuan': setujuKetentuan,
        'avatarBase64': avatarBase64,
        'avatarUrl': avatarUrl,
        'accessToken': accessToken,
        'refreshToken': refreshToken,
        'pendingBankChange': pendingBankChange?.toJson(),
      };

  static PersistedMitraSession? fromJson(Map<String, dynamic> map) {
    try {
      return PersistedMitraSession(
        isAuthenticated: map['isAuthenticated'] as bool? ?? false,
        nama: map['nama'] as String? ?? '',
        email: map['email'] as String? ?? '',
        noHp: map['noHp'] as String? ?? '',
        namaUsaha: map['namaUsaha'] as String? ?? '',
        kota: map['kota'] as String? ?? '',
        deskripsi: map['deskripsi'] as String? ?? '',
        jenisLayanan: ServiceType.values.firstWhere(
          (e) => e.name == map['jenisLayanan'],
          orElse: () => ServiceType.keduanya,
        ),
        namaBank: map['namaBank'] as String? ?? '',
        noRekening: map['noRekening'] as String? ?? '',
        atasNamaRekening: map['atasNamaRekening'] as String? ?? '',
        statusVerifikasi: VerificationStatus.values.firstWhere(
          (e) => e.name == map['statusVerifikasi'],
          orElse: () => VerificationStatus.draft,
        ),
        statusSanksi: SanctionStatus.values.firstWhere(
          (e) => e.name == map['statusSanksi'],
          orElse: () => SanctionStatus.normal,
        ),
        setujuKetentuan: map['setujuKetentuan'] as bool? ?? false,
        avatarBase64: map['avatarBase64'] as String?,
        avatarUrl: map['avatarUrl'] as String?,
        accessToken: map['accessToken'] as String?,
        refreshToken: map['refreshToken'] as String?,
        pendingBankChange: PendingBankChange.fromJson(
          map['pendingBankChange'] as Map<String, dynamic>?,
        ),
      );
    } catch (_) {
      return null;
    }
  }
}

/// Penyimpanan sesi lokal berbasis `SharedPreferences` (aman untuk test & offline).
class SessionStorage {
  static const String _sessionKey = 'lensora_mitra_session_v1';

  Future<void> save(PersistedMitraSession session) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_sessionKey, jsonEncode(session.toJson()));
    } catch (_) {
      // Abaikan bila plugin storage belum tersedia di lingkungan unit test.
    }
  }

  Future<PersistedMitraSession?> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_sessionKey);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      return PersistedMitraSession.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<void> clear() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_sessionKey);
    } catch (_) {
      // Abaikan bila plugin storage belum tersedia di lingkungan unit test.
    }
  }
}
