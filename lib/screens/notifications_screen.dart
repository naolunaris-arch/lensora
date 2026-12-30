import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lensora/models/enums.dart';
import 'package:lensora/providers/mitra_providers.dart';
import 'package:lensora/theme/app_colors.dart';
import 'package:lensora/theme/app_spacing.dart';
import 'package:lensora/theme/app_typography.dart';
import 'package:lensora/widgets/app_components.dart';
import 'package:lensora/widgets/app_state_views.dart';

enum _NotifFilter { semua, booking, keuangan, ulasan }

/// M12 — Pusat Notifikasi Mitra (FCM: `Semua | Booking | Keuangan | Ulasan` + `Pengingat H-1`).
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  _NotifFilter _filter = _NotifFilter.semua;

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(notificationsProvider);
    final filtered = items.where((n) {
      return switch (_filter) {
        _NotifFilter.semua => true,
        _NotifFilter.booking =>
          n.kategori == NotificationCategory.booking ||
              n.kategori == NotificationCategory.pengingat,
        _NotifFilter.keuangan => n.kategori == NotificationCategory.keuangan,
        _NotifFilter.ulasan => n.kategori == NotificationCategory.ulasan,
      };
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.bgSurfaceSoft,
      appBar: FixxAppBar(
        title: 'Notifikasi',
        trailing: InkWell(
          onTap: () {
            ref.read(notificationsProvider.notifier).markAllRead();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Semua notifikasi ditandai sudah dibaca.'),
              ),
            );
          },
          borderRadius: BorderRadius.circular(AppRadius.mini),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSpacing.minTouchTarget,
            ),
            child: Center(
              widthFactor: 1.0,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  'Tandai dibaca',
                  style: AppTypography.bodySmall(
                    color: AppColors.emerald,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenHorizontal,
                vertical: AppSpacing.xs,
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: <Widget>[
                    FixxFilterChip(
                      label: 'Semua',
                      selected: _filter == _NotifFilter.semua,
                      onTap: () => setState(() => _filter = _NotifFilter.semua),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    FixxFilterChip(
                      label: 'Booking',
                      selected: _filter == _NotifFilter.booking,
                      onTap: () =>
                          setState(() => _filter = _NotifFilter.booking),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    FixxFilterChip(
                      label: 'Keuangan',
                      selected: _filter == _NotifFilter.keuangan,
                      onTap: () =>
                          setState(() => _filter = _NotifFilter.keuangan),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    FixxFilterChip(
                      label: 'Ulasan',
                      selected: _filter == _NotifFilter.ulasan,
                      onTap: () =>
                          setState(() => _filter = _NotifFilter.ulasan),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.emerald,
                backgroundColor: AppColors.white,
                onRefresh: () =>
                    ref.read(notificationsProvider.notifier).refresh(),
                child: filtered.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding:
                            const EdgeInsets.all(AppSpacing.screenHorizontal),
                        children: const <Widget>[
                          SizedBox(height: AppSpacing.xxxl),
                          FixxEmptyState(
                            title: 'Belum ada notifikasi',
                            description:
                                'Pemberitahuan pesanan baru, pengingat H-1, dan pencairan dana akan muncul di sini.',
                            icon: Icons.notifications_none_rounded,
                          ),
                        ],
                      )
                    : ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.screenHorizontal,
                          vertical: AppSpacing.lg,
                        ),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.sm),
                        itemBuilder: (context, index) {
                          final item = filtered[index];
                          final tone = switch (item.kategori) {
                            NotificationCategory.pengingat =>
                              FixxBadgeTone.warning,
                            NotificationCategory.booking =>
                              FixxBadgeTone.emerald,
                            NotificationCategory.keuangan =>
                              FixxBadgeTone.neutral,
                            NotificationCategory.ulasan => FixxBadgeTone.danger,
                          };

                          return FixxCard(
                            style: FixxCardStyle.outlined,
                            radius: 18,
                            onTap: () {
                              ref
                                  .read(notificationsProvider.notifier)
                                  .markRead(item.idNotifikasi);
                              if (item.tautan.startsWith('/katalog')) {
                                context.go(item.tautan);
                              } else {
                                context.push(item.tautan);
                              }
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Row(
                                  children: <Widget>[
                                    FixxStatusBadge(
                                      label: item.kategori.label,
                                      tone: tone,
                                    ),
                                    const Spacer(),
                                    if (!item.sudahDibaca) ...<Widget>[
                                      Container(
                                        width: 7,
                                        height: 7,
                                        decoration: const BoxDecoration(
                                          color: AppColors.dangerDot,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                    ],
                                    Text(
                                      item.waktuSingkat,
                                      style: AppTypography.captionMicro(
                                        weight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  item.judul,
                                  style: AppTypography.cardTitle(),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.pesan,
                                  style: AppTypography.bodySmall(tabular: true),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
