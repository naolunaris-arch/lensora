import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lensora/models/entities.dart';
import 'package:lensora/models/enums.dart';
import 'package:lensora/models/order_state_machine.dart';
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
import 'package:lensora/widgets/app_state_views.dart';
import 'package:lensora/widgets/order_stepper.dart';
import 'package:lensora/widgets/watermark_photo.dart';

/// Dispatcher ketat Detail Pesanan (`AGENTS.md` §6.5):
/// - Pra-Liputan (`DP_PAID`, `REASSIGNMENT_PENDING`) -> `M05` [OrderPreShootView]
/// - Berjalan / Pasca-Liputan (`ON_SHOOT`, `EDITING`, `PREVIEW_READY`, `PAID_FULL`,
///   `COMPLETED`, `DISPUTED`) -> `M05A` [OrderRunningView] (tanpa tombol lapor darurat).
class OrderDetailScreen extends ConsumerWidget {
  const OrderDetailScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);
    final match = orders.where((o) => o.idPemesanan == orderId).toList();

    if (match.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.bgCanvas,
        appBar: const FixxAppBar(title: 'Detail Pesanan'),
        body: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
          child: Center(
            child: FixxErrorState(
              title: 'Pesanan tidak ditemukan',
              description: 'Kode pesanan tidak terdaftar pada akun mitra ini.',
              retryLabel: 'Kembali ke Pesanan',
              onRetry: () => context.go('/pesanan'),
            ),
          ),
        ),
      );
    }

    final order = match.first;
    if (OrderStateMachine.isPreShootPhase(order.status)) {
      return OrderPreShootView(order: order);
    }
    return OrderRunningView(order: order);
  }
}

/// M05 — Detail Pesanan Pra-Liputan (`DP_PAID` — Stepper tahap 1 `Terjadwal`).
///
/// Kontrak mutlak (`AGENTS.md` §6.5):
/// - Hanya tahap 1 (`Terjadwal`) yang aktif; tahap 2–5 abu-abu pasif.
/// - Menampilkan Request Tema + Moodboard, `Mulai Liputan Sekarang`,
///   `Chat Koordinasi Klien`, dan tautan darurat `Laporkan Berhalangan ke Admin (Min. 12 Jam)`.
/// - Dilarang menampilkan galeri pratinjau hasil maupun panel ulasan.
class OrderPreShootView extends ConsumerWidget {
  const OrderPreShootView({super.key, required this.order});

  final OrderRecord order;

