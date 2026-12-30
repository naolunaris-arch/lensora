import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lensora/models/entities.dart';
import 'package:lensora/models/enums.dart';
import 'package:lensora/models/order_state_machine.dart';
import 'package:lensora/providers/mitra_providers.dart';
import 'package:lensora/repositories/mock_mitra_repository.dart';
import 'package:lensora/services/lensora_api_client.dart';
import 'package:lensora/theme/app_colors.dart';
import 'package:lensora/theme/app_spacing.dart';
import 'package:lensora/theme/app_typography.dart';
import 'package:lensora/utils/device_file_picker.dart';
import 'package:lensora/widgets/app_buttons.dart';
import 'package:lensora/widgets/app_components.dart';
import 'package:lensora/widgets/app_inputs.dart';
import 'package:lensora/widgets/app_motion.dart';
import 'package:lensora/widgets/preauth_chrome.dart';
import 'package:lensora/widgets/watermark_photo.dart';

/// M02A — Verifikasi 1/4: Profil Usaha, Kota, Jenis Layanan & Peralatan Utama (`minimalism.figcraft`).
class KycStep1Screen extends ConsumerStatefulWidget {
  const KycStep1Screen({super.key});

  @override
  ConsumerState<KycStep1Screen> createState() => _KycStep1ScreenState();
}

class _KycStep1ScreenState extends ConsumerState<KycStep1Screen> {
  late final TextEditingController _studioCtrl;
  late final TextEditingController _kotaCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _gearCtrl;
  late ServiceType _selectedService;
  String? _studioErr;
  String? _kotaErr;

  @override
  void initState() {
    super.initState();
    final p = ref.read(mitraSessionProvider).profile;
    _studioCtrl = TextEditingController(text: p.namaUsaha);
    _kotaCtrl = TextEditingController(text: p.kota);
    _descCtrl = TextEditingController(text: p.deskripsi);
    _gearCtrl = TextEditingController(text: p.peralatanUtamaRingkas);
    _selectedService = p.jenisLayanan;
  }

  @override
  void dispose() {
    _studioCtrl.dispose();
    _kotaCtrl.dispose();
    _descCtrl.dispose();
    _gearCtrl.dispose();
    super.dispose();
  }

