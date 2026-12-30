import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lensora/models/entities.dart';
import 'package:lensora/models/enums.dart';
import 'package:lensora/providers/mitra_providers.dart';
import 'package:lensora/theme/app_colors.dart';
import 'package:lensora/theme/app_spacing.dart';
import 'package:lensora/theme/app_typography.dart';
import 'package:lensora/utils/formatters.dart';
import 'package:lensora/widgets/app_buttons.dart';
import 'package:lensora/widgets/app_components.dart';
import 'package:lensora/widgets/app_inputs.dart';
import 'package:lensora/widgets/app_motion.dart';
import 'package:lensora/widgets/app_state_views.dart';

enum _OrderFilter { terjadwal, berjalan, selesai, keluhan }

/// M04 — Daftar Pesanan Mitra (Tab 2).
class OrdersListScreen extends ConsumerStatefulWidget {
  const OrdersListScreen({super.key});

  @override
  ConsumerState<OrdersListScreen> createState() => _OrdersListScreenState();
}

class _OrdersListScreenState extends ConsumerState<OrdersListScreen> {
  final _searchCtrl = TextEditingController();
  _OrderFilter? _selectedFilter;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  bool _matchesFilter(OrderRecord order, _OrderFilter filter) {
    return switch (filter) {
      _OrderFilter.terjadwal =>
        order.status == OrderStatus.dpPaid ||
            order.status == OrderStatus.reassignmentPending ||
            order.status == OrderStatus.awaitingDp,
      _OrderFilter.berjalan =>
        order.status == OrderStatus.onShoot ||
            order.status == OrderStatus.editing ||
            order.status == OrderStatus.previewReady ||
            order.status == OrderStatus.paidFull,
      _OrderFilter.selesai =>
        order.status == OrderStatus.completed ||
            order.status == OrderStatus.refunded ||
            order.status == OrderStatus.cancelled,
      _OrderFilter.keluhan => order.status == OrderStatus.disputed,
    };
  }