  void _showMoodboardSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetCtx) {
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Referensi Moodboard Klien',
                style: AppTypography.headingSection(),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                order.requestTemaJudul,
                style: AppTypography.bodyMedium(
                  color: AppColors.textPrimary,
                  weight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                order.referensiTemaUrl ?? 'Referensi visual terlampir',
                style: AppTypography.bodySmall(color: AppColors.emerald),
              ),
              const SizedBox(height: AppSpacing.md),
              const Row(
                children: <Widget>[
                  Expanded(
                    child: WatermarkPhoto(
                      assetPath: 'assets/images/photo_2.jpg',
                      semanticLabel: 'Referensi moodboard 1',
                      watermarkText: null,
                      height: 112,
                    ),
                  ),
                  SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: WatermarkPhoto(
                      assetPath: 'assets/images/photo_5.jpg',
                      semanticLabel: 'Referensi moodboard 2',
                      watermarkText: null,
                      height: 112,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              FixxButton(
                label: 'Tutup Referensi',
                variant: FixxButtonVariant.secondaryInk,
                compact: true,
                pill: true,
                onPressed: () => Navigator.of(sheetCtx).pop(),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isReassignment = order.status == OrderStatus.reassignmentPending;
    final canReport = OrderStateMachine.canReportUnavailable(order.status);

    return Scaffold(
      backgroundColor: AppColors.bgCanvas,
      appBar: FixxAppBar(
        title: 'Detail Pesanan',
        subtitle: '${order.kodePesanan} • Pra-Liputan',
        trailing: FixxStatusBadge(
          label: isReassignment ? 'Pengalihan' : 'Terkonfirmasi',
          tone: isReassignment ? FixxBadgeTone.warning : FixxBadgeTone.emerald,
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontal,
            vertical: AppSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              FixxOrderStepper(
                activeStep: 1,
                isWarningActive: isReassignment,
              ),
              const SizedBox(height: AppSpacing.xl),

              if (isReassignment) ...<Widget>[
                FixxCard(
                  style: FixxCardStyle.warn,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Icon(
                        Icons.sync_problem_outlined,
                        size: 20,
                        color: AppColors.ink,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          'Laporan berhalangan telah diterima. Admin sedang mencarikan mitra pengganti untuk klien.',
                          style: AppTypography.bodySmall(
                            color: AppColors.ink,
                            weight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],

              // Kartu Rincian Paket, Jadwal & Uang Muka
              FixxCard(
                style: FixxCardStyle.outlined,
                radius: 18,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(order.namaPaket, style: AppTypography.headingSection()),
                    const SizedBox(height: 2),
                    Text(
                      '${order.durasiJam} Jam Liputan • Estimasi Hasil ${order.estimasiSelesaiHari} Hari',
                      style: AppTypography.bodySmall(
                        weight: FontWeight.w500,
                        tabular: true,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const Divider(),
                    const SizedBox(height: AppSpacing.md),
                    _InfoRow(
                      icon: Icons.person_outline_rounded,
                      text: order.namaPelanggan,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _InfoRow(
                      icon: Icons.calendar_today_outlined,
                      text:
                          '${AppFormatters.dateShort(order.tanggalAcara)} • ${order.rentangWaktuWib}',
                      tabular: true,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _InfoRow(
                      icon: Icons.location_on_outlined,
                      text: order.lokasi,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.bgSurfaceSoft,
                        borderRadius: BorderRadius.circular(AppRadius.control),
                        border: Border.all(color: AppColors.hairline),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              'Uang Muka 30% (${AppFormatters.rupiah(order.nominalDp)})',
                              style: AppTypography.bodySmall(
                                color: AppColors.emeraldDeep,
                                weight: FontWeight.w600,
                                tabular: true,
                              ),
                            ),
                          ),
                          Text(
                            'Total ${AppFormatters.rupiah(order.totalHarga)}',
                            style: AppTypography.priceHighlight(
                              color: AppColors.textPrimary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Blok Request Tema Klien + Tautan Moodboard
              FixxCard(
                style: FixxCardStyle.outlined,
                radius: 18,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'REQUEST TEMA KLIEN',
                      style: AppTypography.captionMicro().copyWith(
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      order.requestTemaJudul,
                      style: AppTypography.cardTitle(),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      order.requestTemaCatatan,
                      style: AppTypography.bodyMedium(),
                    ),
                    if (order.referensiTemaUrl != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.md),
                      FixxButton(
                        label: 'Buka Referensi Moodboard',
                        variant: FixxButtonVariant.outline,
                        compact: true,
                        pill: true,
                        leading: const Icon(
                          Icons.collections_outlined,
                          size: 16,
                          color: AppColors.textPrimary,
                        ),
                        onPressed: () => _showMoodboardSheet(context),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // CTA Utama — Check-in Hari-H 6 Digit (`M05C`, PRD v1.6 US-M04)
              if (order.status == OrderStatus.dpPaid) ...<Widget>[
                FixxButton(
                  label: 'Mulai Liputan Sekarang',
                  pill: true,
                  onPressed: () =>
                      context.push('/pesanan/${order.idPemesanan}/checkin'),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              FixxButton(
                label: 'Chat Koordinasi Klien',
                variant: FixxButtonVariant.outline,
                pill: true,
                onPressed: () => context.push('/chat/${order.idPemesanan}'),
              ),

              if (canReport) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                FixxButton(
                  label: 'Laporkan Berhalangan ke Admin',
                  variant: FixxButtonVariant.destructiveText,
                  pill: true,
                  onPressed: () => context
                      .push('/pesanan/${order.idPemesanan}/lapor-berhalangan'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.text,
    this.tabular = false,
  });

  final IconData icon;
  final String text;
  final bool tabular;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 16, color: AppColors.textMuted),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            text,
            style: AppTypography.bodyMedium(
              color: AppColors.textPrimary,
              tabular: tabular,
            ),
          ),
        ),
      ],
    );
  }
}

/// M05A — Detail Pesanan Berjalan (`ON_SHOOT` → `EDITING` → `PREVIEW_READY` → `COMPLETED`).
///
/// Kontrak mutlak (`AGENTS.md` §6.5):
/// - **DILARANG** merender tombol `Laporkan Berhalangan ke Admin`.
/// - Menampilkan kartu `Tenggat Pengiriman Hasil`, info `Dana Tertahan` + estimasi bersih
///   pasca-komisi 5%, `Riwayat Progres` ber-timestamp, dan CTA ke `M06` Unggah Hasil.
class OrderRunningView extends ConsumerWidget {
  const OrderRunningView({super.key, required this.order});

  final OrderRecord order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stage = OrderStateMachine.stepperStage(order.status);
    final statusLabel = OrderStateMachine.statusLabel(order.status);
    final isWarn = order.status == OrderStatus.editing ||
        order.status == OrderStatus.disputed;

    final badgeTone = switch (order.status) {
      OrderStatus.editing => FixxBadgeTone.warning,
      OrderStatus.disputed => FixxBadgeTone.danger,
      OrderStatus.completed => FixxBadgeTone.neutral,
      _ => FixxBadgeTone.emerald,
    };

    final shortBadge = switch (order.status) {
      OrderStatus.onShoot => 'Liputan',
      OrderStatus.editing => 'Editing',
      OrderStatus.previewReady => 'Pratinjau',
      OrderStatus.paidFull => 'Lunas',
      OrderStatus.disputed => 'Keluhan',
      OrderStatus.completed => 'Selesai',
      _ => statusLabel,
    };

    final cityVenue = order.lokasi.split(',').first.trim();

    return Scaffold(
      backgroundColor: AppColors.bgCanvas,
      appBar: FixxAppBar(
        title: 'Progres Pesanan',
        subtitle: '${order.kodePesanan} • $statusLabel',
        trailing: FixxStatusBadge(label: shortBadge, tone: badgeTone),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontal,
            vertical: AppSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              FixxOrderStepper(activeStep: stage, isWarningActive: isWarn),
              const SizedBox(height: AppSpacing.xl),

              // Kartu Tenggat Pengiriman Hasil (#FEF3C7)
              if (order.status == OrderStatus.onShoot ||
                  order.status == OrderStatus.editing ||
                  order.status == OrderStatus.disputed) ...<Widget>[
                FixxCard(
                  style: FixxCardStyle.warn,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Padding(
                        padding: EdgeInsets.only(top: 2),
                        child: Icon(
                          Icons.schedule_rounded,
                          size: 20,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Tenggat Pengiriman Hasil',
                              style: AppTypography.bodySmall(
                                color: AppColors.ink,
                                weight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Sisa ${order.sisaHariTenggat ?? 2} Hari dari Estimasi ${order.estimasiSelesaiHari} Hari',
                              style: AppTypography.cardTitle(),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Batas unggah: ${order.tenggatPengiriman != null ? AppFormatters.dateShort(order.tenggatPengiriman!) : '26 Des 2026'}, 23:59 WIB',
                              style: AppTypography.bodySmall(
                                color: AppColors.ink,
                                tabular: true,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],

              // Kartu Ringkasan Proyek & Dana Tertahan (Bersih Potong Komisi 5%)
              FixxCard(
                style: FixxCardStyle.outlined,
                radius: 18,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '${order.namaPaket} • ${order.durasiJam} Jam',
                      style: AppTypography.cardTitle(),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      '${order.namaPelanggan} • $cityVenue • Tema: ${order.requestTemaJudul}',
                      style: AppTypography.bodySmall(),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.emeraldSoft,
                        borderRadius: BorderRadius.circular(AppRadius.control),
                      ),
                      child: Text(
                        order.status == OrderStatus.completed
                            ? 'Masuk Saldo: ${AppFormatters.rupiah(order.estimasiBersih)} (Bruto ${AppFormatters.rupiah(order.totalHarga)} • Komisi 5%)'
                            : 'Dana Tertahan: ${AppFormatters.rupiah(order.totalHarga)} (Bersih ${AppFormatters.rupiah(order.estimasiBersih)})',
                        style: AppTypography.bodySmall(
                          color: AppColors.emeraldDeep,
                          weight: FontWeight.w600,
                          tabular: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Pratinjau terkirim jika status PREVIEW_READY / PAID_FULL / COMPLETED
              if (order.deliverable != null) ...<Widget>[
                Text(
                  'Pratinjau Terkirim (Auto-Watermark)',
                  style: AppTypography.headingSection(),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: List<Widget>.generate(
                    order.deliverable!.urlPratinjauWatermark.length.clamp(0, 2),
                    (idx) {
                      final path =
                          order.deliverable!.urlPratinjauWatermark[idx];
                      final bytes = idx < order.deliverable!.previewBytes.length
                          ? order.deliverable!.previewBytes[idx]
                          : null;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: AppSpacing.xs),
                          child: WatermarkPhoto(
                            assetPath: path,
                            imageBytes: bytes,
                            semanticLabel: 'Pratinjau dokumentasi terkirim',
                            watermarkText: 'WM',
                            height: 96,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Master: ${order.deliverable!.urlBerkasAsli}',
                  style: AppTypography.bodySmall(
                    color: AppColors.textMuted,
                    tabular: true,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],

              // Riwayat Progres (timeline ber-timestamp)
              Text('Riwayat Progres', style: AppTypography.headingSection()),
              const SizedBox(height: AppSpacing.md),
              ...List<Widget>.generate(order.riwayatProgres.length, (i) {
                final entry = order.riwayatProgres[i];
                final isLast = i == order.riwayatProgres.length - 1;
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      SizedBox(
                        width: 24,
                        child: Column(
                          children: <Widget>[
                            Container(
                              width: 12,
                              height: 12,
                              margin: const EdgeInsets.only(top: 4),
                              decoration: BoxDecoration(
                                color: entry.completed
                                    ? AppColors.emerald
                                    : AppColors.hairline,
                                shape: BoxShape.circle,
                                border: entry.completed
                                    ? null
                                    : Border.all(
                                        color: AppColors.borderControl,
                                        width: 1.5,
                                      ),
                              ),
                            ),
                            if (!isLast)
                              Expanded(
                                child: Container(
                                  width: 2,
                                  color: entry.completed
                                      ? AppColors.emeraldBorder
                                      : AppColors.hairline,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            bottom: isLast ? 0 : AppSpacing.md,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                entry.title,
                                style: AppTypography.bodyMedium(
                                  color: entry.completed
                                      ? AppColors.textPrimary
                                      : AppColors.textMuted,
                                  weight: entry.completed
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                ),
                              ),
                              if (entry.timestamp != null)
                                Text(
                                  AppFormatters.dateTimeWib(entry.timestamp!),
                                  style: AppTypography.bodySmall(
                                    color: AppColors.textMuted,
                                    tabular: true,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: AppSpacing.xxl),

              // Aksi Utama sesuai tahap (TANPA tombol Laporkan Berhalangan!)
              if (order.status == OrderStatus.onShoot) ...<Widget>[
                FixxButton(
                  label: 'Selesai Liputan & Mulai Editing',
                  pill: true,
                  onPressed: () {
                    ref
                        .read(ordersProvider.notifier)
                        .startEditing(order.idPemesanan);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Status berubah ke Sedang Editing. Klien menerima notifikasi progres.',
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
              ] else if (order.status == OrderStatus.editing ||
                  order.status == OrderStatus.disputed) ...<Widget>[
                FixxButton(
                  label: order.status == OrderStatus.disputed
                      ? 'Unggah Hasil Revisi'
                      : 'Selesai Editing & Unggah Pratinjau',
                  pill: true,
                  onPressed: () =>
                      context.push('/pesanan/${order.idPemesanan}/unggah-hasil'),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],

              FixxButton(
                label: 'Chat Klien',
                variant: FixxButtonVariant.outline,
                pill: true,
                onPressed: () => context.push('/chat/${order.idPemesanan}'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// M05B — Lapor Berhalangan ke Admin (Darurat Pra-Liputan, min. 12 jam).
///
/// Guard keras: hanya bisa disubmit saat `order.status == DP_PAID`.
/// Wajib memilih kategori alasan + kronologi + unggah bukti maks. 5 MB.
class ReportUnavailableScreen extends ConsumerStatefulWidget {
  const ReportUnavailableScreen({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<ReportUnavailableScreen> createState() =>
      _ReportUnavailableScreenState();
}

class _ReportUnavailableScreenState
    extends ConsumerState<ReportUnavailableScreen> {
  EmergencyReasonCategory _selectedCategory = EmergencyReasonCategory.medis;
  final _chronologyCtrl = TextEditingController();
  String? _evidenceFile;
  String? _evidencePath;
  String? _errorMsg;
  bool _submitting = false;

  @override
  void dispose() {
    _chronologyCtrl.dispose();
    super.dispose();
  }

  Future<void> _attachEvidence() async {
    final result = await DeviceFilePicker.pickKycDocument(
      dialogTitle: 'Pilih Bukti Pendukung Darurat',
      allowedExtensions: const <String>['jpg', 'jpeg', 'png', 'pdf'],
    );
    if (!mounted) return;
    if (result.error != null) {
      setState(() => _errorMsg = result.error);
      return;
    }
    final file = result.file;
    if (file == null) return;

    setState(() {
      _evidenceFile = file.summaryInfo;
      _evidencePath = file.pathOrUri;
      _errorMsg = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Bukti darurat dilampirkan terenkripsi privat (${file.formattedSize}).',
        ),
      ),
    );
  }

  Future<void> _submit() async {
    setState(() {
      _submitting = true;
      _errorMsg = null;
    });
    if (AppEnvironment.isRemoteBackendEnabled) {
      await Future<void>.delayed(const Duration(milliseconds: 220));
    }
    if (!mounted) return;
    try {
      ref.read(ordersProvider.notifier).reportUnavailable(
            orderId: widget.orderId,
            category: _selectedCategory,
            chronology: _chronologyCtrl.text,
            evidencePath: _evidencePath ?? _evidenceFile,
          );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Laporan terkirim. Admin segera mencarikan mitra pengganti untuk klien.',
          ),
        ),
      );
      context.pop();
    } on DomainRuleException catch (e) {
      setState(() {
        _submitting = false;
        _errorMsg = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(ordersProvider);
    final match = orders.where((o) => o.idPemesanan == widget.orderId).toList();
    if (match.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.bgCanvas,
        appBar: const FixxAppBar(title: 'Lapor Berhalangan'),
        body: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
          child: Center(
            child: FixxErrorState(
              title: 'Pesanan tidak ditemukan',
              description: 'Kembali ke daftar pesanan untuk memilih order aktif.',
              onRetry: () => context.go('/pesanan'),
            ),
          ),
        ),
      );
    }

    final order = match.first;
    final allowed = OrderStateMachine.canReportUnavailable(order.status);

    return Scaffold(
      backgroundColor: AppColors.bgCanvas,
      appBar: FixxAppBar(
        title: 'Lapor Berhalangan',
        subtitle:
            '${order.kodePesanan} • ${AppFormatters.dateShort(order.tanggalAcara)}',
      ),
      body: SafeArea(
        top: false,
        child: !allowed
            ? Padding(
                padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
                child: Center(
                  child: FixxErrorState(
                    title: 'Tidak Dapat Melapor Berhalangan',
                    description:
                        'Laporan berhalangan darurat hanya tersedia pada tahap Pra-Liputan (Terkonfirmasi) sebelum liputan dimulai.',
                    retryLabel: 'Kembali ke Detail',
                    onRetry: () => context.pop(),
                  ),
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenHorizontal,
                  vertical: AppSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    FixxCard(
                      style: FixxCardStyle.warn,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Icon(
                            Icons.warning_amber_rounded,
                            size: 20,
                            color: AppColors.ink,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              'Admin akan mencarikan mitra pengganti. Pembatalan tanpa bukti darurat valid dikenakan sanksi bertahap.',
                              style: AppTypography.bodySmall(
                                color: AppColors.ink,
                                weight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      'Kategori Alasan Darurat',
                      style: AppTypography.headingSection(),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ...EmergencyReasonCategory.values.map((cat) {
                      final selected = _selectedCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: FixxCard(
                          style: selected
                              ? FixxCardStyle.emeraldSoft
                              : FixxCardStyle.outlined,
                          onTap: () => setState(() => _selectedCategory = cat),
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Icon(
                                  selected
                                      ? Icons.radio_button_checked_rounded
                                      : Icons.radio_button_unchecked_rounded,
                                  size: 20,
                                  color: selected
                                      ? AppColors.ink
                                      : AppColors.textMuted,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      cat.title,
                                      style: AppTypography.bodyMedium(
                                        color: AppColors.textPrimary,
                                        weight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      cat.subtitle,
                                      style: AppTypography.bodySmall(
                                        
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: AppSpacing.md),
                    FixxTextField(
                      label: 'Kronologi Singkat',
                      controller: _chronologyCtrl,
                      hintText:
                          'Jelaskan alasan darurat secara jelas untuk tinjauan Admin...',
                      maxLines: 3,
                      minLines: 2,
                      showIdleBorder: true,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Bukti Pendukung Wajib (Maks. 5 MB)',
                      style: AppTypography.bodySmall(
                        color: AppColors.textPrimary,
                        weight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    FixxCard(
                      style: _evidenceFile != null
                          ? FixxCardStyle.emeraldSoft
                          : FixxCardStyle.outlined,
                      onTap: _attachEvidence,
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: _evidenceFile != null
                                  ? AppColors.white
                                  : AppColors.bgSurfaceSoft,
                              borderRadius: BorderRadius.circular(
                                AppRadius.mini,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              _evidenceFile != null
                                  ? Icons.check_circle_outline_rounded
                                  : Icons.upload_file_outlined,
                              size: 20,
                              color: _evidenceFile != null
                                  ? AppColors.emerald
                                  : AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  _evidenceFile ??
                                      'Unggah Foto / PDF Surat Dokter',
                                  style: AppTypography.bodyMedium(
                                    color: AppColors.textPrimary,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'JPG, PNG, PDF • Enkripsi privat',
                                  style: AppTypography.bodySmall(
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_errorMsg != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.md),
                      FixxCard(
                        style: FixxCardStyle.danger,
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Text(
                          _errorMsg!,
                          style: AppTypography.bodySmall(
                            color: AppColors.dangerFg,
                            weight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xl),
                    FixxButton(
                      label: 'Kirim Laporan ke Admin',
                      variant: FixxButtonVariant.dangerSolid,
                      pill: true,
                      isLoading: _submitting,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    FixxButton(
                      label: 'Batal',
                      variant: FixxButtonVariant.outline,
                      pill: true,
                      onPressed: () => context.pop(),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

/// M06 — Unggah Hasil Dokumentasi memakai file picker perangkat
/// (Pratinjau Auto-Watermark + Arsip/Tautan Resolusi Penuh).
class UploadDeliverablesScreen extends ConsumerStatefulWidget {
  const UploadDeliverablesScreen({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<UploadDeliverablesScreen> createState() =>
      _UploadDeliverablesScreenState();
}

class _UploadDeliverablesScreenState
    extends ConsumerState<UploadDeliverablesScreen> {
  final List<PickedDeviceFile> _previews = <PickedDeviceFile>[];
  final _masterCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _masterCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _addPreviewFromDevice() async {
    final result = await DeviceFilePicker.pickPortfolioMedia(
      dialogTitle: 'Pilih Foto/Video Pratinjau',
    );
    if (!mounted) return;
    if (result.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.error!)),
      );
      return;
    }
    final file = result.file;
    if (file == null) return;

    setState(() => _previews.add(file));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Pratinjau "${file.name}" ditambahkan dengan auto-watermark WM.',
        ),
      ),
    );
  }

  Future<void> _pickMasterArchive() async {
    final result = await DeviceFilePicker.pickMasterArchive();
    if (!mounted) return;
    if (result.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.error!)),
      );
      return;
    }
    final file = result.file;
    if (file == null) return;

    setState(() {
      _masterCtrl.text = file.summaryInfo;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Arsip master "${file.name}" (${file.formattedSize}) dipilih.'),
      ),
    );
  }

  Future<void> _submit() async {
    if (_previews.isEmpty || _masterCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Lampirkan minimal 1 pratinjau dari perangkat dan berkas resolusi penuh.',
          ),
        ),
      );
      return;
    }
    setState(() => _submitting = true);
    if (AppEnvironment.isRemoteBackendEnabled) {
      await Future<void>.delayed(const Duration(milliseconds: 220));
    }
    if (!mounted) return;
    try {
      ref.read(ordersProvider.notifier).uploadDeliverables(
            orderId: widget.orderId,
            previewAssets: _previews.map((f) => f.pathOrUri).toList(),
            previewBytes: _previews.map<Uint8List?>((f) => f.bytes).toList(),
            masterArchiveInfo: _masterCtrl.text,
            notes: _notesCtrl.text,
          );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pratinjau ber-watermark & berkas penuh terkirim. Menunggu pelunasan 70% klien.',
          ),
        ),
      );
      context.pop();
    } on DomainRuleException catch (e) {
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(ordersProvider);
    final order = orders.firstWhere(
      (o) => o.idPemesanan == widget.orderId,
      orElse: () => orders.first,
    );
    final deadlineStr = order.tenggatPengiriman != null
        ? '${AppFormatters.dateDayMonth(order.tenggatPengiriman!)} 23:59'
        : '26 Des 23:59';

    return Scaffold(
      backgroundColor: AppColors.bgCanvas,
      appBar: FixxAppBar(
        title: 'Unggah Hasil',
        subtitle: '${order.kodePesanan} • Batas $deadlineStr',
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontal,
            vertical: AppSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Pratinjau (Auto-Watermark)',
                style: AppTypography.headingSection(),
              ),
              const SizedBox(height: 2),
              Text(
                'Pilih foto/video pratinjau dari perangkat. Ditampilkan ke klien sebelum pelunasan 70%.',
                style: AppTypography.bodySmall(),
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                height: 112,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _previews.length + 1,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    if (index == _previews.length) {
                      return SizedBox(
                        width: 104,
                        child: FixxCard(
                          style: FixxCardStyle.outlined,
                          onTap: _addPreviewFromDevice,
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              const Icon(
                                Icons.add_photo_alternate_outlined,
                                size: 22,
                                color: AppColors.emerald,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Tambah',
                                style: AppTypography.bodySmall(
                                  color: AppColors.textPrimary,
                                  weight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    final item = _previews[index];
                    return SizedBox(
                      width: 116,
                      child: Stack(
                        children: <Widget>[
                          WatermarkPhoto(
                            assetPath: item.pathOrUri,
                            imageBytes: item.bytes,
                            isVideo: item.isVideo,
                            semanticLabel: 'Pratinjau ${item.name}',
                            watermarkText: 'WM',
                            height: 112,
                          ),
                          Positioned(
                            top: 6,
                            right: 6,
                            child: Semantics(
                              button: true,
                              label: 'Hapus pratinjau ${item.name}',
                              child: InkWell(
                                onTap: () =>
                                    setState(() => _previews.removeAt(index)),
                                customBorder: const CircleBorder(),
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: const BoxDecoration(
                                    color: AppColors.watermarkOverlayBg,
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: const Icon(
                                    Icons.close_rounded,
                                    size: 13,
                                    color: AppColors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              const Divider(),
              const SizedBox(height: AppSpacing.xl),
              Text(
                'Berkas Resolusi Penuh',
                style: AppTypography.headingSection(),
              ),
              const SizedBox(height: 2),
              Text(
                'Terkunci otomatis hingga pelunasan 70% terverifikasi.',
                style: AppTypography.bodySmall(),
              ),
              const SizedBox(height: AppSpacing.md),
              FixxButton(
                label: 'Pilih File Master dari Perangkat',
                variant: FixxButtonVariant.outline,
                compact: true,
                pill: true,
                leading: const Icon(
                  Icons.folder_open_outlined,
                  size: 18,
                  color: AppColors.textPrimary,
                ),
                onPressed: _pickMasterArchive,
              ),
              const SizedBox(height: AppSpacing.md),
              FixxTextField(
                label: 'Arsip File Master (ZIP / Tautan)',
                controller: _masterCtrl,
                hintText: 'Pilih file ZIP atau tempel tautan unduhan master',
                showIdleBorder: true,
                prefixIcon: const Icon(
                  Icons.lock_outline_rounded,
                  size: 18,
                  color: AppColors.emerald,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              FixxTextField(
                label: 'Catatan untuk Klien',
                controller: _notesCtrl,
                hintText:
                    'Tuliskan rincian jumlah foto/video dan catatan hasil...',
                maxLines: 3,
                minLines: 2,
                showIdleBorder: true,
              ),
              const SizedBox(height: AppSpacing.xxl),
              FixxButton(
                label: 'Kirim Pratinjau & Berkas',
                pill: true,
                isLoading: _submitting,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
