import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lensora/models/entities.dart';
import 'package:lensora/models/enums.dart';
import 'package:lensora/providers/mitra_providers.dart';
import 'package:lensora/services/lensora_api_client.dart';
import 'package:lensora/theme/app_colors.dart';
import 'package:lensora/theme/app_spacing.dart';
import 'package:lensora/theme/app_typography.dart';
import 'package:lensora/utils/device_file_picker.dart';
import 'package:lensora/utils/formatters.dart';
import 'package:lensora/widgets/app_buttons.dart';
import 'package:lensora/widgets/app_components.dart';
import 'package:lensora/widgets/app_inputs.dart';
import 'package:lensora/widgets/app_motion.dart';
import 'package:lensora/widgets/preauth_chrome.dart';

/// M08 — Profil Mitra (Tab 4).
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _pickAndUploadAvatar(BuildContext context, WidgetRef ref) async {
    final result = await DeviceFilePicker.pickProfilePhoto();
    if (!context.mounted) return;
    if (result.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.error!)),
      );
      return;
    }
    final bytes = result.file?.bytes;
    if (bytes == null || bytes.isEmpty) return;

    ref.read(mitraSessionProvider.notifier).updateProfilePhoto(bytes);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Foto profil berhasil diperbarui.')),
    );
  }

  void _onAvatarTap(
    BuildContext context,
    WidgetRef ref, {
    required bool hasPhoto,
  }) {
    if (!hasPhoto) {
      _pickAndUploadAvatar(context, ref);
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Foto Profil', style: AppTypography.headingSection()),
              const SizedBox(height: AppSpacing.md),
              FixxButton(
                label: 'Ganti Foto dari Perangkat',
                variant: FixxButtonVariant.outline,
                pill: true,
                leading: const Icon(
                  Icons.photo_library_outlined,
                  size: 18,
                  color: AppColors.textPrimary,
                ),
                onPressed: () {
                  Navigator.of(sheetCtx).pop();
                  _pickAndUploadAvatar(context, ref);
                },
              ),
              const SizedBox(height: AppSpacing.xs),
              FixxButton(
                label: 'Hapus Foto Profil',
                variant: FixxButtonVariant.destructiveText,
                pill: true,
                onPressed: () {
                  Navigator.of(sheetCtx).pop();
                  ref.read(mitraSessionProvider.notifier).removeProfilePhoto();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Foto profil dihapus.')),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmLogout(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text('Keluar dari Akun?', style: AppTypography.headingSection()),
        content: Text(
          'Anda perlu masuk kembali untuk menerima notifikasi pesanan dan mengatur jadwal.',
          style: AppTypography.bodyMedium(),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: Text(
              'Batal',
              style: AppTypography.bodySmall(
                weight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogCtx).pop();
              ref.read(mitraSessionProvider.notifier).signOut();
              context.go('/welcome');
            },
            child: Text(
              'Keluar',
              style: AppTypography.bodySmall(
                color: AppColors.dangerFg,
                weight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(mitraSessionProvider);
    final profile = session.profile;
    final wallet = ref.watch(walletProvider);
    final orders = ref.watch(ordersProvider);
    final feedbacks = ref.watch(feedbacksProvider);
    final unreadChats = ref.watch(unreadChatsCountProvider);

    final activeOrdersCount = orders
        .where(
          (o) =>
              o.status == OrderStatus.dpPaid ||
              o.status == OrderStatus.onShoot ||
              o.status == OrderStatus.editing ||
              o.status == OrderStatus.previewReady,
        )
        .length;
    final activeComplaints = feedbacks
        .where(
          (f) =>
              f.jenis == FeedbackType.complaint &&
              (f.status == FeedbackStatus.open ||
                  f.status == FeedbackStatus.inReview),
        )
        .length;
    final activeGearCount =
        profile.daftarPeralatan.where((g) => g.aktif).length;
    final cityShort = profile.kota.isEmpty
        ? 'Indonesia'
        : profile.kota.split(',').first.trim();
    final studioName = profile.namaUsaha.isEmpty
        ? session.user.nama
        : profile.namaUsaha;
    final serviceLabel = switch (profile.jenisLayanan) {
      ServiceType.foto => 'Fotografi',
      ServiceType.video => 'Videografi',
      ServiceType.keduanya => 'Fotografi & Videografi',
    };

    return Scaffold(
      backgroundColor: AppColors.bgSurfaceSoft,
      body: Stack(
        children: <Widget>[
          const Positioned(
            top: -80,
            right: -70,
            child: MinimalismAmbientAura(
              diameter: 240,
              color: AppColors.warnBg,
              peakOpacity: 0.72,
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenHorizontal,
                vertical: AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Semantics(
                          header: true,
                          child:
                              Text('Profil', style: AppTypography.headingH2()),
                        ),
                      ),
                      InkWell(
                        onTap: () => context.push('/profil/edit'),
                        borderRadius: BorderRadius.circular(AppRadius.full),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minHeight: AppSpacing.minTouchTarget,
                            minWidth: AppSpacing.minTouchTarget,
                          ),
                          child: Center(
                            widthFactor: 1.0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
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
                                'Edit Profil',
                                style: AppTypography.bodySmall(
                                  color: AppColors.emerald,
                                  weight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Identitas Mitra (tap avatar untuk unggah / ganti foto profil)
                  FixxFadeSlideIn(
                    child: Row(
                      children: <Widget>[
                        _ProfileAvatarPicker(
                          avatarBytes: profile.avatarBytes,
                          avatarAsset: profile.avatarAsset,
                          studioName: studioName,
                          onTap: () => _onAvatarTap(
                            context,
                            ref,
                            hasPhoto: profile.avatarBytes != null ||
                                (profile.avatarAsset != null &&
                                    profile.avatarAsset!.isNotEmpty),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                studioName,
                                style: AppTypography.headingSection(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '$cityShort • $serviceLabel',
                                style: AppTypography.bodySmall(),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              FixxStatusBadge(
                                label: 'Status ${profile.statusSanksi.label}',
                                tone: profile.statusSanksi ==
                                        SanctionStatus.normal
                                    ? FixxBadgeTone.emerald
                                    : FixxBadgeTone.warning,
                                showDot: true,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // Profile Summary Strip (3 metrik dipisah 1x28px #DCE1E6)
                  FixxFadeSlideIn(
                    delay: const Duration(milliseconds: 60),
                    child: Container(
                      padding:
                          const EdgeInsets.symmetric(vertical: AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.borderControl),
                      ),
                      child: Row(
                        children: <Widget>[
                          _MetricCell(
                            value: '$activeOrdersCount',
                            label: 'Order Aktif',
                          ),
                          Container(
                            width: 1,
                            height: 28,
                            color: AppColors.hairline,
                          ),
                          _MetricCell(
                            value: profile.ratingRata2.toStringAsFixed(1),
                            label: 'Rating',
                            showStar: true,
                          ),
                          Container(
                            width: 1,
                            height: 28,
                            color: AppColors.hairline,
                          ),
                          _MetricCell(
                            value: AppFormatters.rupiahCompact(
                              wallet.saldoSiapTarik,
                            ),
                            label: 'Saldo Cair',
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // 5 Menu Utama Profil (minimalism.figcraft, tanpa Ketentuan & Kepatuhan)
                  FixxFadeSlideIn(
                    delay: const Duration(milliseconds: 110),
                    child: FixxCard(
                      style: FixxCardStyle.outlined,
                      radius: 18,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      child: Column(
                        children: <Widget>[
                          _ProfileMenuRow(
                            icon: Icons.account_balance_wallet_outlined,
                            label: 'Dompet & Pencairan Dana',
                            trailingText:
                                AppFormatters.rupiah(wallet.saldoSiapTarik),
                            trailingHighlight: true,
                            onTap: () => context.push('/dompet'),
                          ),
                          const Divider(),
                          _ProfileMenuRow(
                            icon: Icons.chat_bubble_outline_rounded,
                            label: 'Chat Klien',
                            trailingText: unreadChats > 0
                                ? '$unreadChats baru'
                                : 'Lihat pesan',
                            trailingHighlight: unreadChats > 0,
                            onTap: () => context.push('/chat'),
                          ),
                          const Divider(),
                          _ProfileMenuRow(
                            icon: Icons.star_outline_rounded,
                            label: 'Ulasan & Keluhan',
                            trailingText:
                                '${profile.ratingRata2.toStringAsFixed(1)} • $activeComplaints aktif',
                            onTap: () => context.push('/ulasan-keluhan'),
                          ),
                          const Divider(),
                          _ProfileMenuRow(
                            icon: Icons.camera_alt_outlined,
                            label: 'Peralatan Kerja (Gear)',
                            trailingText: '$activeGearCount aktif',
                            onTap: () => context.push('/peralatan'),
                          ),
                          const Divider(),
                          _ProfileMenuRow(
                            icon: Icons.notifications_none_rounded,
                            label: 'Notifikasi',
                            trailingText: 'Pengingat H-1',
                            onTap: () => context.push('/notifikasi'),
                          ),
                          const Divider(),
                          _ProfileMenuRow(
                            icon: Icons.verified_user_outlined,
                            label: 'Keamanan & Privasi',
                            trailingText: profile.pendingBankChange != null
                                ? 'Re-verifikasi'
                                : 'UU PDP',
                            trailingHighlight:
                                profile.pendingBankChange != null,
                            onTap: () => context.push('/profil/keamanan'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  FixxFadeSlideIn(
                    delay: const Duration(milliseconds: 160),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                        border: Border.all(color: AppColors.borderControl),
                      ),
                      child: FixxButton(
                        label: 'Keluar dari Akun',
                        variant: FixxButtonVariant.destructiveText,
                        pill: true,
                        onPressed: () => _confirmLogout(context, ref),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileAvatarPicker extends StatelessWidget {
  const _ProfileAvatarPicker({
    required this.avatarBytes,
    required this.avatarAsset,
    required this.studioName,
    required this.onTap,
  });

  final Uint8List? avatarBytes;
  final String? avatarAsset;
  final String studioName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasBytes = avatarBytes != null && avatarBytes!.isNotEmpty;
    final hasAsset = avatarAsset != null && avatarAsset!.isNotEmpty;
    final hasPhoto = hasBytes || hasAsset;

    Widget avatarContent;
    if (hasBytes) {
      avatarContent = Image.memory(
        avatarBytes!,
        width: 58,
        height: 58,
        fit: BoxFit.cover,
        semanticLabel: 'Foto profil $studioName',
      );
    } else if (hasAsset) {
      avatarContent = Image.asset(
        avatarAsset!,
        width: 58,
        height: 58,
        fit: BoxFit.cover,
        semanticLabel: 'Foto profil $studioName',
        errorBuilder: (_, _, _) => _emptyAvatar(),
      );
    } else {
      avatarContent = _emptyAvatar();
    }

    return Semantics(
      button: true,
      label: hasPhoto ? 'Ubah foto profil' : 'Unggah foto profil',
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 60,
          height: 60,
          child: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.bgSurfaceSoft,
                  border: Border.all(
                    color: hasPhoto
                        ? AppColors.hairline
                        : AppColors.borderControl,
                  ),
                ),
                child: ClipOval(child: avatarContent),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: AppColors.emerald,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.white, width: 2),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.camera_alt_outlined,
                    size: 11,
                    color: AppColors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyAvatar() {
    return Container(
      width: 58,
      height: 58,
      color: AppColors.bgSurfaceSoft,
      alignment: Alignment.center,
      child: const Icon(
        Icons.person_outline_rounded,
        size: 26,
        color: AppColors.textMuted,
      ),
    );
  }
}

class _MetricCell extends StatelessWidget {
  const _MetricCell({
    required this.value,
    required this.label,
    this.showStar = false,
  });

  final String value;
  final String label;
  final bool showStar;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: MergeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (showStar) ...<Widget>[
                  const Icon(
                    Icons.star_rounded,
                    size: 15,
                    color: AppColors.starAmber,
                  ),
                  const SizedBox(width: 2),
                ],
                Flexible(
                  child: Text(
                    value,
                    style: AppTypography.priceHighlight(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: AppTypography.captionMicro(
                color: AppColors.textSecondary,
                weight: FontWeight.w500,
                tabular: false,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileMenuRow extends StatelessWidget {
  const _ProfileMenuRow({
    required this.icon,
    required this.label,
    required this.trailingText,
    required this.onTap,
    this.trailingHighlight = false,
  });

  final IconData icon;
  final String label;
  final String trailingText;
  final VoidCallback onTap;
  final bool trailingHighlight;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Row(
          children: <Widget>[
            Icon(icon, size: 18, color: AppColors.textSecondary),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                label,
                style: AppTypography.bodyMain(
                  weight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              trailingText,
              style: AppTypography.bodySmall(
                color: trailingHighlight
                    ? AppColors.emerald
                    : AppColors.textMuted,
                weight: trailingHighlight ? FontWeight.w600 : FontWeight.w500,
                tabular: true,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.chevron_right_rounded,
              size: 16,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

/// M08E — Edit Profil Usaha & Ubah Rekening Pencairan.
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  static const List<String> _bankOptions = <String>[
    'BCA',
    'BRI',
    'BNI',
    'Mandiri',
    'BSI',
    'CIMB Niaga',
    'Bank Permata',
    'Bank Danamon',
    'Bank Jago',
    'SeaBank',
    'OCBC NISP',
    'Bank Mega',
  ];

  late final TextEditingController _studioCtrl;
  late final TextEditingController _kotaCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _rekCtrl;
  late final TextEditingController _ownerCtrl;
  late ServiceType _serviceType;
  String? _selectedBank;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final session = ref.read(mitraSessionProvider);
    final p = session.profile;
    _studioCtrl = TextEditingController(text: p.namaUsaha);
    _kotaCtrl = TextEditingController(text: p.kota);
    _descCtrl = TextEditingController(text: p.deskripsi);
    _phoneCtrl = TextEditingController(text: session.user.noHp);
    _rekCtrl = TextEditingController(text: p.noRekening);
    _ownerCtrl = TextEditingController(text: p.atasNamaRekening);
    _serviceType = p.jenisLayanan;
    _selectedBank = p.namaBank.isNotEmpty ? p.namaBank : null;
  }

  @override
  void dispose() {
    _studioCtrl.dispose();
    _kotaCtrl.dispose();
    _descCtrl.dispose();
    _phoneCtrl.dispose();
    _rekCtrl.dispose();
    _ownerCtrl.dispose();
    super.dispose();
  }

  void _openBankSelector() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetCtx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(sheetCtx).size.height * 0.62,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.xl,
                  AppSpacing.screenHorizontal,
                  AppSpacing.sm,
                ),
                child: Text(
                  'Pilih Bank Pencairan',
                  style: AppTypography.headingSection(),
                ),
              ),
              const Divider(),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _bankOptions.length,
                  separatorBuilder: (_, _) => const Divider(
                    indent: AppSpacing.screenHorizontal,
                    endIndent: AppSpacing.screenHorizontal,
                  ),
                  itemBuilder: (_, idx) {
                    final bank = _bankOptions[idx];
                    final selected = _selectedBank == bank;
                    return InkWell(
                      onTap: () {
                        setState(() => _selectedBank = bank);
                        Navigator.of(sheetCtx).pop();
                      },
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 52),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.screenHorizontal,
                          ),
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  bank,
                                  style: AppTypography.bodyMain(
                                    color: selected
                                        ? AppColors.emerald
                                        : AppColors.textPrimary,
                                    weight: selected
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                  ),
                                ),
                              ),
                              if (selected)
                                const Icon(
                                  Icons.check_rounded,
                                  size: 20,
                                  color: AppColors.emerald,
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (_studioCtrl.text.trim().isEmpty || _kotaCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nama usaha dan kota operasional wajib diisi.'),
        ),
      );
      return;
    }
    if (_selectedBank == null ||
        _rekCtrl.text.trim().isEmpty ||
        _ownerCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lengkapi bank, nomor rekening, dan nama pemilik.'),
        ),
      );
      return;
    }

    setState(() => _saving = true);
    if (AppEnvironment.isRemoteBackendEnabled) {
      await Future<void>.delayed(const Duration(milliseconds: 220));
    }
    if (!mounted) return;

    final currentProfile = ref.read(mitraSessionProvider).profile;
    final currentUser = ref.read(mitraSessionProvider).user;
    final hasExistingBank = currentProfile.noRekening.trim().isNotEmpty;
    final bankChanged = hasExistingBank &&
        (_selectedBank != currentProfile.namaBank ||
            _rekCtrl.text.trim() != currentProfile.noRekening.trim() ||
            _ownerCtrl.text.trim() != currentProfile.atasNamaRekening.trim());

    ref.read(mitraSessionProvider.notifier).updateProfileAndBank(
          namaUsaha: _studioCtrl.text,
          kota: _kotaCtrl.text,
          jenisLayanan: _serviceType,
          deskripsi: _descCtrl.text,
          noHp: _phoneCtrl.text,
          // Rekening lama tetap terkunci sampai OTP + persetujuan Admin bila berubah pasca-KYC.
          namaBank: bankChanged ? currentProfile.namaBank : _selectedBank!,
          noRekening:
              bankChanged ? currentProfile.noRekening : _rekCtrl.text,
          atasNamaRekening: bankChanged
              ? currentProfile.atasNamaRekening
              : _ownerCtrl.text,
        );

    if (bankChanged) {
      final target = Uri.encodeComponent(
        _phoneCtrl.text.trim().isNotEmpty
            ? _phoneCtrl.text.trim()
            : currentUser.email,
      );
      final bank = Uri.encodeComponent(_selectedBank!);
      final rek = Uri.encodeComponent(_rekCtrl.text.trim());
      final owner = Uri.encodeComponent(_ownerCtrl.text.trim());
      context.pushReplacement(
        '/otp?purpose=CHANGE_BANK&target=$target&bank=$bank&rekening=$rek&owner=$owner',
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profil usaha & data rekening berhasil diperbarui.'),
      ),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgCanvas,
      appBar: const FixxAppBar(
        title: 'Edit Profil & Rekening',
        subtitle: 'Data tampil di katalog Web Klien',
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontal,
            vertical: AppSpacing.xl,
          ),
          child: FixxFadeSlideIn(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Profil Usaha', style: AppTypography.headingSection()),
                const SizedBox(height: AppSpacing.md),
                FixxTextField(
                  label: 'Nama Usaha / Studio',
                  controller: _studioCtrl,
                  hintText: 'Contoh: Rizky Pratama Studio',
                  showIdleBorder: true,
                ),
                const SizedBox(height: AppSpacing.lg),
                FixxTextField(
                  label: 'Kota Operasional',
                  controller: _kotaCtrl,
                  hintText: 'Contoh: Bandung, Jawa Barat',
                  showIdleBorder: true,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Jenis Layanan',
                  style: AppTypography.bodySmall(
                    color: AppColors.textPrimary,
                    weight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  children: ServiceType.values.map((s) {
                    return FixxFilterChip(
                      label: s.label,
                      selected: _serviceType == s,
                      onTap: () => setState(() => _serviceType = s),
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSpacing.lg),
                FixxTextField(
                  label: 'Deskripsi Usaha',
                  controller: _descCtrl,
                  hintText: 'Ceritakan layanan dan spesialisasi Anda...',
                  maxLines: 3,
                  minLines: 2,
                  showIdleBorder: true,
                ),
                const SizedBox(height: AppSpacing.lg),
                FixxTextField(
                  label: 'Nomor WhatsApp',
                  controller: _phoneCtrl,
                  hintText: '+62 812 xxxx xxxx',
                  keyboardType: TextInputType.phone,
                  tabularNumbers: true,
                  showIdleBorder: true,
                ),
                const SizedBox(height: AppSpacing.xl),
                const Divider(),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  'Rekening Pencairan',
                  style: AppTypography.headingSection(),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Pastikan data rekening aktif untuk pencairan dana pesanan.',
                  style: AppTypography.bodySmall(),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Bank Tujuan',
                  style: AppTypography.bodySmall(
                    color: AppColors.textPrimary,
                    weight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Semantics(
                  button: true,
                  label: _selectedBank == null
                      ? 'Pilih Bank Tujuan'
                      : 'Bank Tujuan $_selectedBank',
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: _openBankSelector,
                      borderRadius: BorderRadius.circular(AppRadius.control),
                      child: Ink(
                        height: 48,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                        ),
                        decoration: BoxDecoration(
                          color: _selectedBank != null
                              ? AppColors.white
                              : AppColors.inputIdleBg,
                          borderRadius:
                              BorderRadius.circular(AppRadius.control),
                          border: Border.all(
                            color: AppColors.borderControl,
                          ),
                        ),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                _selectedBank ?? 'Pilih Bank',
                                style: AppTypography.bodyMain(
                                  color: _selectedBank != null
                                      ? AppColors.textPrimary
                                      : AppColors.textMuted,
                                  weight: _selectedBank != null
                                      ? FontWeight.w500
                                      : FontWeight.w400,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 20,
                              color: AppColors.textMuted,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                FixxTextField(
                  label: 'Nomor Rekening',
                  controller: _rekCtrl,
                  hintText: 'Contoh: 847201944821',
                  keyboardType: TextInputType.number,
                  tabularNumbers: true,
                  showIdleBorder: true,
                ),
                const SizedBox(height: AppSpacing.lg),
                FixxTextField(
                  label: 'Nama Pemilik Rekening',
                  controller: _ownerCtrl,
                  hintText: 'Masukkan nama pemilik rekening',
                  showIdleBorder: true,
                ),
                const SizedBox(height: AppSpacing.xxl),
                FixxButton(
                  label: 'Simpan Perubahan',
                  pill: true,
                  isLoading: _saving,
                  onPressed: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// M11 — Daftar Peralatan Kerja (Gear) — CRUD + filter `Semua | Kamera | Lensa | Lighting`.
class GearScreen extends ConsumerStatefulWidget {
  const GearScreen({super.key});

  @override
  ConsumerState<GearScreen> createState() => _GearScreenState();
}

class _GearScreenState extends ConsumerState<GearScreen> {
  GearCategory? _selectedCategory;

  void _openGearEditor({GearItem? existing}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _GearEditorSheet(
        existing: existing,
        onSave: (nama, kategori, spesifikasi) {
          final notifier = ref.read(mitraSessionProvider.notifier);
          if (existing == null) {
            notifier.addGear(
              nama: nama,
              kategori: kategori,
              spesifikasi:
                  spesifikasi.isEmpty ? 'Peralatan Produksi' : spesifikasi,
            );
          } else {
            notifier.updateGear(
              existing.copyWith(
                nama: nama,
                kategori: kategori,
                spesifikasi: spesifikasi,
              ),
            );
          }
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Daftar peralatan diperbarui & disinkronkan ke Web Klien.',
              ),
            ),
          );
        },
        onDelete: existing == null
            ? null
            : () =>
                ref.read(mitraSessionProvider.notifier).deleteGear(existing.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gears = ref.watch(mitraSessionProvider).profile.daftarPeralatan;
    final filtered = _selectedCategory == null
        ? gears
        : gears.where((g) => g.kategori == _selectedCategory).toList();

    return Scaffold(
      backgroundColor: AppColors.bgSurfaceSoft,
      appBar: FixxAppBar(
        title: 'Peralatan Kerja',
        trailing: InkWell(
          onTap: _openGearEditor,
          borderRadius: BorderRadius.circular(AppRadius.mini),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSpacing.minTouchTarget,
              minWidth: AppSpacing.minTouchTarget,
            ),
            child: Center(
              widthFactor: 1.0,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  '+ Tambah',
                  style: AppTypography.labelButton(color: AppColors.emerald),
                ),
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontal,
            vertical: AppSpacing.lg,
          ),
          children: <Widget>[
            Text(
              'Item aktif tampil di profil Web Klien.',
              style: AppTypography.bodySmall(),
            ),
            const SizedBox(height: AppSpacing.sm),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: <Widget>[
                  FixxFilterChip(
                    label: 'Semua',
                    selected: _selectedCategory == null,
                    onTap: () => setState(() => _selectedCategory = null),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  ...GearCategory.values.map(
                    (cat) => Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.xs),
                      child: FixxFilterChip(
                        label: cat.label,
                        selected: _selectedCategory == cat,
                        onTap: () => setState(() => _selectedCategory = cat),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            ...filtered.map((gear) {
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: FixxCard(
                  style: FixxCardStyle.outlined,
                  onTap: () => _openGearEditor(existing: gear),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.sm,
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(gear.nama, style: AppTypography.cardTitle()),
                            const SizedBox(height: 2),
                            Text(
                              '${gear.kategori.label} • ${gear.spesifikasi}',
                              style: AppTypography.bodySmall(
                                
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: gear.aktif,
                        onChanged: (_) => ref
                            .read(mitraSessionProvider.notifier)
                            .toggleGearActive(gear.id),
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: AppSpacing.xl),
            FixxButton(
              label: 'Tambah Peralatan',
              pill: true,
              onPressed: _openGearEditor,
            ),
          ],
        ),
      ),
    );
  }
}

class _GearEditorSheet extends StatefulWidget {
  const _GearEditorSheet({
    required this.existing,
    required this.onSave,
    this.onDelete,
  });

  final GearItem? existing;
  final void Function(String nama, GearCategory kategori, String spesifikasi)
      onSave;
  final VoidCallback? onDelete;

  @override
  State<_GearEditorSheet> createState() => _GearEditorSheetState();
}

class _GearEditorSheetState extends State<_GearEditorSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _specCtrl;
  late GearCategory _category;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.existing?.nama ?? '');
    _specCtrl = TextEditingController(text: widget.existing?.spesifikasi ?? '');
    _category = widget.existing?.kategori ?? GearCategory.kamera;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _specCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final existing = widget.existing;
    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.screenHorizontal,
        right: AppSpacing.screenHorizontal,
        top: AppSpacing.xl,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.xxl,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              existing == null
                  ? 'Tambah Peralatan Kerja'
                  : 'Ubah Peralatan Kerja',
              style: AppTypography.headingSection(),
            ),
            const SizedBox(height: AppSpacing.md),
            FixxTextField(
              label: 'Nama Peralatan',
              controller: _nameCtrl,
              hintText: 'Contoh: Sony FX3 Cinema Line',
              errorText: _errorText,
              showIdleBorder: true,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Kategori',
              style: AppTypography.bodySmall(
                color: AppColors.textPrimary,
                weight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              children: GearCategory.values.map((c) {
                return FixxFilterChip(
                  label: c.label,
                  selected: _category == c,
                  onTap: () => setState(() => _category = c),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.md),
            FixxTextField(
              label: 'Spesifikasi Singkat',
              controller: _specCtrl,
              hintText: 'Contoh: Full-Frame 4K120p Video',
              showIdleBorder: true,
            ),
            const SizedBox(height: AppSpacing.xl),
            FixxButton(
              label: 'Simpan Peralatan',
              pill: true,
              onPressed: () {
                final nama = _nameCtrl.text.trim();
                if (nama.isEmpty) {
                  setState(() => _errorText = 'Nama peralatan wajib diisi.');
                  return;
                }
                final spec = _specCtrl.text.trim();
                Navigator.of(context).pop();
                widget.onSave(nama, _category, spec);
              },
            ),
            if (widget.onDelete != null) ...<Widget>[
              const SizedBox(height: AppSpacing.xs),
              FixxButton(
                label: 'Hapus Peralatan',
                variant: FixxButtonVariant.destructiveText,
                pill: true,
                onPressed: () {
                  Navigator.of(context).pop();
                  widget.onDelete!();
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

enum _FeedbackFilter { semua, ulasan, keluhan }

/// M08C — Ulasan & Keluhan Terpadu (`ULASAN_KELUHAN`).
class ReviewsComplaintsScreen extends ConsumerStatefulWidget {
  const ReviewsComplaintsScreen({super.key});

  @override
  ConsumerState<ReviewsComplaintsScreen> createState() =>
      _ReviewsComplaintsScreenState();
}

class _ReviewsComplaintsScreenState
    extends ConsumerState<ReviewsComplaintsScreen> {
  _FeedbackFilter _filter = _FeedbackFilter.semua;

  void _openComplaintActionSheet(OrderFeedback feedback) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ComplaintReplySheet(
        kodePesanan: feedback.kodePesanan,
        onSubmit: (reply) {
          ref.read(feedbacksProvider.notifier).replyComplaint(
                idFeedback: feedback.idFeedback,
                reply: reply,
              );
          if (!mounted) return;
          context.push('/pesanan/${feedback.idPemesanan}/unggah-hasil');
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(mitraSessionProvider).profile;
    final allItems = ref.watch(feedbacksProvider);
    final activeComplaintCount = allItems
        .where(
          (f) =>
              f.jenis == FeedbackType.complaint &&
              (f.status == FeedbackStatus.open ||
                  f.status == FeedbackStatus.inReview),
        )
        .length;

    final filtered = allItems.where((f) {
      return switch (_filter) {
        _FeedbackFilter.semua => true,
        _FeedbackFilter.ulasan => f.jenis == FeedbackType.review,
        _FeedbackFilter.keluhan => f.jenis == FeedbackType.complaint,
      };
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.bgSurfaceSoft,
      appBar: const FixxAppBar(title: 'Ulasan & Keluhan'),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontal,
            vertical: AppSpacing.xl,
          ),
          children: <Widget>[
            // Ringkasan Rating & Keluhan Aktif
            FixxCard(
              style: FixxCardStyle.outlined,
              radius: 18,
              child: Row(
                children: <Widget>[
                  const Icon(
                    Icons.star_rounded,
                    size: 28,
                    color: AppColors.starAmber,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    profile.ratingRata2.toStringAsFixed(1),
                    style: AppTypography.displayH1(),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      '${profile.totalUlasan} ulasan • $activeComplaintCount keluhan aktif',
                      style: AppTypography.bodyMedium(
                        weight: FontWeight.w500,
                        tabular: true,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // 3 Filter Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: <Widget>[
                  FixxFilterChip(
                    label: 'Semua',
                    selected: _filter == _FeedbackFilter.semua,
                    onTap: () => setState(() => _filter = _FeedbackFilter.semua),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  FixxFilterChip(
                    label: 'Ulasan',
                    selected: _filter == _FeedbackFilter.ulasan,
                    onTap: () =>
                        setState(() => _filter = _FeedbackFilter.ulasan),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  FixxFilterChip(
                    label: 'Keluhan / Revisi',
                    selected: _filter == _FeedbackFilter.keluhan,
                    onTap: () =>
                        setState(() => _filter = _FeedbackFilter.keluhan),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            ...filtered.map((item) {
              if (item.jenis == FeedbackType.complaint) {
                final resolved = item.status == FeedbackStatus.resolvedMitra ||
                    item.status == FeedbackStatus.resolvedRefund;
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: FixxCard(
                    style: resolved
                        ? FixxCardStyle.outlined
                        : FixxCardStyle.danger,
                    radius: 18,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: FixxStatusBadge(
                                  label: resolved
                                      ? 'Revisi Ditanggapi Mitra'
                                      : 'Keluhan / Revisi • Mediasi Aktif',
                                  tone: resolved
                                      ? FixxBadgeTone.emerald
                                      : FixxBadgeTone.danger,
                                  showDot: true,
                                ),
                              ),
                            ),
                            Text(
                              item.kodePesanan,
                              style: AppTypography.captionMicro(
                                
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          '${item.namaPelanggan} • ${item.namaPaket}',
                          style: AppTypography.cardTitle(),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(item.isiPesan, style: AppTypography.bodyMedium()),
                        if (item.balasanMitra != null) ...<Widget>[
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'Balasan Anda: ${item.balasanMitra}',
                            style: AppTypography.bodySmall(
                              color: AppColors.emeraldDeep,
                              weight: FontWeight.w500,
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.md),
                        FixxButton(
                          label: 'Balas & Unggah Revisi',
                          variant: FixxButtonVariant.secondaryInk,
                          compact: true,
                          pill: true,
                          onPressed: () => _openComplaintActionSheet(item),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: FixxCard(
                  style: FixxCardStyle.outlined,
                  radius: 18,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          const Icon(
                            Icons.star_rounded,
                            size: 16,
                            color: AppColors.starAmber,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${item.penilaian?.toStringAsFixed(1) ?? '5.0'} • ${item.namaPelanggan}',
                              style: AppTypography.cardTitle(),
                            ),
                          ),
                          Text(
                            item.kodePesanan,
                            style: AppTypography.captionMicro(
                              
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(item.isiPesan, style: AppTypography.bodyMedium()),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '${AppFormatters.dateShort(item.createdAt)} • ${item.namaPaket}',
                        style: AppTypography.bodySmall(
                          color: AppColors.textMuted,
                          tabular: true,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _ComplaintReplySheet extends StatefulWidget {
  const _ComplaintReplySheet({
    required this.kodePesanan,
    required this.onSubmit,
  });

  final String kodePesanan;
  final ValueChanged<String> onSubmit;

  @override
  State<_ComplaintReplySheet> createState() => _ComplaintReplySheetState();
}

class _ComplaintReplySheetState extends State<_ComplaintReplySheet> {
  late final TextEditingController _replyCtrl;

  @override
  void initState() {
    super.initState();
    _replyCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _replyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.screenHorizontal,
        right: AppSpacing.screenHorizontal,
        top: AppSpacing.xl,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.xxl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Balas Mediasi ${widget.kodePesanan}',
            style: AppTypography.headingSection(),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Kirim balasan ke klien & Admin lalu unggah pratinjau revisi.',
            style: AppTypography.bodySmall(),
          ),
          const SizedBox(height: AppSpacing.md),
          FixxTextField(
            label: 'Balasan Mitra',
            controller: _replyCtrl,
            hintText: 'Tulis tanggapan dan rencana revisi untuk klien...',
            maxLines: 3,
            minLines: 2,
            showIdleBorder: true,
          ),
          const SizedBox(height: AppSpacing.lg),
          FixxButton(
            label: 'Kirim Balasan & Buka Unggah Revisi',
            pill: true,
            onPressed: () {
              final reply = _replyCtrl.text;
              Navigator.of(context).pop();
              widget.onSubmit(reply);
            },
          ),
        ],
      ),
    );
  }
}