  void _next() {
    setState(() {
      _studioErr = _studioCtrl.text.trim().isEmpty
          ? 'Nama usaha atau studio wajib diisi.'
          : null;
      _kotaErr = _kotaCtrl.text.trim().isEmpty
          ? 'Kota operasional wajib diisi.'
          : null;
    });
    if (_studioErr != null || _kotaErr != null) return;

    ref.read(mitraSessionProvider.notifier).updateKycStep1(
          namaUsaha: _studioCtrl.text,
          kota: _kotaCtrl.text,
          jenisLayanan: _selectedService,
          deskripsi: _descCtrl.text,
          peralatanUtama: _gearCtrl.text,
        );
    context.push('/kyc/step2');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgCanvas,
      appBar: MinimalismPreAuthAppBar(
        title: 'Verifikasi Mitra',
        kycStep: 1,
        trailing: Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Text(
            '1/4',
            style: AppTypography.bodySmall(
              color: AppColors.emeraldDeep,
              weight: FontWeight.w600,
              tabular: true,
            ),
          ),
        ),
      ),
      bottomNavigationBar: MinimalismStickyFooter(
        child: FixxButton(
          label: 'Lanjut ke Rekening',
          pill: true,
          onPressed: _next,
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 20, 28, 24),
          child: FixxFadeSlideIn(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const MinimalismStepKicker(text: 'Langkah 1 dari 4'),
                const SizedBox(height: 6),
                Semantics(
                  header: true,
                  child: Text(
                    'Profil Usaha & Peralatan',
                    style: AppTypography.headingH2(),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tampil di profil publik setelah akun disetujui.',
                  style: AppTypography.bodyMedium(
                    
                  ),
                ),
                const SizedBox(height: 22),
                FixxTextField(
                  label: 'Nama Usaha / Studio',
                  controller: _studioCtrl,
                  hintText: 'Contoh: Lensa Pagi Studio',
                  errorText: _studioErr,
                  showIdleBorder: true,
                ),
                const SizedBox(height: 16),
                FixxTextField(
                  label: 'Kota Operasional',
                  controller: _kotaCtrl,
                  hintText: 'Contoh: Bandung, Jawa Barat',
                  errorText: _kotaErr,
                  showIdleBorder: true,
                ),
                const SizedBox(height: 16),
                Text(
                  'Jenis Layanan',
                  style: AppTypography.bodySmall(
                    color: AppColors.textPrimary,
                    weight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: List<Widget>.generate(ServiceType.values.length, (i) {
                    final service = ServiceType.values[i];
                    final active = _selectedService == service;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: i < 2 ? 8 : 0),
                        child: Semantics(
                          button: true,
                          selected: active,
                          label: 'Jenis layanan ${service.label}',
                          child: InkWell(
                            onTap: () =>
                                setState(() => _selectedService = service),
                            borderRadius: BorderRadius.circular(20),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                minHeight: AppSpacing.minTouchTarget,
                              ),
                              child: Center(
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 160),
                                  height: 40,
                                  width: double.infinity,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: active
                                        ? AppColors.ink
                                        : AppColors.bgSurfaceSoft,
                                    borderRadius: BorderRadius.circular(20),
                                    border: active
                                        ? null
                                        : Border.all(
                                            color: AppColors.borderControl,
                                          ),
                                  ),
                                  child: Text(
                                    service.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.bodyMedium(
                                      color: active
                                          ? AppColors.white
                                          : AppColors.textSecondary,
                                      weight: active
                                          ? FontWeight.w600
                                          : FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 16),
                FixxTextField(
                  label: 'Deskripsi Usaha',
                  controller: _descCtrl,
                  hintText:
                      'Ceritakan gaya foto/video dan pengalaman Anda...',
                  maxLines: 3,
                  minLines: 2,
                  showIdleBorder: true,
                ),
                const SizedBox(height: 16),
                FixxTextField(
                  label: 'Peralatan Utama',
                  controller: _gearCtrl,
                  hintText: 'Contoh: Sony A7 IV, 24-70mm GM, Godox AD400',
                  showIdleBorder: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// M02B — Verifikasi 2/4: Rekening Pencairan (`Bank Tujuan`, `Nomor Rekening`,
/// dan `Nama Pemilik Rekening`, tanpa unggah berkas).
class KycStep2Screen extends ConsumerStatefulWidget {
  const KycStep2Screen({super.key});

  @override
  ConsumerState<KycStep2Screen> createState() => _KycStep2ScreenState();
}

class _KycStep2ScreenState extends ConsumerState<KycStep2Screen> {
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

  String? _selectedBank;
  late final TextEditingController _rekeningCtrl;
  late final TextEditingController _ownerCtrl;
  String? _validationBanner;

  @override
  void initState() {
    super.initState();
    final p = ref.read(mitraSessionProvider).profile;
    _selectedBank = p.namaBank.isNotEmpty ? p.namaBank : null;
    _rekeningCtrl = TextEditingController(text: p.noRekening);
    _ownerCtrl = TextEditingController(text: p.atasNamaRekening);
  }

  @override
  void dispose() {
    _rekeningCtrl.dispose();
    _ownerCtrl.dispose();
    super.dispose();
  }

  void _openBankSelector() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetCtx) {
        return SafeArea(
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
                    itemBuilder: (ctx, index) {
                      final bank = _bankOptions[index];
                      final selected = _selectedBank == bank;
                      return InkWell(
                        onTap: () {
                          setState(() {
                            _selectedBank = bank;
                            _validationBanner = null;
                          });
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
        );
      },
    );
  }

  void _next() {
    if (_selectedBank == null || _selectedBank!.isEmpty) {
      setState(() {
        _validationBanner = 'Pilih bank tujuan pencairan terlebih dahulu.';
      });
      return;
    }
    if (_rekeningCtrl.text.trim().isEmpty || _ownerCtrl.text.trim().isEmpty) {
      setState(() {
        _validationBanner =
            'Nomor rekening dan nama pemilik rekening wajib diisi.';
      });
      return;
    }

    ref.read(mitraSessionProvider.notifier).updateKycStep2(
          namaBank: _selectedBank!,
          noRekening: _rekeningCtrl.text,
          atasNamaRekening: _ownerCtrl.text,
        );
    context.push('/kyc/step3');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgCanvas,
      appBar: MinimalismPreAuthAppBar(
        title: 'Verifikasi Mitra',
        kycStep: 2,
        trailing: Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Text(
            '2/4',
            style: AppTypography.bodySmall(
              color: AppColors.emeraldDeep,
              weight: FontWeight.w600,
              tabular: true,
            ),
          ),
        ),
      ),
      bottomNavigationBar: MinimalismStickyFooter(
        child: FixxButton(
          label: 'Lanjut ke Portofolio',
          pill: true,
          onPressed: _next,
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 18, 28, 24),
          child: FixxFadeSlideIn(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const MinimalismStepKicker(text: 'Langkah 2 dari 4'),
                const SizedBox(height: 6),
                Semantics(
                  header: true,
                  child: Text(
                    'Rekening Pencairan',
                    style: AppTypography.headingH2(),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Digunakan untuk pencairan dana pesanan Anda.',
                  style: AppTypography.bodySmall(),
                ),
                const SizedBox(height: 22),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: _validationBanner == null
                      ? const SizedBox.shrink()
                      : Padding(
                          key: ValueKey<String>(_validationBanner!),
                          padding: const EdgeInsets.only(bottom: AppSpacing.md),
                          child: FixxCard(
                            style: FixxCardStyle.danger,
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: Row(
                              children: <Widget>[
                                const Icon(
                                  Icons.error_outline_rounded,
                                  size: 18,
                                  color: AppColors.dangerFg,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Text(
                                    _validationBanner!,
                                    style: AppTypography.bodySmall(
                                      color: AppColors.dangerFg,
                                      weight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                ),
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
                        height: AppSpacing.minTouchTarget,
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        decoration: BoxDecoration(
                          color: _selectedBank != null
                              ? AppColors.white
                              : AppColors.inputIdleBg,
                          borderRadius:
                              BorderRadius.circular(AppRadius.control),
                          border: Border.all(color: AppColors.borderControl),
                        ),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                _selectedBank ??
                                    'Pilih Bank (BCA, Mandiri, BRI, BNI...)',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.bodyMedium(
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
                const SizedBox(height: 16),
                FixxTextField(
                  label: 'Nomor Rekening',
                  controller: _rekeningCtrl,
                  hintText: 'Masukkan nomor rekening aktif',
                  keyboardType: TextInputType.number,
                  tabularNumbers: true,
                  showIdleBorder: true,
                ),
                const SizedBox(height: 16),
                FixxTextField(
                  label: 'Nama Pemilik Rekening',
                  controller: _ownerCtrl,
                  hintText: 'Masukkan nama pemilik rekening',
                  showIdleBorder: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// M02C — Verifikasi 3/4: Min. 3 Portofolio Karya Asli dari file perangkat
/// dengan pratinjau layar penuh, hapus karya, dan auto-watermark `LENSORA`.
class KycStep3Screen extends ConsumerWidget {
  const KycStep3Screen({super.key});

  Future<void> _pickPortfolioFromDevice(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final result = await DeviceFilePicker.pickPortfolioMedia();
    if (!context.mounted) return;

    if (result.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.error!)),
      );
      return;
    }

    final file = result.file;
    if (file == null) return;

    final item = PortfolioItem(
      idPortofolio: 'onb-${DateTime.now().millisecondsSinceEpoch}',
      idPenyedia: MockMitraRepository.mitraProfileId,
      idKategori: 'cat-karya',
      kategoriLabel: file.isVideo ? 'VIDEO' : 'KARYA',
      judul: file.cleanTitle,
      urlMedia: file.pathOrUri,
      urlWatermark: file.pathOrUri,
      jenisMedia: file.isVideo ? MediaType.video : MediaType.photo,
      createdAt: DateTime.now(),
      mediaBytes: file.bytes,
    );

    ref.read(mitraSessionProvider.notifier).addOnboardingPortfolio(item);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Karya "${file.cleanTitle}" (${file.formattedSize}) ditambahkan dengan auto-watermark.',
        ),
      ),
    );
  }

  void _showFullscreenPreview(
    BuildContext context,
    WidgetRef ref,
    PortfolioItem item,
  ) {
    showDialog<void>(
      context: context,
      builder: (dialogCtx) => Dialog(
        insetPadding: const EdgeInsets.all(AppSpacing.lg),
        backgroundColor: AppColors.white,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              WatermarkPhoto(
                assetPath: item.urlWatermark,
                imageBytes: item.mediaBytes,
                isVideo: item.jenisMedia == MediaType.video,
                semanticLabel: 'Pratinjau penuh ${item.judul}',
                categoryBadge: item.kategoriLabel.toUpperCase(),
                height: 280,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(item.judul, style: AppTypography.headingSection()),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: <Widget>[
                  Expanded(
                    child: FixxButton(
                      label: 'Hapus Karya',
                      variant: FixxButtonVariant.outline,
                      compact: true,
                      onPressed: () {
                        ref
                            .read(mitraSessionProvider.notifier)
                            .removeOnboardingPortfolio(item.idPortofolio);
                        Navigator.of(dialogCtx).pop();
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: FixxButton(
                      label: 'Tutup',
                      variant: FixxButtonVariant.secondaryInk,
                      compact: true,
                      onPressed: () => Navigator.of(dialogCtx).pop(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(mitraSessionProvider);
    final items = session.onboardingPortfolios;
    final metMinimum = items.length >= 3;

    return Scaffold(
      backgroundColor: AppColors.bgCanvas,
      appBar: MinimalismPreAuthAppBar(
        title: 'Verifikasi Mitra',
        kycStep: 3,
        trailing: Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Text(
            '3/4',
            style: AppTypography.bodySmall(
              color: AppColors.emeraldDeep,
              weight: FontWeight.w600,
              tabular: true,
            ),
          ),
        ),
      ),
      bottomNavigationBar: MinimalismStickyFooter(
        child: FixxButton(
          label: 'Lanjut ke Ketentuan',
          pill: true,
          onPressed: metMinimum ? () => context.push('/kyc/step4') : null,
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 18, 28, 24),
          child: FixxFadeSlideIn(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const MinimalismStepKicker(text: 'Langkah 3 dari 4'),
                const SizedBox(height: 6),
                Semantics(
                  header: true,
                  child: Text(
                    'Portofolio Karya Asli',
                    style: AppTypography.headingH2().copyWith(fontSize: 21),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Minimal 3 karya asli (maks. 25 MB), auto-watermark.',
                  style: AppTypography.bodySmall(
                    
                  ),
                ),
                const SizedBox(height: 14),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Align(
                    key: ValueKey<int>(items.length),
                    alignment: Alignment.centerLeft,
                    child: FixxStatusBadge(
                      label: metMinimum
                          ? '${items.length} / 3 Karya Minimum Terpenuhi'
                          : '${items.length} / 3 Karya Minimum',
                      tone: metMinimum
                          ? FixxBadgeTone.emerald
                          : FixxBadgeTone.warning,
                      showDot: true,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: items.length + 1,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.9,
                  ),
                  itemBuilder: (context, index) {
                    if (index == items.length) {
                      return Material(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(AppRadius.card),
                        child: InkWell(
                          onTap: () => _pickPortfolioFromDevice(context, ref),
                          borderRadius: BorderRadius.circular(AppRadius.card),
                          child: Container(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: BoxDecoration(
                              borderRadius:
                                  BorderRadius.circular(AppRadius.card),
                              border: Border.all(
                                color: AppColors.borderControl,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: const BoxDecoration(
                                    color: AppColors.bgSurfaceSoft,
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: const Icon(
                                    Icons.add_rounded,
                                    size: 22,
                                    color: AppColors.emerald,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'Tambah Karya',
                                  style: AppTypography.bodySmall(
                                    color: AppColors.textPrimary,
                                    weight: FontWeight.w600,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'JPG / PNG / MP4',
                                  style: AppTypography.captionMicro(
                                    weight: FontWeight.w500,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }

                    final item = items[index];
                    return FixxFadeSlideIn(
                      key: ValueKey<String>(item.idPortofolio),
                      offsetY: 8,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(AppRadius.card),
                          border: Border.all(color: AppColors.hairline),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Expanded(
                              child: Stack(
                                children: <Widget>[
                                  InkWell(
                                    onTap: () => _showFullscreenPreview(
                                      context,
                                      ref,
                                      item,
                                    ),
                                    child: WatermarkPhoto(
                                      assetPath: item.urlWatermark,
                                      imageBytes: item.mediaBytes,
                                      isVideo:
                                          item.jenisMedia == MediaType.video,
                                      semanticLabel: 'Portofolio ${item.judul}',
                                      categoryBadge:
                                          item.kategoriLabel.toUpperCase(),
                                      radius: 0,
                                      height: double.infinity,
                                    ),
                                  ),
                                  Positioned(
                                    top: 0,
                                    right: 0,
                                    child: Semantics(
                                      button: true,
                                      label: 'Hapus karya ${item.judul}',
                                      child: InkWell(
                                        onTap: () => ref
                                            .read(mitraSessionProvider.notifier)
                                            .removeOnboardingPortfolio(
                                              item.idPortofolio,
                                            ),
                                        customBorder: const CircleBorder(),
                                        child: SizedBox(
                                          width: AppSpacing.minTouchTarget,
                                          height: AppSpacing.minTouchTarget,
                                          child: Center(
                                            child: Container(
                                              width: 26,
                                              height: 26,
                                              decoration: const BoxDecoration(
                                                color: AppColors
                                                    .watermarkOverlayBg,
                                                shape: BoxShape.circle,
                                              ),
                                              alignment: Alignment.center,
                                              child: const Icon(
                                                Icons.close_rounded,
                                                size: 14,
                                                color: AppColors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                              child: Text(
                                item.judul,
                                style: AppTypography.bodySmall(
                                  color: AppColors.textPrimary,
                                  weight: FontWeight.w600,
                                ).copyWith(fontSize: 12),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.bgSurfaceSoft,
                    borderRadius: BorderRadius.circular(AppRadius.control),
                    border: Border.all(color: AppColors.hairline),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Icon(
                        Icons.verified_user_outlined,
                        size: 16,
                        color: AppColors.emerald,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Watermark otomatis diterapkan pada pratinjau publik tanpa mengubah file asli.',
                          style: AppTypography.captionMicro(
                            color: AppColors.textSecondary,
                          ).copyWith(height: 1.4),
                        ),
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

/// M02D — Verifikasi 4/4: 6 Poin Ketentuan Penyedia Jasa v1.2 (`minimalism.figcraft`).
class KycStep4Screen extends ConsumerStatefulWidget {
  const KycStep4Screen({super.key});

  @override
  ConsumerState<KycStep4Screen> createState() => _KycStep4ScreenState();
}

class _KycStep4ScreenState extends ConsumerState<KycStep4Screen> {
  bool _agreed = false;

  void _submit() {
    try {
      ref.read(mitraSessionProvider.notifier).submitKyc(agreedToTerms: _agreed);
      context.go('/kyc/status');
    } on DomainRuleException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgCanvas,
      appBar: MinimalismPreAuthAppBar(
        title: 'Verifikasi Mitra',
        kycStep: 4,
        trailing: Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Text(
            '4/4',
            style: AppTypography.bodySmall(
              color: AppColors.emeraldDeep,
              weight: FontWeight.w600,
              tabular: true,
            ),
          ),
        ),
      ),
      bottomNavigationBar: MinimalismStickyFooter(
        child: FixxButton(
          label: 'Kirim Verifikasi Mitra',
          pill: true,
          onPressed: _agreed ? _submit : null,
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 18, 28, 24),
          child: FixxFadeSlideIn(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const MinimalismStepKicker(text: 'Langkah 4 dari 4'),
                const SizedBox(height: 6),
                Semantics(
                  header: true,
                  child: Text(
                    'Ketentuan Penyedia Jasa',
                    style: AppTypography.headingH2().copyWith(fontSize: 21),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Persetujuan wajib untuk mengaktifkan instant booking.',
                  style: AppTypography.bodySmall(
                    
                  ),
                ),
                const SizedBox(height: 16),
                ...MockMitraRepository.termsV12Points.map(
                  (point) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Divider(height: 1, color: AppColors.hairline),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              point.title,
                              style: AppTypography.labelButton(
                                color: AppColors.textPrimary,
                              ).copyWith(fontSize: 12),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              point.body,
                              style: AppTypography.bodySmall(
                                
                              ).copyWith(fontSize: 11.5, height: 1.45),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Semantics(
                  checked: _agreed,
                  label:
                      'Saya menyetujui seluruh 6 poin Ketentuan Penyedia Jasa Lensora (v1.2).',
                  child: InkWell(
                    onTap: () => setState(() => _agreed = !_agreed),
                    borderRadius: BorderRadius.circular(AppRadius.control),
                    child: Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(
                        minHeight: AppSpacing.minTouchTarget,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: _agreed
                            ? AppColors.emeraldSoft
                            : AppColors.bgSurfaceSoft,
                        borderRadius: BorderRadius.circular(AppRadius.control),
                        border: Border.all(
                          color: _agreed
                              ? AppColors.emeraldBorder
                              : AppColors.hairline,
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                color: _agreed
                                    ? AppColors.emerald
                                    : AppColors.white,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: _agreed
                                      ? AppColors.emerald
                                      : AppColors.borderControl,
                                  width: 1.5,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: _agreed
                                  ? const Icon(
                                      Icons.check_rounded,
                                      size: 14,
                                      color: AppColors.white,
                                    )
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Saya menyetujui seluruh 6 poin Ketentuan Penyedia Jasa Lensora (v1.2).',
                              style: AppTypography.bodySmall(
                                color: AppColors.textPrimary,
                                weight: FontWeight.w600,
                              ).copyWith(height: 1.4),
                            ),
                          ),
                        ],
                      ),
                    ),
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

/// M02E — Status Verifikasi & Kepatuhan.
///
/// Setelah pembuatan akun & pengiriman KYC (`PENDING_KYC`), hanya menampilkan
/// kartu `MENUNGGU VERIFIKASI`, lalu setelah beberapa detik otomatis berubah
/// ke state disetujui dengan transisi halus dan masuk ke halaman utama (`/beranda`).
class KycStatusScreen extends ConsumerStatefulWidget {
  const KycStatusScreen({super.key});

  @override
  ConsumerState<KycStatusScreen> createState() => _KycStatusScreenState();
}

class _KycStatusScreenState extends ConsumerState<KycStatusScreen> {
  Timer? _approveTimer;
  Timer? _redirectTimer;
  bool _approvedTransition = false;

  @override
  void initState() {
    super.initState();
    _scheduleAutoApprovalIfPending();
  }

  void _scheduleAutoApprovalIfPending() {
    if (!AppEnvironment.effectiveDemoAutoApprove) return;
    final profile = ref.read(mitraSessionProvider).profile;
    if (profile.statusVerifikasi == VerificationStatus.pendingKyc &&
        profile.statusSanksi != SanctionStatus.suspended &&
        profile.statusSanksi != SanctionStatus.banned) {
      _approveTimer = Timer(const Duration(seconds: 3), () {
        if (!mounted) return;
        setState(() => _approvedTransition = true);
        _redirectTimer = Timer(const Duration(milliseconds: 1200), () {
          if (!mounted) return;
          ref.read(mitraSessionProvider.notifier).simulateGateStatus(
                verificationStatus: VerificationStatus.approved,
                sanctionStatus: SanctionStatus.normal,
              );
          context.go('/beranda');
        });
      });
    }
  }

  Future<void> _refreshVerificationStatus() async {
    final res = await ref.read(apiClientProvider).fetchMitraTermsStatus();
    if (!mounted) return;
    if (res != null && res['status_verifikasi'] == 'APPROVED') {
      ref.read(mitraSessionProvider.notifier).simulateGateStatus(
            verificationStatus: VerificationStatus.approved,
            sanctionStatus: SanctionStatus.normal,
          );
      context.go('/beranda');
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Berkas Anda masih dalam antrean peninjauan Admin.'),
      ),
    );
  }

  @override
  void dispose() {
    _approveTimer?.cancel();
    _redirectTimer?.cancel();
    super.dispose();
  }

  void _openAppealSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _AppealSheet(
        onSubmit: (reason) {
          ref.read(mitraSessionProvider.notifier).submitSanctionAppeal(reason);
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Pengajuan banding terkirim ke Admin. Estimasi tinjauan 1x24 jam kerja.',
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(mitraSessionProvider).profile;
    final isSuspended = profile.statusSanksi == SanctionStatus.suspended ||
        profile.statusSanksi == SanctionStatus.banned;
    final isRejected = profile.statusVerifikasi == VerificationStatus.rejected;

    Widget statusCard;
    if (_approvedTransition) {
      statusCard = FixxCard(
        key: const ValueKey<String>('approved'),
        style: FixxCardStyle.emeraldSoft,
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const FixxStatusBadge(
              label: 'VERIFIKASI DISETUJUI',
              showDot: true,
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: <Widget>[
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: AppColors.emerald,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.check_rounded,
                    size: 22,
                    color: AppColors.white,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Akun Mitra Anda Aktif',
                        style: AppTypography.headingSection(
                          color: AppColors.emeraldDeep,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Mengalihkan otomatis ke Beranda Mitra...',
                        style: AppTypography.bodySmall(
                          color: AppColors.emeraldDeep,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    } else if (isSuspended) {
      statusCard = Container(
        key: const ValueKey<String>('suspended'),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.borderControl),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: AppColors.dangerFg,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 7),
                Text(
                  'SUSPENDED • 14 HARI',
                  style: AppTypography.captionMicro(
                    color: AppColors.dangerFg,
                  ).copyWith(fontSize: 10, letterSpacing: 0.8),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Status Pembatasan Akun (2/3)',
              style: AppTypography.headingSection().copyWith(fontSize: 15),
            ),
            const SizedBox(height: 6),
            Text(
              'Profil disembunyikan sementara hingga 5 Jan 2027 akibat pembatalan mendadak tanpa bukti darurat.',
              style: AppTypography.bodySmall(),
            ),
            if (profile.statusBanding == AppealStatus.submitted) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              const FixxStatusBadge(
                label: 'Banding Terkirim • Menunggu Keputusan Admin',
                tone: FixxBadgeTone.warning,
              ),
            ],
            const SizedBox(height: 16),
            FixxButton(
              label: profile.statusBanding == AppealStatus.submitted
                  ? 'Banding Sedang Ditinjau'
                  : 'Ajukan Banding ke Admin',
              variant: FixxButtonVariant.secondaryInk,
              pill: true,
              compact: true,
              onPressed: profile.statusBanding == AppealStatus.submitted
                  ? null
                  : () => _openAppealSheet(context),
            ),
          ],
        ),
      );
    } else if (isRejected) {
      statusCard = Container(
        key: const ValueKey<String>('rejected'),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.borderControl),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: AppColors.dangerFg,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 7),
                Text(
                  'REJECTED',
                  style: AppTypography.captionMicro(
                    color: AppColors.dangerFg,
                  ).copyWith(fontSize: 10, letterSpacing: 0.8),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Data Verifikasi Perlu Diperbaiki',
              style: AppTypography.headingSection().copyWith(fontSize: 15),
            ),
            const SizedBox(height: 6),
            Text(
              profile.catatanVerifikasi ??
                  'Data rekening atau portofolio awal perlu dilengkapi sebelum disetujui.',
              style: AppTypography.bodySmall(),
            ),
            const SizedBox(height: 16),
            FixxButton(
              label: 'Perbaiki Data Verifikasi',
              pill: true,
              compact: true,
              onPressed: () => context.push('/kyc/step2'),
            ),
          ],
        ),
      );
    } else {
      // Hanya menampilkan 1 kartu MENUNGGU VERIFIKASI saat pending KYC
      statusCard = Container(
        key: const ValueKey<String>('pending'),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.borderControl),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.warnBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'MENUNGGU VERIFIKASI',
                style: AppTypography.captionMicro(
                  color: AppColors.textPrimary,
                ).copyWith(fontSize: 10, letterSpacing: 0.6),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Pengajuan Sedang Ditinjau Admin',
              style: AppTypography.headingSection().copyWith(fontSize: 15),
            ),
            const SizedBox(height: 6),
            Text(
              'Estimasi review 1x24 jam kerja. Notifikasi dikirim otomatis saat selesai.',
              style: AppTypography.bodySmall(),
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.indicator),
              child: const LinearProgressIndicator(
                minHeight: 3,
                backgroundColor: AppColors.hairline,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.emerald),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: <Widget>[
                const FixxHorizonLoader(
                  size: 16,
                  semanticLabel: 'Meninjau pengajuan',
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    'Memeriksa data profil, rekening & portofolio Anda...',
                    style: AppTypography.bodySmall(
                      weight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            if (!AppEnvironment.enableDemoAutoApprove) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              FixxButton(
                label: 'Periksa Status Verifikasi',
                variant: FixxButtonVariant.outline,
                pill: true,
                compact: true,
                onPressed: _refreshVerificationStatus,
              ),
            ],
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.bgSurfaceSoft,
      appBar: MinimalismPreAuthAppBar(
        title: 'Status Akun',
        backgroundColor: AppColors.bgSurfaceSoft,
        trailing: InkWell(
          onTap: () {
            ref.read(mitraSessionProvider.notifier).signOut();
            context.go('/welcome');
          },
          borderRadius: BorderRadius.circular(AppRadius.mini),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSpacing.minTouchTarget,
              minWidth: AppSpacing.minTouchTarget,
            ),
            child: Center(
              widthFactor: 1.0,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  'Keluar',
                  style: AppTypography.bodySmall(
                    color: AppColors.dangerFg,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          const Positioned(
            right: -60,
            top: -70,
            child: MinimalismAmbientAura(
              diameter: 240,
              color: AppColors.warnBg,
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
                    Semantics(
                      header: true,
                      child: Text(
                        'Status Verifikasi Akun',
                        style: AppTypography.headingH2().copyWith(fontSize: 21),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Fitur operasional aktif setelah verifikasi disetujui dan bebas sanksi.',
                      style: AppTypography.bodySmall(
                        
                      ),
                    ),
                    const SizedBox(height: 22),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      child: statusCard,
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

class _AppealSheet extends StatefulWidget {
  const _AppealSheet({required this.onSubmit});

  final ValueChanged<String> onSubmit;

  @override
  State<_AppealSheet> createState() => _AppealSheetState();
}

class _AppealSheetState extends State<_AppealSheet> {
  final _reasonCtrl = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _reasonCtrl.dispose();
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
            'Ajukan Banding Sanksi ke Admin',
            style: AppTypography.headingSection(),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Jelaskan kronologi dan lampirkan bukti pendukung untuk peninjauan ulang status SUSPENDED (14 Hari).',
            style: AppTypography.bodyMedium(),
          ),
          const SizedBox(height: AppSpacing.lg),
          FixxTextField(
            label: 'Alasan Banding',
            controller: _reasonCtrl,
            hintText:
                'Saya mengalami kendala medis mendadak dan telah melampirkan surat dokter resmi...',
            maxLines: 4,
            minLines: 3,
            errorText: _errorText,
          ),
          const SizedBox(height: AppSpacing.lg),
          FixxButton(
            label: 'Kirim Pengajuan Banding',
            onPressed: () {
              final text = _reasonCtrl.text.trim();
              if (text.length < 10) {
                setState(
                  () => _errorText = 'Isi alasan banding minimal 10 karakter.',
                );
                return;
              }
              Navigator.of(context).pop();
              widget.onSubmit(text);
            },
          ),
        ],
      ),
    );
  }
}
