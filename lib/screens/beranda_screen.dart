import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lensora/models/entities.dart';
import 'package:lensora/models/enums.dart';
import 'package:lensora/models/order_state_machine.dart';
import 'package:lensora/providers/mitra_providers.dart';
import 'package:lensora/theme/app_colors.dart';
import 'package:lensora/theme/app_spacing.dart';
import 'package:lensora/theme/app_typography.dart';
import 'package:lensora/utils/formatters.dart';
import 'package:lensora/widgets/app_buttons.dart';
import 'package:lensora/widgets/app_components.dart';
import 'package:lensora/widgets/app_motion.dart';
import 'package:lensora/widgets/app_state_views.dart';
import 'package:lensora/widgets/preauth_chrome.dart';

/// M03 — Beranda Mitra (Tab 1) dengan jadwal 7 hari dinamis & RefreshIndicator.
class BerandaScreen extends ConsumerWidget {
  const BerandaScreen({super.key});

  List<
      ({
        DateTime sortDate,
        String dateLabel,
        String title,
        String subtitle,
        FixxBadgeTone tone,
        String route,
      })> _buildDynamicSchedules(
    List<OrderRecord> orders,
    List<AvailabilitySlot> slots,
  ) {
    final items = <({
      DateTime sortDate,
      String dateLabel,
      String title,
      String subtitle,
      FixxBadgeTone tone,
      String route,
    })>[];

    for (final order in orders) {
      if (order.status == OrderStatus.dpPaid ||
          order.status == OrderStatus.onShoot) {
        final venue = order.lokasi.split(',').first.trim();
        items.add((
          sortDate: order.tanggalAcara,
          dateLabel: AppFormatters.dateDayMonth(order.tanggalAcara),
          title: '${order.namaPaket} • ${order.namaPelanggan}',
          subtitle: '${order.rentangWaktuWib} • $venue',
          tone: FixxBadgeTone.emerald,
          route: '/pesanan/${order.idPemesanan}',
        ));
      } else if ((order.status == OrderStatus.editing ||
              order.status == OrderStatus.disputed) &&
          order.tenggatPengiriman != null) {
        items.add((
          sortDate: order.tenggatPengiriman!,
          dateLabel: AppFormatters.dateDayMonth(order.tenggatPengiriman!),
          title: 'Batas Kirim Hasil • ${order.namaPelanggan}',
          subtitle: '${order.namaPaket} • Batas 23:59 WIB',
          tone: FixxBadgeTone.warning,
          route: '/pesanan/${order.idPemesanan}',
        ));
      }
    }

    // Tambahkan 1 slot AVAILABLE terdekat yang belum ada order pada tanggal sama
    final availableDates = <String>{};
    for (final slot in slots) {
      if (slot.status != AvailabilityStatus.available) continue;
      final key =
          '${slot.tanggal.year}-${slot.tanggal.month}-${slot.tanggal.day}';
      if (availableDates.contains(key)) continue;
      final hasOrderSameDay = items.any(
        (i) =>
            i.sortDate.year == slot.tanggal.year &&
            i.sortDate.month == slot.tanggal.month &&
            i.sortDate.day == slot.tanggal.day,
      );
      if (hasOrderSameDay) continue;
      availableDates.add(key);
      items.add((
        sortDate: slot.tanggal,
        dateLabel: AppFormatters.dateDayMonth(slot.tanggal),
        title: 'Slot Tersedia • ${slot.rentangJam}',
        subtitle: 'Siap dipesan otomatis (Instant Booking)',
        tone: FixxBadgeTone.neutral,
        route: '/katalog',
      ));
      if (items.length >= 4) break;
    }

    items.sort((a, b) => a.sortDate.compareTo(b.sortDate));
    return items.take(4).toList();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(mitraSessionProvider);
    final wallet = ref.watch(walletProvider);
    final orders = ref.watch(ordersProvider);
    final packages = ref.watch(packagesProvider);
    final slots = ref.watch(calendarProvider);
    final notifications = ref.watch(notificationsProvider);
    final unreadCount = notifications.where((n) => !n.sudahDibaca).length;

    final hasAvatar = session.profile.avatarBytes != null ||
        (session.profile.avatarAsset != null &&
            session.profile.avatarAsset!.isNotEmpty);
    final hasPackage = packages.any((p) => p.aktif);
    final hasOpenSlot =
        slots.any((s) => s.status == AvailabilityStatus.available);
    final setupDoneCount =
        (hasAvatar ? 1 : 0) + (hasPackage ? 1 : 0) + (hasOpenSlot ? 1 : 0);
    final showSetupChecklist = setupDoneCount < 3;

    OrderRecord? latestOrder;
    if (orders.isNotEmpty) {
      final dpOrders =
          orders.where((o) => o.status == OrderStatus.dpPaid).toList();
      latestOrder = dpOrders.isNotEmpty ? dpOrders.first : orders.first;
    }

    final schedules = _buildDynamicSchedules(orders, slots);
    final studioName = session.profile.namaUsaha.isEmpty
        ? session.user.nama
        : session.profile.namaUsaha;
    final cityShort = session.profile.kota.isEmpty
        ? 'Indonesia'
        : session.profile.kota.split(',').first.trim();

    final studioInitials = studioName
        .trim()
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .take(2)
        .map((s) => s[0].toUpperCase())
        .join();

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
            child: RefreshIndicator(
              color: AppColors.emerald,
              backgroundColor: AppColors.white,
              onRefresh: () async {
                await Future.wait(<Future<void>>[
                  ref.read(ordersProvider.notifier).refresh(),
                  ref.read(walletProvider.notifier).refresh(),
                ]);
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenHorizontal,
                  vertical: AppSpacing.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // Top header studio + notifikasi M12
                    FixxFadeSlideIn(
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.ink,
                                width: 1.2,
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            alignment: Alignment.center,
                            child: session.profile.avatarBytes != null
                                ? Image.memory(
                                    session.profile.avatarBytes!,
                                    width: 44,
                                    height: 44,
                                    fit: BoxFit.cover,
                                  )
                                : Text(
                                    studioInitials.isEmpty
                                        ? 'LN'
                                        : studioInitials,
                                    style: AppTypography.bodySmall(
                                      color: AppColors.ink,
                                      weight: FontWeight.w700,
                                    ),
                                  ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  studioName,
                                  style: AppTypography.headingSection(
                                    weight: FontWeight.w700,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: <Widget>[
                                    Container(
                                      width: 7,
                                      height: 7,
                                      decoration: const BoxDecoration(
                                        color: AppColors.emerald,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        '$cityShort • Mitra Aktif',
                                        style: AppTypography.bodySmall(
                                          weight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Semantics(
                            button: true,
                            label: 'Pusat Notifikasi',
                            child: Material(
                              color: AppColors.white,
                              shape: const CircleBorder(
                                side: BorderSide(color: AppColors.borderControl),
                              ),
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: () => context.push('/notifikasi'),
                                child: SizedBox(
                                  width: AppSpacing.minTouchTarget,
                                  height: AppSpacing.minTouchTarget,
                                  child: Center(
                                    child: Stack(
                                      clipBehavior: Clip.none,
                                      children: <Widget>[
                                        const Icon(
                                          Icons.notifications_none_rounded,
                                          size: 22,
                                          color: AppColors.ink,
                                        ),
                                        if (unreadCount > 0)
                                          Positioned(
                                            top: 0,
                                            right: 1,
                                            child: Container(
                                              width: 8,
                                              height: 8,
                                              decoration: const BoxDecoration(
                                                color: AppColors.dangerDot,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Kartu Saldo Siap Tarik vs Dana Tertahan (Slide bersih -> M08B Dompet)
                    FixxFadeSlideIn(
                      delay: const Duration(milliseconds: 50),
                      child: FixxCard(
                        style: FixxCardStyle.outlined,
                        radius: 20,
                        onTap: () => context.push('/dompet'),
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                Text(
                                  'SALDO SIAP TARIK',
                                  style: AppTypography.captionMicro().copyWith(
                                    letterSpacing: 1.1,
                                  ),
                                ),
                                Text(
                                  'Dompet →',
                                  style: AppTypography.bodySmall(
                                    color: AppColors.emerald,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              AppFormatters.rupiah(wallet.saldoSiapTarik),
                              style: AppTypography.displayH1(),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            const Divider(),
                            const SizedBox(height: AppSpacing.md),
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        'Dana Tertahan',
                                        style: AppTypography.bodySmall(
                                          color: AppColors.textMuted,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        AppFormatters.rupiah(
                                          wallet.danaTertahan,
                                        ),
                                        style: AppTypography.priceHighlight(
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                FixxButton(
                                  label: 'Tarik Dana',
                                  compact: true,
                                  fullWidth: false,
                                  pill: true,
                                  onPressed: wallet.saldoSiapTarik > 0
                                      ? () => context.push('/dompet/tarik')
                                      : null,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    // Checklist Mulai Operasional (khusus akun baru sampai 3/3 selesai)
                    if (showSetupChecklist) ...<Widget>[
                      FixxFadeSlideIn(
                        delay: const Duration(milliseconds: 80),
                        child: FixxCard(
                          style: FixxCardStyle.outlined,
                          radius: 18,
                          child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  'Lengkapi Profil Mitra Anda',
                                  style: AppTypography.cardTitle(),
                                ),
                              ),
                              FixxStatusBadge(
                                label: '$setupDoneCount/3 Selesai',
                                tone: FixxBadgeTone.warning,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          ClipRRect(
                            borderRadius:
                                BorderRadius.circular(AppRadius.indicator),
                            child: LinearProgressIndicator(
                              value: setupDoneCount / 3,
                              minHeight: 4,
                              backgroundColor: AppColors.hairline,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.emerald,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _ChecklistRow(
                            done: hasAvatar,
                            label: 'Unggah foto profil studio',
                            onTap: () => context.go('/profil'),
                          ),
                          const Divider(),
                          _ChecklistRow(
                            done: hasPackage,
                            label: 'Buat paket layanan pertama',
                            onTap: () => context.go('/katalog?tab=paket'),
                          ),
                          const Divider(),
                          _ChecklistRow(
                            done: hasOpenSlot,
                            label: 'Atur slot ketersediaan kalender',
                            onTap: () => context.go('/katalog'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                ],

                // Seksi Pesanan Terbaru
                FixxFadeSlideIn(
                  delay: const Duration(milliseconds: 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      FixxSectionHeader(
                        title: 'Pesanan Terbaru',
                        actionLabel: 'Semua',
                        onAction: () => context.go('/pesanan'),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      if (latestOrder == null)
                        FixxEmptyState(
                          title: 'Belum ada pesanan masuk',
                          description:
                              'Lengkapi paket layanan dan buka slot kalender agar klien dapat memesan secara instan.',
                          icon: Icons.receipt_long_outlined,
                          actionLabel: 'Atur Paket & Slot',
                          onAction: () => context.go('/katalog?tab=paket'),
                        )
                      else
                        FixxCard(
                          style: FixxCardStyle.outlined,
                          radius: 18,
                          onTap: () => context
                              .push('/pesanan/${latestOrder!.idPemesanan}'),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: FixxStatusBadge(
                                        label: OrderStateMachine.statusLabel(
                                          latestOrder.status,
                                        ),
                                        showDot: true,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  Text(
                                    latestOrder.kodePesanan,
                                    style: AppTypography.captionMicro(),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                '${latestOrder.namaPaket} • ${latestOrder.durasiJam} Jam',
                                style: AppTypography.cardTitle(),
                              ),
                              const SizedBox(height: AppSpacing.xxs),
                              Text(
                                '${latestOrder.namaPelanggan} • ${AppFormatters.dateShort(latestOrder.tanggalAcara)} • ${latestOrder.rentangWaktuWib}',
                                style: AppTypography.bodySmall(tabular: true),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm,
                                  vertical: AppSpacing.xs,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.bgSurfaceSoft,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.mini),
                                  border: Border.all(color: AppColors.hairline),
                                ),
                                child: Text(
                                  'Tema: ${latestOrder.requestTemaJudul.split('•').first.trim()} • Moodboard terlampir',
                                  style: AppTypography.bodySmall(
                                    color: AppColors.textPrimary,
                                    weight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              FixxButton(
                                label: 'Buka Detail',
                                variant: FixxButtonVariant.secondaryInk,
                                compact: true,
                                pill: true,
                                onPressed: () => context.push(
                                  '/pesanan/${latestOrder!.idPemesanan}',
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                // Seksi Jadwal 7 Hari ke Depan (100% dinamis)
                FixxFadeSlideIn(
                  delay: const Duration(milliseconds: 150),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      FixxSectionHeader(
                        title: 'Jadwal 7 Hari ke Depan',
                        actionLabel: 'Kalender',
                        onAction: () => context.go('/katalog'),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      if (schedules.isEmpty)
                        FixxEmptyState(
                          title: 'Belum ada jadwal terbooking',
                          description:
                              'Buka slot ketersediaan agar klien dapat memesan.',
                          actionLabel: 'Atur Slot Jadwal',
                          onAction: () => context.go('/katalog'),
                        )
                      else
                        FixxCard(
                          style: FixxCardStyle.outlined,
                          radius: 18,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                            vertical: AppSpacing.xs,
                          ),
                          child: Column(
                            children: List<Widget>.generate(schedules.length, (i) {
                              final item = schedules[i];
                              return Column(
                                children: <Widget>[
                                  _ScheduleRow(
                                    dateLabel: item.dateLabel,
                                    title: item.title,
                                    subtitle: item.subtitle,
                                    tone: item.tone,
                                    onTap: () {
                                      if (item.route == '/katalog') {
                                        context.go('/katalog');
                                      } else {
                                        context.push(item.route);
                                      }
                                    },
                                  ),
                                  if (i < schedules.length - 1) const Divider(),
                                ],
                              );
                            }),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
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

class _ChecklistRow extends StatelessWidget {
  const _ChecklistRow({
    required this.done,
    required this.label,
    required this.onTap,
  });

  final bool done;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
        child: Row(
          children: <Widget>[
            Icon(
              done
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              size: 18,
              color: done ? AppColors.emerald : AppColors.textMuted,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                label,
                style: AppTypography.bodySmall(
                  color: done ? AppColors.textMuted : AppColors.textPrimary,
                  weight: done ? FontWeight.w400 : FontWeight.w600,
                ).copyWith(
                  decoration: done ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
            if (!done)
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

class _ScheduleRow extends StatelessWidget {
  const _ScheduleRow({
    required this.dateLabel,
    required this.title,
    required this.subtitle,
    required this.tone,
    required this.onTap,
  });

  final String dateLabel;
  final String title;
  final String subtitle;
  final FixxBadgeTone tone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg) = switch (tone) {
      FixxBadgeTone.emerald => (AppColors.emeraldSoft, AppColors.emeraldDeep),
      FixxBadgeTone.warning => (AppColors.warnBg, AppColors.ink),
      _ => (AppColors.bgSurfaceSoft, AppColors.textSecondary),
    };

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.control),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: <Widget>[
            Container(
              width: 58,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(AppRadius.mini),
              ),
              alignment: Alignment.center,
              child: Text(
                dateLabel,
                style: AppTypography.bodySmall(
                  color: fg,
                  weight: FontWeight.w700,
                  tabular: true,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: AppTypography.bodyMedium(
                      color: AppColors.textPrimary,
                      weight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTypography.bodySmall(tabular: true),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
