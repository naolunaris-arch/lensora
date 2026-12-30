import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;
import 'package:lensora/models/enums.dart';

/// Konfigurasi build-time untuk integrasi Backend API Laravel `/api/v1`
/// & perilaku auto-approve demo lokal (`RENCANA_INTEGRASI_DAN_REVISI_KODE.md` §2).
///
/// Contoh Android Emulator:
/// `--dart-define=LENSORA_API_URL=http://10.0.2.2:8000/api/v1 --dart-define=ENABLE_DEMO_AUTO_APPROVE=false`
abstract final class AppEnvironment {
  static const String apiBaseUrl = String.fromEnvironment('LENSORA_API_URL');
  static const bool enableDemoAutoApprove = bool.fromEnvironment(
    'ENABLE_DEMO_AUTO_APPROVE',
    defaultValue: true,
  );

  static bool get isRemoteBackendEnabled => apiBaseUrl.trim().isNotEmpty;

  /// Demo auto-approve selalu mati otomatis saat terhubung ke backend remote.
  static bool get effectiveDemoAutoApprove =>
      !isRemoteBackendEnabled && enableDemoAutoApprove;
}

/// Exception terstruktur untuk respons error HTTP (`401`, `409 Conflict`, `422`).
class ApiException implements Exception {
  const ApiException({
    required this.statusCode,
    required this.message,
    this.errors,
  });

  final int statusCode;
  final String message;
  final Map<String, dynamic>? errors;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Klien REST API Lensora `/api/v1` sesuai `RENCANA_INTEGRASI_DAN_REVISI_KODE.md` §3.2 & §3.3.
///
/// Mendukung `Authorization: Bearer` (Laravel Sanctum), header `Idempotency-Key`
/// untuk mencegah double-payout/double-booking, parsing error 409/422, serta
/// mode lokal aman ketika [AppEnvironment.isRemoteBackendEnabled] == false.
class LensoraApiClient {
  LensoraApiClient({
    http.Client? client,
    String? bearerToken,
    String? refreshToken,
  })  : _client = client ?? http.Client(),
        _token = bearerToken,
        _refresh = refreshToken;

  final http.Client _client;
  final Random _random = Random();
  String? _token;
  String? _refresh;

  String? get bearerToken => _token;
  String? get refreshToken => _refresh;

  void setTokens({String? accessToken, String? refreshToken}) {
    _token = accessToken;
    _refresh = refreshToken;
  }

  void setBearerToken(String? token) {
    _token = token;
  }

  void clearTokens() {
    _token = null;
    _refresh = null;
  }

  /// Membuat `Idempotency-Key` unik untuk operasi mutasi finansial & booking.
  String createIdempotencyKey(String scope) {
    final ts = DateTime.now().microsecondsSinceEpoch;
    final salt = _random.nextInt(999999).toString().padLeft(6, '0');
    return 'lns-$scope-$ts-$salt';
  }

  Map<String, String> _headers({String? idempotencyKey}) => <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (_token != null && _token!.isNotEmpty)
          'Authorization': 'Bearer $_token',
        if (idempotencyKey != null && idempotencyKey.isNotEmpty)
          'Idempotency-Key': idempotencyKey,
      };

  Uri _uri(String path, [Map<String, String>? query]) {
    final base = AppEnvironment.apiBaseUrl.replaceAll(RegExp(r'/$'), '');
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$base$normalizedPath').replace(queryParameters: query);
  }

  Map<String, dynamic>? _decodeOrThrow(http.Response res) {
    Map<String, dynamic>? parsed;
    if (res.body.isNotEmpty) {
      try {
        final decoded = jsonDecode(res.body);
        if (decoded is Map<String, dynamic>) {
          parsed = decoded;
        }
      } catch (_) {
        parsed = null;
      }
    }

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return parsed;
    }

