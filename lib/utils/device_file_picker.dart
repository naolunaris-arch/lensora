import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

/// Hasil pemilihan berkas dari penyimpanan perangkat.
class PickedDeviceFile {
  const PickedDeviceFile({
    required this.name,
    required this.pathOrUri,
    required this.sizeBytes,
    required this.extension,
    this.bytes,
  });

  final String name;
  final String pathOrUri;
  final int sizeBytes;
  final String extension;
  final Uint8List? bytes;

  bool get isVideo => extension == 'mp4' || extension == 'mov';

  bool get isImage =>
      extension == 'jpg' ||
      extension == 'jpeg' ||
      extension == 'png' ||
      extension == 'webp';

  /// Format ukuran berkas ramah baca (`1,4 MB` atau `420 KB`).
  String get formattedSize {
    if (sizeBytes <= 0) return 'Terlampir';
    if (sizeBytes >= 1024 * 1024) {
      final mb = sizeBytes / (1024 * 1024);
      return '${mb.toStringAsFixed(1).replaceAll('.', ',')} MB';
    }
    final kb = (sizeBytes / 1024).ceil();
    return '$kb KB';
  }

  /// Info ringkas: `nama_file.jpg • 1,4 MB`.
  String get summaryInfo => '$name • $formattedSize';

  /// Judul bersih tanpa ekstensi untuk portofolio.
  String get cleanTitle {
    final dot = name.lastIndexOf('.');
    final base = dot > 0 ? name.substring(0, dot) : name;
    final spaced = base.replaceAll(RegExp(r'[_-]+'), ' ').trim();
    if (spaced.isEmpty) return 'Karya Portofolio';
    return spaced[0].toUpperCase() + spaced.substring(1);
  }
}

/// Wrapper pemilihan file native perangkat (Android, iOS, Desktop, Web).
abstract final class DeviceFilePicker {
  /// Memilih 1 dokumen KYC (`e-KTP`, `Foto Diri`, `NPWP/NIB`) atau bukti darurat (`M05B`),
  /// validasi ukuran maks. [maxMb] MB.
  static Future<({PickedDeviceFile? file, String? error})> pickKycDocument({
    required String dialogTitle,
    required List<String> allowedExtensions,
    int maxMb = 5,
  }) async {
    try {
      final picked = await FilePicker.pickFile(
        dialogTitle: dialogTitle,
        type: FileType.custom,
        allowedExtensions: allowedExtensions,
      );
      if (picked == null) return (file: null, error: null);

      final size = picked.lengthSync() ?? await picked.length() ?? 0;
      final maxBytes = maxMb * 1024 * 1024;
      if (size > maxBytes) {
        return (
          file: null,
          error:
              'Berkas "${picked.name}" melebihi batas maksimal $maxMb MB. Pilih berkas yang lebih kecil.',
        );
      }

      final ext = (picked.extension ?? '').toLowerCase();
      Uint8List? previewBytes;
      if (ext == 'jpg' || ext == 'jpeg' || ext == 'png' || ext == 'webp') {
        previewBytes = await picked.readAsBytes();
      }
      return (
        file: PickedDeviceFile(
          name: picked.name,
          pathOrUri: picked.path ?? picked.uri.toString(),
          sizeBytes: size,
          extension: ext,
          bytes: previewBytes,
        ),
        error: null,
      );
    } catch (e) {
      return (
        file: null,
        error: 'Gagal membuka pemilih berkas perangkat. Coba lagi.',
      );
    }
  }

