import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lensora/models/enums.dart';
import 'package:lensora/models/order_state_machine.dart';
import 'package:lensora/providers/mitra_providers.dart';
import 'package:lensora/theme/app_colors.dart';
import 'package:lensora/theme/app_spacing.dart';
import 'package:lensora/theme/app_typography.dart';
import 'package:lensora/widgets/app_buttons.dart';
import 'package:lensora/widgets/app_inputs.dart';
import 'package:lensora/widgets/app_motion.dart';
import 'package:lensora/widgets/preauth_chrome.dart';

/// M01C — Verifikasi OTP 6 Digit & Reset Kata Sandi (`minimalism.figcraft`).
///
/// Mendukung 4 tujuan (`OtpPurpose`):
/// - `register`      : verifikasi akun baru
/// - `resetPassword` : atur ulang kata sandi (menampilkan input sandi baru)
/// - `changeBank`    : re-verifikasi perubahan rekening bank pasca-KYC
/// - `deleteAccount` : konfirmasi akhir hapus & anonimisasi akun (UU PDP)
class OtpVerificationScreen extends ConsumerStatefulWidget {
  const OtpVerificationScreen({
    super.key,
    required this.purpose,
    this.target = '',
    this.pendingBank,
    this.pendingRekening,
    this.pendingAtasNama,
  });

  final OtpPurpose purpose;
  final String target;
  final String? pendingBank;
  final String? pendingRekening;
  final String? pendingAtasNama;