    final message = (parsed?['message'] as String?) ??
        switch (res.statusCode) {
          401 => 'Sesi login berakhir. Silakan masuk kembali.',
          403 => 'Akses ditolak untuk status akun saat ini.',
          409 => 'Terjadi benturan data atau slot sudah dikunci pihak lain.',
          422 => 'Permintaan tidak memenuhi aturan validasi sistem.',
          _ => 'Terjadi gangguan jaringan (${res.statusCode}).',
        };
    throw ApiException(
      statusCode: res.statusCode,
      message: message,
      errors: parsed?['errors'] as Map<String, dynamic>?,
    );
  }

  Future<Map<String, dynamic>?> _get(
    String path, {
    Map<String, String>? query,
  }) async {
    if (!AppEnvironment.isRemoteBackendEnabled) return null;
    final res = await _client.get(_uri(path, query), headers: _headers());
    return _decodeOrThrow(res);
  }

  Future<Map<String, dynamic>?> _post(
    String path,
    Map<String, Object?> payload, {
    String? idempotencyScope,
  }) async {
    if (!AppEnvironment.isRemoteBackendEnabled) return null;
    final res = await _client.post(
      _uri(path),
      headers: _headers(
        idempotencyKey: idempotencyScope != null
            ? createIdempotencyKey(idempotencyScope)
            : null,
      ),
      body: jsonEncode(payload),
    );
    return _decodeOrThrow(res);
  }

  Future<Map<String, dynamic>?> _put(
    String path,
    Map<String, Object?> payload, {
    String? idempotencyScope,
  }) async {
    if (!AppEnvironment.isRemoteBackendEnabled) return null;
    final res = await _client.put(
      _uri(path),
      headers: _headers(
        idempotencyKey: idempotencyScope != null
            ? createIdempotencyKey(idempotencyScope)
            : null,
      ),
      body: jsonEncode(payload),
    );
    return _decodeOrThrow(res);
  }

  Future<Map<String, dynamic>?> _patch(
    String path,
    Map<String, Object?> payload, {
    String? idempotencyScope,
  }) async {
    if (!AppEnvironment.isRemoteBackendEnabled) return null;
    final res = await _client.patch(
      _uri(path),
      headers: _headers(
        idempotencyKey: idempotencyScope != null
            ? createIdempotencyKey(idempotencyScope)
            : null,
      ),
      body: jsonEncode(payload),
    );
    return _decodeOrThrow(res);
  }

  Future<Map<String, dynamic>?> _delete(String path) async {
    if (!AppEnvironment.isRemoteBackendEnabled) return null;
    final res = await _client.delete(_uri(path), headers: _headers());
    return _decodeOrThrow(res);
  }

  // ---------------------------------------------------------------------------
  // 1. Auth, OTP, Keamanan Akun & Manajemen Perangkat (`AuthApiController`)
  // ---------------------------------------------------------------------------

  Future<Map<String, dynamic>?> login({
    required String identifier,
    required String password,
    required String deviceName,
  }) async {
    final res = await _post('/auth/login', <String, Object?>{
      'identifier': identifier,
      'password': password,
      'device_name': deviceName,
    });
    final token = res?['access_token'] as String? ?? res?['token'] as String?;
    final refresh = res?['refresh_token'] as String?;
    if (token != null && token.isNotEmpty) {
      setTokens(accessToken: token, refreshToken: refresh);
    }
    return res;
  }

  Future<Map<String, dynamic>?> register({
    required String nama,
    required String email,
    required String noHp,
    required String password,
  }) async {
    final res = await _post('/auth/register', <String, Object?>{
      'nama': nama,
      'email': email,
      'no_hp': noHp,
      'password': password,
      'peran': UserRole.mitra.wireValue,
    });
    final token = res?['access_token'] as String? ?? res?['token'] as String?;
    final refresh = res?['refresh_token'] as String?;
    if (token != null && token.isNotEmpty) {
      setTokens(accessToken: token, refreshToken: refresh);
    }
    return res;
  }

  Future<void> logout() async {
    try {
      await _post('/auth/logout', const <String, Object?>{});
    } finally {
      clearTokens();
    }
  }

  Future<bool> requestOtp({
    required OtpPurpose purpose,
    required String target,
    String channel = 'WHATSAPP',
  }) async {
    await _post('/auth/otp/request', <String, Object?>{
      'tujuan': purpose.wireValue,
      'target': target,
      'channel': channel,
    });
    return true;
  }

  Future<bool> verifyOtp({
    required OtpPurpose purpose,
    required String target,
    required String code,
    String? newPassword,
  }) async {
    await _post('/auth/otp/verify', <String, Object?>{
      'tujuan': purpose.wireValue,
      'target': target,
      'kode': code,
      if (newPassword != null && newPassword.isNotEmpty)
        'new_password': newPassword,
    });
    return true;
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _post('/auth/password/change', <String, Object?>{
      'current_password': currentPassword,
      'new_password': newPassword,
    });
    return true;
  }

  Future<List<Map<String, dynamic>>> fetchActiveDevices() async {
    final res = await _get('/auth/devices');
    final items = res?['data'];
    if (items is List) {
      return items.whereType<Map<String, dynamic>>().toList();
    }
    return const <Map<String, dynamic>>[];
  }

  Future<bool> registerDeviceToken({
    required String fcmToken,
    required String platform,
    required String deviceName,
  }) async {
    await _post('/auth/devices', <String, Object?>{
      'fcm_token': fcmToken,
      'platform': platform,
      'device_name': deviceName,
    });
    return true;
  }

  Future<bool> revokeDevice(String deviceId) async {
    await _delete('/auth/devices/$deviceId');
    return true;
  }

  Future<bool> requestDeleteAccount({required String otpCode}) async {
    await _post('/auth/account/delete', <String, Object?>{
      'kode_otp': otpCode,
    });
    return true;
  }

  // ---------------------------------------------------------------------------
  // 2. Profil Mitra, KYC & Re-verifikasi Rekening (`MitraProfileApiController`)
  // ---------------------------------------------------------------------------

  Future<Map<String, dynamic>?> fetchMitraMe() => _get('/mitra/me');

  Future<Map<String, dynamic>?> fetchMitraTermsStatus() =>
      _get('/mitra/terms-status');

  Future<bool> submitKycPayload(Map<String, Object?> payload) async {
    await _put('/mitra/kyc', payload, idempotencyScope: 'kyc');
    return true;
  }

  Future<bool> updateProfile(Map<String, Object?> payload) async {
    await _patch('/mitra/profile', payload);
    return true;
  }

  Future<bool> requestBankChange(Map<String, Object?> payload) async {
    await _post(
      '/mitra/bank-change-request',
      payload,
      idempotencyScope: 'bank-change',
    );
    return true;
  }

  Future<bool> submitAppeal(String reason) async {
    await _post('/mitra/appeal', <String, Object?>{'alasan_banding': reason});
    return true;
  }

  // ---------------------------------------------------------------------------
  // 3. Katalog & Presigned Upload (`MitraCatalogApiController` & `UploadApi`)
  // ---------------------------------------------------------------------------

  Future<Map<String, dynamic>?> requestPresignedUpload({
    required String fileName,
    required String mimeType,
    required int sizeBytes,
    required String scope,
  }) {
    return _post('/uploads/presign', <String, Object?>{
      'file_name': fileName,
      'mime_type': mimeType,
      'size_bytes': sizeBytes,
      'scope': scope,
    });
  }

  Future<bool> savePackage(Map<String, Object?> payload) async {
    await _post('/mitra/packages', payload, idempotencyScope: 'pkg');
    return true;
  }

  Future<bool> deletePackage(String packageId) async {
    await _delete('/mitra/packages/$packageId');
    return true;
  }

  // ---------------------------------------------------------------------------
  // 4. Pesanan, Check-in Hari-H & Deliverables (`MitraOrderApiController`)
  // ---------------------------------------------------------------------------

  Future<bool> verifyOrderCheckIn({
    required String orderId,
    required String checkinCode,
  }) async {
    await _post(
      '/mitra/orders/$orderId/checkin',
      <String, Object?>{'kode_checkin': checkinCode},
      idempotencyScope: 'checkin-$orderId',
    );
    return true;
  }

  Future<bool> reportOrderUnavailable(
    String orderId,
    Map<String, Object?> payload,
  ) async {
    await _post(
      '/mitra/orders/$orderId/report-unavailable',
      payload,
      idempotencyScope: 'unavail-$orderId',
    );
    return true;
  }

  Future<bool> updateOrderProgress(String orderId, String nextStatus) async {
    await _patch(
      '/mitra/orders/$orderId/progress',
      <String, Object?>{'status': nextStatus},
      idempotencyScope: 'prog-$orderId-$nextStatus',
    );
    return true;
  }

  Future<bool> uploadDeliverables(
    String orderId,
    Map<String, Object?> payload,
  ) async {
    await _post(
      '/mitra/orders/$orderId/deliverables',
      payload,
      idempotencyScope: 'deliv-$orderId',
    );
    return true;
  }

  // ---------------------------------------------------------------------------
  // 5. Dompet Ledger, Payout, Feedback, Chat & Notifikasi
  // ---------------------------------------------------------------------------

  Future<bool> requestPayout(Map<String, Object?> payload) async {
    await _post('/mitra/payouts', payload, idempotencyScope: 'payout');
    return true;
  }

  Future<bool> replyFeedback(String feedbackId, String reply) async {
    await _post('/mitra/feedbacks/$feedbackId/reply', <String, Object?>{
      'balasan_mitra': reply,
    });
    return true;
  }

  Future<bool> sendChatMessage({
    required String roomOrOrderId,
    required String message,
    String? attachmentUrl,
    String? attachmentType,
    String? attachmentName,
  }) async {
    await _post('/chat/$roomOrOrderId/messages', <String, Object?>{
      'isi_pesan': message,
      'url_lampiran': ?attachmentUrl,
      'tipe_lampiran': ?attachmentType,
      'nama_file_lampiran': ?attachmentName,
    });
    return true;
  }

  Future<bool> markAllNotificationsRead() async {
    await _post('/notifications/read-all', const <String, Object?>{});
    return true;
  }

  void dispose() => _client.close();
}

/// Kontrak integrasi Push Notification FCM (booking masuk, pengingat H-1, pencairan dana).
abstract final class FcmNotificationTopics {
  static const String instantBooking = 'mitra_instant_booking';
  static const String reminderH1 = 'mitra_reminder_h1';
  static const String payoutUpdates = 'mitra_payout_updates';
  static const String kycUpdates = 'mitra_kyc_updates';
}