  /// Memilih 1 foto profil (`JPG`, `PNG`, `WEBP`, maks. [maxMb] MB) dari penyimpanan perangkat.
  static Future<({PickedDeviceFile? file, String? error})> pickProfilePhoto({
    int maxMb = 5,
  }) async {
    try {
      final picked = await FilePicker.pickFile(
        dialogTitle: 'Pilih Foto Profil',
        type: FileType.custom,
        allowedExtensions: const <String>['jpg', 'jpeg', 'png', 'webp'],
      );
      if (picked == null) return (file: null, error: null);

      final size = picked.lengthSync() ?? await picked.length() ?? 0;
      final maxBytes = maxMb * 1024 * 1024;
      if (size > maxBytes) {
        return (
          file: null,
          error:
              'Foto "${picked.name}" melebihi batas maksimal $maxMb MB. Pilih foto yang lebih kecil.',
        );
      }

      final bytes = await picked.readAsBytes();
      final ext = (picked.extension ?? '').toLowerCase();
      return (
        file: PickedDeviceFile(
          name: picked.name,
          pathOrUri: picked.path ?? picked.uri.toString(),
          sizeBytes: size,
          extension: ext,
          bytes: bytes,
        ),
        error: null,
      );
    } catch (e) {
      return (
        file: null,
        error: 'Gagal membuka galeri/file perangkat. Coba lagi.',
      );
    }
  }

  /// Memilih 1 media portofolio atau pratinjau hasil (`JPG`, `PNG`, `WEBP`, `MP4`),
  /// validasi ukuran maks. [maxMb] MB.
  static Future<({PickedDeviceFile? file, String? error})> pickPortfolioMedia({
    int maxMb = 25,
    String dialogTitle = 'Pilih Karya Portofolio',
  }) async {
    try {
      final picked = await FilePicker.pickFile(
        dialogTitle: dialogTitle,
        type: FileType.custom,
        allowedExtensions: const <String>['jpg', 'jpeg', 'png', 'webp', 'mp4'],
      );
      if (picked == null) return (file: null, error: null);

      final size = picked.lengthSync() ?? await picked.length() ?? 0;
      final maxBytes = maxMb * 1024 * 1024;
      if (size > maxBytes) {
        return (
          file: null,
          error: 'File "${picked.name}" melebihi batas maksimal $maxMb MB.',
        );
      }

      final ext = (picked.extension ?? '').toLowerCase();
      Uint8List? imageBytes;
      if (ext == 'jpg' || ext == 'jpeg' || ext == 'png' || ext == 'webp') {
        imageBytes = await picked.readAsBytes();
      }

      return (
        file: PickedDeviceFile(
          name: picked.name,
          pathOrUri: picked.path ?? picked.uri.toString(),
          sizeBytes: size,
          extension: ext,
          bytes: imageBytes,
        ),
        error: null,
      );
    } catch (e) {
      return (
        file: null,
        error: 'Gagal membuka file perangkat. Pastikan izin penyimpanan aktif.',
      );
    }
  }

  /// Memilih arsip berkas master resolusi penuh (`ZIP`, `RAR`, `7Z`, `PDF`) untuk `M06`.
  static Future<({PickedDeviceFile? file, String? error})> pickMasterArchive({
    int maxMb = 500,
  }) async {
    try {
      final picked = await FilePicker.pickFile(
        dialogTitle: 'Pilih Arsip File Master',
        type: FileType.custom,
        allowedExtensions: const <String>['zip', 'rar', '7z', 'pdf'],
      );
      if (picked == null) return (file: null, error: null);

      final size = picked.lengthSync() ?? await picked.length() ?? 0;
      final maxBytes = maxMb * 1024 * 1024;
      if (size > maxBytes) {
        return (
          file: null,
          error: 'Arsip "${picked.name}" melebihi batas maksimal $maxMb MB.',
        );
      }

      final ext = (picked.extension ?? '').toLowerCase();
      Uint8List? previewBytes;
      if (ext == 'jpg' || ext == 'jpeg' || ext == 'png' || ext == 'webp') {
        previewBytes = await picked.readAsBytes();
      }
      return (
        file: PickedDeviceFile(
          name: picked.name,
          pathOrUri: picked.path ?? picked.uri.toString(),
          sizeBytes: size,
          extension: ext,
          bytes: previewBytes,
        ),
        error: null,
      );
    } catch (e) {
      return (
        file: null,
        error: 'Gagal memilih arsip file master dari perangkat.',
      );
    }
  }
}
