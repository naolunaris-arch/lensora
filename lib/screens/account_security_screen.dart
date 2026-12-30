import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lensora/models/enums.dart';
import 'package:lensora/providers/mitra_providers.dart';
import 'package:lensora/theme/app_colors.dart';
import 'package:lensora/theme/app_spacing.dart';
import 'package:lensora/theme/app_typography.dart';
import 'package:lensora/widgets/app_buttons.dart';
import 'package:lensora/widgets/app_inputs.dart';
import 'package:lensora/widgets/app_motion.dart';
import 'package:lensora/widgets/preauth_chrome.dart';

/// M14 — Keamanan Akun & Privasi UU PDP (`minimalism.figcraft` + `PRD.md` v1.6).
///
/// Menyediakan:
/// 1. Ganti Kata Sandi
/// 2. Status Re-verifikasi Perubahan Rekening Bank pasca-KYC (OTP + Approval Admin)
/// 3. Manajemen Perangkat & Sesi Aktif (FCM)
/// 4. Hapus & Anonimisasi Akun sesuai UU PDP (wajib OTP & nihil order/saldo tertahan)
class AccountSecurityScreen extends ConsumerWidget {
  const AccountSecurityScreen({super.key});

  void _openChangePasswordSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ChangePasswordSheet(
        onSubmit: (currentPass, newPass) {
          unawaited(
            ref.read(apiClientProvider).changePassword(
                  currentPassword: currentPass,
                  newPassword: newPass,
                ),
          );
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Kata sandi berhasil diperbarui.')),
          );
        },
      ),
    );
  }

  void _handleDeleteAccountTap(BuildContext context, WidgetRef ref) {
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

    if (hasActiveOrder || wallet.danaTertahan > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Penghapusan akun belum tersedia selama masih ada pesanan berjalan atau saldo tertahan.',
          ),
        ),
      );
      return;
    }

    final user = ref.read(mitraSessionProvider).user;
    final target = Uri.encodeComponent(
      user.noHp.isNotEmpty ? user.noHp : user.email,
    );
    context.push('/otp?purpose=DELETE_ACCOUNT&target=$target');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(mitraSessionProvider).profile;
    final devices = ref.watch(activeDevicesProvider);
    final pendingBank = profile.pendingBankChange;

    return Scaffold(
      backgroundColor: AppColors.bgCanvas,
      appBar: const MinimalismPreAuthAppBar(title: 'Keamanan & Privasi'),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 20, 28, 28),
          child: FixxFadeSlideIn(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text(
                    'Keamanan Akun Mitra',
                    style: AppTypography.headingH2(),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Kelola kata sandi, re-verifikasi rekening bank, sesi perangkat aktif, dan hak data pribadi (UU PDP).',
                  style: AppTypography.bodySmall(
                    
                  ).copyWith(height: 1.45),
                ),
                const SizedBox(height: 22),

                // Section 1: Kredensial & Rekening Pencairan
                Text(
                  'KREDENSIAL & REKENING PENCAIRAN',
                  style: AppTypography.captionMicro(
                    
                  ).copyWith(letterSpacing: 1.2),
                ),
                const SizedBox(height: 10),

                // Ganti Kata Sandi
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.hairline),
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Ganti Kata Sandi',
                              style: AppTypography.bodyMedium(
                                color: AppColors.textPrimary,
                                weight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Enkripsi Argon2id • Lindungi akses akun',
                              style: AppTypography.captionMicro(
                                weight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () => _openChangePasswordSheet(context, ref),
                        borderRadius: BorderRadius.circular(AppRadius.full),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minWidth: AppSpacing.minTouchTarget,
                            minHeight: AppSpacing.minTouchTarget,
                          ),
                          child: Center(
                            widthFactor: 1.0,
                            heightFactor: 1.0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.full),
                                border: Border.all(
                                  color: AppColors.borderControl,
                                ),
                              ),
                              child: Text(
                                'Ubah',
                                style: AppTypography.captionMicro(
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Status Re-verifikasi Rekening Bank
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: pendingBank != null
                        ? AppColors.warnBg
                        : AppColors.bgSurfaceSoft,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: pendingBank != null
                          ? AppColors.warnBorder
                          : AppColors.hairline,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Re-verifikasi Ubah Rekening Bank',
                              style: AppTypography.bodySmall(
                                color: pendingBank != null
                                    ? AppColors.warnFg
                                    : AppColors.textPrimary,
                                weight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              pendingBank != null
                                  ? '${pendingBank.maskedRekening} menunggu persetujuan Admin. Rekening aktif lama tetap terkunci.'
                                  : 'Rekening aktif: ${profile.noRekening.isEmpty ? 'Belum diatur' : profile.maskedRekening}. Ubah rekening mewajibkan OTP + approval Admin.',
                              style: AppTypography.captionMicro(
                                color: pendingBank != null
                                    ? AppColors.warnFg
                                    : AppColors.textSecondary,
                                weight: FontWeight.w400,
                              ).copyWith(height: 1.4),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: pendingBank != null
                                ? AppColors.warnBorder
                                : AppColors.emeraldBorder,
                          ),
                        ),
                        child: Text(
                          pendingBank != null ? 'PENDING' : 'AMAN',
                          style: AppTypography.captionMicro(
                            color: pendingBank != null
                                ? AppColors.warnFg
                                : AppColors.emeraldDeep,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Section 2: Perangkat & Sesi Aktif (FCM)
                Text(
                  'PERANGKAT & SESI AKTIF (FCM)',
                  style: AppTypography.captionMicro(
                    
                  ).copyWith(letterSpacing: 1.2),
                ),
                const SizedBox(height: 10),
                ...devices.map(
                  (device) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: device.isCurrentDevice
                            ? AppColors.bgSurfaceSoft
                            : AppColors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.hairline),
                      ),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  device.deviceName,
                                  style: AppTypography.bodyMedium(
                                    color: AppColors.textPrimary,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${device.location} • ${device.lastActiveLabel}',
                                  style: AppTypography.captionMicro(
                                    color: AppColors.textSecondary,
                                    weight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (device.isCurrentDevice)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.emeraldSoft,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.emeraldBorder,
                                ),
                              ),
                              child: Text(
                                'AKTIF',
                                style: AppTypography.captionMicro(
                                  color: AppColors.emeraldDeep,
                                  weight: FontWeight.w700,
                                ),
                              ),
                            )
                          else
                            InkWell(
                              onTap: () {
                                ref
                                    .read(activeDevicesProvider.notifier)
                                    .revokeDevice(device.id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Sesi ${device.deviceName} diputuskan.',
                                    ),
                                  ),
                                );
                              },
                              borderRadius:
                                  BorderRadius.circular(AppRadius.full),
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  minWidth: AppSpacing.minTouchTarget,
                                  minHeight: AppSpacing.minTouchTarget,
                                ),
                                child: Center(
                                  widthFactor: 1.0,
                                  heightFactor: 1.0,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.white,
                                      borderRadius:
                                          BorderRadius.circular(AppRadius.full),
                                      border: Border.all(
                                        color: AppColors.dangerBorder,
                                      ),
                                    ),
                                    child: Text(
                                      'Putuskan',
                                      style: AppTypography.captionMicro(
                                        color: AppColors.dangerFg,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Section 3: Hak Data Pribadi (UU PDP)
                Text(
                  'HAK DATA PRIBADI (UU PDP)',
                  style: AppTypography.captionMicro(
                    color: AppColors.dangerFg,
                  ).copyWith(letterSpacing: 1.2),
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.dangerBg,
                    borderRadius: BorderRadius.circular(AppRadius.card),
                    border: Border.all(color: AppColors.dangerBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Hapus & Anonimisasi Akun',
                        style: AppTypography.labelButton(
                          color: AppColors.dangerFg,
                        ).copyWith(fontSize: 13.5),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Data KYC & profil dianonimkan permanen sesuai UU PDP. Hanya dapat diajukan bila tidak ada pesanan aktif atau saldo tertahan (wajib OTP).',
                        style: AppTypography.captionMicro(
                          color: AppColors.dangerFg,
                          weight: FontWeight.w400,
                        ).copyWith(height: 1.45),
                      ),
                      const SizedBox(height: 14),
                      FixxButton(
                        label: 'Ajukan Penghapusan Akun',
                        variant: FixxButtonVariant.dangerSolid,
                        pill: true,
                        compact: true,
                        onPressed: () => _handleDeleteAccountTap(context, ref),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChangePasswordSheet extends StatefulWidget {
  const _ChangePasswordSheet({required this.onSubmit});

  final void Function(String currentPass, String newPass) onSubmit;

  @override
  State<_ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends State<_ChangePasswordSheet> {
  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  String? _err;

  @override
  void dispose() {
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (_currentCtrl.text.length < 6) {
      setState(() => _err = 'Masukkan kata sandi saat ini.');
      return;
    }
    if (_newCtrl.text.length < 8) {
      setState(() => _err = 'Kata sandi baru minimal 8 karakter.');
      return;
    }
    if (_newCtrl.text != _confirmCtrl.text) {
      setState(() => _err = 'Konfirmasi kata sandi baru tidak cocok.');
      return;
    }
    Navigator.of(context).pop();
    widget.onSubmit(_currentCtrl.text, _newCtrl.text);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        20,
        24,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('Ganti Kata Sandi', style: AppTypography.headingSection()),
          const SizedBox(height: 14),
          FixxTextField(
            label: 'Kata Sandi Saat Ini',
            controller: _currentCtrl,
            hintText: 'Masukkan kata sandi lama',
            obscureText: true,
            showPasswordToggle: true,
            showIdleBorder: true,
          ),
          const SizedBox(height: 12),
          FixxTextField(
            label: 'Kata Sandi Baru (min. 8 karakter)',
            controller: _newCtrl,
            hintText: 'Minimal 8 karakter',
            obscureText: true,
            showPasswordToggle: true,
            showIdleBorder: true,
          ),
          const SizedBox(height: 12),
          FixxTextField(
            label: 'Ulangi Kata Sandi Baru',
            controller: _confirmCtrl,
            hintText: 'Ketik ulang kata sandi baru',
            obscureText: true,
            showPasswordToggle: true,
            errorText: _err,
            showIdleBorder: true,
          ),
          const SizedBox(height: 18),
          FixxButton(
            label: 'Simpan Kata Sandi',
            pill: true,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}