  @override
  ConsumerState<OtpVerificationScreen> createState() =>
      _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends ConsumerState<OtpVerificationScreen> {
  late final List<TextEditingController> _digitCtrls;
  late final List<FocusNode> _digitNodes;
  final _newPassCtrl = TextEditingController();

  Timer? _countdownTimer;
  int _secondsLeft = 45;
  bool _useEmailChannel = false;
  String? _errorText;
  String? _passError;

  @override
  void initState() {
    super.initState();
    _digitCtrls = List<TextEditingController>.generate(
      6,
      (_) => TextEditingController(),
    );
    _digitNodes = List<FocusNode>.generate(6, (_) => FocusNode());
    _startTimer();
  }

  void _startTimer() {
    _countdownTimer?.cancel();
    setState(() => _secondsLeft = 45);
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        timer.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft -= 1);
      }
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    for (final c in _digitCtrls) {
      c.dispose();
    }
    for (final n in _digitNodes) {
      n.dispose();
    }
    _newPassCtrl.dispose();
    super.dispose();
  }

  String get _otpCode => _digitCtrls.map((c) => c.text.trim()).join();

  String get _displayTarget {
    if (widget.target.trim().isNotEmpty) return widget.target.trim();
    final user = ref.read(mitraSessionProvider).user;
    if (_useEmailChannel) {
      return user.email.isNotEmpty ? user.email : 'email terdaftar';
    }
    return user.noHp.isNotEmpty ? user.noHp : 'nomor WhatsApp terdaftar';
  }

  void _handleDigitChange(int index, String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 1) {
      for (var i = 0; i < 6 && i < digits.length; i++) {
        _digitCtrls[i].text = digits[i];
      }
      final nextIdx = digits.length.clamp(0, 5);
      _digitNodes[nextIdx].requestFocus();
      setState(() => _errorText = null);
      return;
    }

    if (digits.isNotEmpty && index < 5) {
      _digitNodes[index + 1].requestFocus();
    } else if (digits.isEmpty && index > 0) {
      _digitNodes[index - 1].requestFocus();
    }
    setState(() => _errorText = null);
  }

  void _resendCode() {
    if (_secondsLeft > 0) return;
    unawaited(
      ref.read(apiClientProvider).requestOtp(
            purpose: widget.purpose,
            target: _displayTarget,
            channel: _useEmailChannel ? 'EMAIL' : 'WHATSAPP',
          ),
    );
    _startTimer();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Kode OTP baru dikirim via ${_useEmailChannel ? 'Email' : 'WhatsApp'}.',
        ),
      ),
    );
  }

  void _toggleChannel() {
    setState(() {
      _useEmailChannel = !_useEmailChannel;
      _errorText = null;
    });
    unawaited(
      ref.read(apiClientProvider).requestOtp(
            purpose: widget.purpose,
            target: _displayTarget,
            channel: _useEmailChannel ? 'EMAIL' : 'WHATSAPP',
          ),
    );
    _startTimer();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Kode dialihkan ke ${_useEmailChannel ? 'Email terdaftar' : 'WhatsApp terdaftar'}.',
        ),
      ),
    );
  }

  void _verify() {
    final code = _otpCode;
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      setState(() => _errorText = 'Masukkan lengkap 6 digit kode verifikasi.');
      return;
    }

    if (widget.purpose == OtpPurpose.resetPassword) {
      if (_newPassCtrl.text.length < 8) {
        setState(
          () => _passError = 'Kata sandi baru minimal 8 karakter.',
        );
        return;
      }
    }

    setState(() {
      _errorText = null;
      _passError = null;
    });

    unawaited(
      ref.read(apiClientProvider).verifyOtp(
            purpose: widget.purpose,
            target: _displayTarget,
            code: code,
            newPassword: widget.purpose == OtpPurpose.resetPassword
                ? _newPassCtrl.text
                : null,
          ),
    );

    switch (widget.purpose) {
      case OtpPurpose.register:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Verifikasi OTP berhasil.')),
        );
        context.pushReplacement('/kyc/step1');
      case OtpPurpose.resetPassword:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kata sandi berhasil diperbarui. Silakan masuk.'),
          ),
        );
        context.go('/login');
      case OtpPurpose.changeBank:
        if ((widget.pendingBank ?? '').isNotEmpty &&
            (widget.pendingRekening ?? '').isNotEmpty) {
          ref.read(mitraSessionProvider.notifier).requestBankChange(
                namaBank: widget.pendingBank!,
                noRekening: widget.pendingRekening!,
                atasNamaRekening: widget.pendingAtasNama ?? '',
                otpVerified: true,
              );
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'OTP terverifikasi. Perubahan rekening menunggu persetujuan Admin.',
            ),
          ),
        );
        if (context.canPop()) {
          context.pop(true);
        } else {
          context.go('/profil');
        }
      case OtpPurpose.deleteAccount:
        try {
          ref
              .read(mitraSessionProvider.notifier)
              .deleteAccountWithOtp(otpCode: code);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Permintaan penghapusan & anonimisasi akun (UU PDP) telah diproses.',
              ),
            ),
          );
          context.go('/welcome');
        } on DomainRuleException catch (e) {
          setState(() => _errorText = e.message);
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final mm = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final ss = (_secondsLeft % 60).toString().padLeft(2, '0');
    final isReset = widget.purpose == OtpPurpose.resetPassword;

    return Scaffold(
      backgroundColor: AppColors.bgCanvas,
      appBar: const MinimalismPreAuthAppBar(title: 'Verifikasi OTP'),
      bottomNavigationBar: MinimalismStickyFooter(
        verticalPadding: 12,
        child: Text(
          'Verifikasi Aman • Rate-Limit & Enkripsi Aktif',
          textAlign: TextAlign.center,
          style: AppTypography.captionMicro(
            weight: FontWeight.w500,
          ),
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          const Positioned(
            right: -60,
            top: -80,
            child: MinimalismAmbientAura(
              diameter: 220,
              color: AppColors.emeraldSoft,
              peakOpacity: 0.78,
            ),
          ),
          SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(28, 22, 28, 24),
              child: FixxFadeSlideIn(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const MinimalismStepKicker(
                      text: 'Keamanan Akun • OTP 6 Digit',
                    ),
                    const SizedBox(height: 8),
                    Semantics(
                      header: true,
                      child: Text(
                        widget.purpose.title,
                        style: AppTypography.headingH2().copyWith(fontSize: 23),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${widget.purpose.subtitle} Dikirim via ${_useEmailChannel ? 'Email' : 'WhatsApp'} ke $_displayTarget.',
                      style: AppTypography.bodyMedium(),
                    ),
                    const SizedBox(height: 24),

                    // 6 Kotak Input Digit OTP (`minimalism.figcraft`)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List<Widget>.generate(6, (index) {
                        final hasVal = _digitCtrls[index].text.isNotEmpty;
                        return SizedBox(
                          width: 48,
                          height: 56,
                          child: TextField(
                            controller: _digitCtrls[index],
                            focusNode: _digitNodes[index],
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            maxLength: 6,
                            inputFormatters: <TextInputFormatter>[
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            onChanged: (v) => _handleDigitChange(index, v),
                            style: AppTypography.headingH2().copyWith(
                              fontSize: 22,
                              fontFeatures: const <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
                            ),
                            decoration: InputDecoration(
                              counterText: '',
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 12,
                              ),
                              filled: true,
                              fillColor: hasVal
                                  ? AppColors.white
                                  : AppColors.bgSurfaceSoft,
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.control,
                                ),
                                borderSide: BorderSide(
                                  color: hasVal
                                      ? AppColors.emerald
                                      : AppColors.borderControl,
                                  width: hasVal ? 1.5 : 1,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.control,
                                ),
                                borderSide: const BorderSide(
                                  color: AppColors.emerald,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),

                    if (_errorText != null) ...<Widget>[
                      const SizedBox(height: 10),
                      Text(
                        _errorText!,
                        style: AppTypography.bodySmall(
                          color: AppColors.dangerFg,
                          weight: FontWeight.w500,
                        ),
                      ),
                    ],

                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            _secondsLeft > 0
                                ? 'Kirim ulang kode dalam $mm:$ss'
                                : 'Belum menerima kode?',
                            style: AppTypography.bodySmall(
                              weight: FontWeight.w500,
                              tabular: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: _secondsLeft == 0 ? _resendCode : null,
                          borderRadius: BorderRadius.circular(AppRadius.mini),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              minWidth: AppSpacing.minTouchTarget,
                              minHeight: AppSpacing.minTouchTarget,
                            ),
                            child: Center(
                              widthFactor: 1.0,
                              heightFactor: 1.0,
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 6),
                                child: Text(
                                  'Kirim Ulang',
                                  style: AppTypography.bodySmall(
                                    color: _secondsLeft == 0
                                        ? AppColors.emerald
                                        : AppColors.textMuted,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    if (isReset) ...<Widget>[
                      const SizedBox(height: 16),
                      FixxTextField(
                        label: 'Kata Sandi Baru (min. 8 karakter)',
                        controller: _newPassCtrl,
                        hintText: 'Masukkan kata sandi baru',
                        errorText: _passError,
                        obscureText: true,
                        showPasswordToggle: true,
                        showIdleBorder: true,
                      ),
                    ],

                    const SizedBox(height: 12),
                    InkWell(
                      onTap: _toggleChannel,
                      borderRadius: BorderRadius.circular(AppRadius.control),
                      child: Container(
                        width: double.infinity,
                        constraints: const BoxConstraints(
                          minHeight: AppSpacing.minTouchTarget,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.bgSurfaceSoft,
                          borderRadius:
                              BorderRadius.circular(AppRadius.control),
                          border: Border.all(color: AppColors.hairline),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              _useEmailChannel
                                  ? 'Tidak menerima email masuk?'
                                  : 'Tidak menerima pesan WhatsApp?',
                              style: AppTypography.bodySmall(
                                color: AppColors.textPrimary,
                                weight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _useEmailChannel
                                  ? 'Kirim kode ke WhatsApp terdaftar'
                                  : 'Kirim kode ke Email terdaftar',
                              style: AppTypography.bodySmall(
                                color: AppColors.emeraldDeep,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),

                    FixxButton(
                      label: widget.purpose == OtpPurpose.deleteAccount
                          ? 'Konfirmasi Hapus Akun'
                          : 'Verifikasi Kode OTP',
                      variant: widget.purpose == OtpPurpose.deleteAccount
                          ? FixxButtonVariant.dangerSolid
                          : FixxButtonVariant.primary,
                      pill: true,
                      onPressed: _verify,
                    ),
                    const SizedBox(height: 16),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.emeraldSoft,
                        borderRadius: BorderRadius.circular(AppRadius.control),
                        border: Border.all(color: AppColors.emeraldBorder),
                      ),
                      child: Text(
                        'Kode OTP berlaku 5 menit (maks. 5 percobaan). Jangan bagikan kode kepada siapa pun termasuk pihak yang mengaku Admin Lensora.',
                        style: AppTypography.captionMicro(
                          color: AppColors.emeraldDeep,
                          weight: FontWeight.w400,
                        ).copyWith(height: 1.45),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