  @override
  Widget build(BuildContext context) {
    final allOrders = ref.watch(ordersProvider);
    final query = _searchCtrl.text.trim().toLowerCase();

    final filtered = allOrders.where((order) {
      if (_selectedFilter != null && !_matchesFilter(order, _selectedFilter!)) {
        return false;
      }
      if (query.isEmpty) return true;
      return order.kodePesanan.toLowerCase().contains(query) ||
          order.namaPelanggan.toLowerCase().contains(query) ||
          order.namaPaket.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.bgSurfaceSoft,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                AppSpacing.lg,
                AppSpacing.screenHorizontal,
                AppSpacing.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Semantics(
                    header: true,
                    child: Text('Pesanan', style: AppTypography.headingH2()),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  FixxSearchBar(
                    controller: _searchCtrl,
                    hintText: 'Cari #LNS atau nama klien...',
                    onChanged: (_) => setState(() {}),
                  ),
                ],
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenHorizontal,
              ),
              child: Row(
                children: <Widget>[
                  FixxFilterChip(
                    label: 'Terjadwal',
                    selected: _selectedFilter == _OrderFilter.terjadwal,
                    onTap: () => setState(() {
                      _selectedFilter =
                          _selectedFilter == _OrderFilter.terjadwal
                              ? null
                              : _OrderFilter.terjadwal;
                    }),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  FixxFilterChip(
                    label: 'Berjalan',
                    selected: _selectedFilter == _OrderFilter.berjalan,
                    onTap: () => setState(() {
                      _selectedFilter = _selectedFilter == _OrderFilter.berjalan
                          ? null
                          : _OrderFilter.berjalan;
                    }),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  FixxFilterChip(
                    label: 'Selesai',
                    selected: _selectedFilter == _OrderFilter.selesai,
                    onTap: () => setState(() {
                      _selectedFilter = _selectedFilter == _OrderFilter.selesai
                          ? null
                          : _OrderFilter.selesai;
                    }),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  FixxFilterChip(
                    label: 'Keluhan',
                    selected: _selectedFilter == _OrderFilter.keluhan,
                    onTap: () => setState(() {
                      _selectedFilter = _selectedFilter == _OrderFilter.keluhan
                          ? null
                          : _OrderFilter.keluhan;
                    }),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            const Divider(),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.emerald,
                backgroundColor: AppColors.white,
                onRefresh: () => ref.read(ordersProvider.notifier).refresh(),
                child: filtered.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding:
                            const EdgeInsets.all(AppSpacing.screenHorizontal),
                        children: <Widget>[
                          const SizedBox(height: AppSpacing.xxxl),
                          FixxEmptyState(
                            title: allOrders.isEmpty
                                ? 'Belum ada pesanan aktif'
                                : 'Tidak ada pesanan ditemukan',
                            description: allOrders.isEmpty
                                ? 'Pesanan terkonfirmasi akan langsung tampil di sini tanpa konfirmasi manual.'
                                : 'Ubah kata kunci pencarian atau pilih kategori filter lainnya.',
                            icon: Icons.receipt_long_outlined,
                            actionLabel: allOrders.isEmpty
                                ? 'Atur Slot Jadwal'
                                : 'Tampilkan Semua',
                            onAction: () {
                              if (allOrders.isEmpty) {
                                context.go('/katalog');
                              } else {
                                _searchCtrl.clear();
                                setState(() => _selectedFilter = null);
                              }
                            },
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
                            const SizedBox(height: AppSpacing.md),
                        itemBuilder: (context, index) {
                          final order = filtered[index];
                          return FixxFadeSlideIn(
                            key: ValueKey<String>(order.idPemesanan),
                            delay: Duration(milliseconds: 35 * index),
                            offsetY: 8,
                            child: _OrderListCard(
                              order: order,
                              onOpen: () =>
                                  context.push('/pesanan/${order.idPemesanan}'),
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

class _OrderListCard extends StatelessWidget {
  const _OrderListCard({
    required this.order,
    required this.onOpen,
  });

  final OrderRecord order;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final (String badgeText, FixxBadgeTone tone) = switch (order.status) {
      OrderStatus.dpPaid => (
          'Terkonfirmasi • Pra-Liputan',
          FixxBadgeTone.emerald,
        ),
      OrderStatus.reassignmentPending => (
          'Pengalihan Mitra • Pra-Liputan',
          FixxBadgeTone.warning,
        ),
      OrderStatus.onShoot => ('Sedang Liputan', FixxBadgeTone.emerald),
      OrderStatus.editing => ('Sedang Editing', FixxBadgeTone.warning),
      OrderStatus.previewReady => ('Pratinjau Siap', FixxBadgeTone.emerald),
      OrderStatus.paidFull => ('Lunas • Menunggu Selesai', FixxBadgeTone.emerald),
      OrderStatus.completed => ('Selesai', FixxBadgeTone.neutral),
      OrderStatus.disputed => ('Keluhan / Revisi', FixxBadgeTone.danger),
      _ => ('Terjadwal', FixxBadgeTone.neutral),
    };

    final String subtitleLine = switch (order.status) {
      OrderStatus.dpPaid || OrderStatus.reassignmentPending =>
        '${order.namaPelanggan} • ${AppFormatters.dateShort(order.tanggalAcara)} • ${order.rentangWaktuWib}',
      OrderStatus.editing || OrderStatus.onShoot =>
        '${order.namaPelanggan} • Batas kirim ${order.tenggatPengiriman != null ? AppFormatters.dateDayMonth(order.tenggatPengiriman!) : '-'}, 23:59 WIB (Sisa ${order.sisaHariTenggat ?? 2} hari)',
      OrderStatus.previewReady =>
        '${order.namaPelanggan} • Menunggu pelunasan 70% klien',
      OrderStatus.disputed =>
        '${order.namaPelanggan} • Mediasi aktif menunggu unggah revisi',
      _ =>
        '${order.namaPelanggan} • ${AppFormatters.dateShort(order.tanggalAcara)}',
    };

    final String metaLine = switch (order.status) {
      OrderStatus.dpPaid || OrderStatus.reassignmentPending =>
        'Tema: ${order.requestTemaJudul.split('•').first.trim()}',
      OrderStatus.editing || OrderStatus.onShoot =>
        'Dana Tertahan: ${AppFormatters.rupiah(order.totalHarga)}',
      _ => 'Estimasi bersih: ${AppFormatters.rupiah(order.estimasiBersih)}',
    };

    final String? ctaLabel = switch (order.status) {
      OrderStatus.dpPaid => 'Detail & Mulai Liputan',
      OrderStatus.onShoot || OrderStatus.editing || OrderStatus.disputed =>
        'Lanjut & Unggah Hasil',
      _ => null,
    };

    return FixxCard(
      style: FixxCardStyle.outlined,
      radius: 18,
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FixxStatusBadge(
                    label: badgeText,
                    tone: tone,
                    showDot: true,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                order.kodePesanan,
                style: AppTypography.captionMicro(),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '${order.namaPaket} • ${order.durasiJam} Jam',
            style: AppTypography.cardTitle(),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            subtitleLine,
            style: AppTypography.bodySmall(
              tabular: true,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            metaLine,
            style: AppTypography.bodySmall(
              color: AppColors.textPrimary,
              weight: FontWeight.w600,
              tabular: true,
            ),
          ),
          if (ctaLabel != null) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            FixxButton(
              label: ctaLabel,
              variant: order.status == OrderStatus.dpPaid
                  ? FixxButtonVariant.primary
                  : FixxButtonVariant.secondaryInk,
              compact: true,
              pill: true,
              onPressed: onOpen,
            ),
          ],
        ],
      ),
    );
  }
}
