import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lensora/models/entities.dart';
import 'package:lensora/models/enums.dart';
import 'package:lensora/models/order_state_machine.dart';
import 'package:lensora/providers/mitra_providers.dart';
import 'package:lensora/repositories/mock_mitra_repository.dart';
import 'package:lensora/theme/app_colors.dart';
import 'package:lensora/theme/app_spacing.dart';
import 'package:lensora/theme/app_typography.dart';
import 'package:lensora/utils/device_file_picker.dart';
import 'package:lensora/utils/formatters.dart';
import 'package:lensora/widgets/app_buttons.dart';
import 'package:lensora/widgets/app_components.dart';
import 'package:lensora/widgets/app_inputs.dart';
import 'package:lensora/widgets/app_state_views.dart';
import 'package:lensora/widgets/watermark_photo.dart';

/// Tab 3 Katalog (BottomTab persisten) dengan 3 sub-tab:
/// - `M07` Kalender Slot Real-Time
/// - `M07B` Paket & Durasi Liputan
/// - `M07C` Portofolio Auto-Watermark
class KatalogScreen extends ConsumerStatefulWidget {
  const KatalogScreen({super.key, this.initialSubTab = 0});

  final int initialSubTab;

  @override
  ConsumerState<KatalogScreen> createState() => _KatalogScreenState();
}

class _KatalogScreenState extends ConsumerState<KatalogScreen>
    with SingleTickerProviderStateMixin {
  late int _subTabIndex;
  late final AnimationController _fadeCtrl;
  late final Animation<double> _fadeAnim;
  final GlobalKey<PackagesTabViewState> _packagesKey =
      GlobalKey<PackagesTabViewState>();

  static const List<String> _tabs = <String>[
    'Kalender',
    'Paket',
    'Portofolio',
  ];

  @override
  void initState() {
    super.initState();
    _subTabIndex = widget.initialSubTab.clamp(0, 2);
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
      value: 1.0,
    );
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOutCubic);
  }

  @override
  void didUpdateWidget(covariant KatalogScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = widget.initialSubTab.clamp(0, 2);
    if (next != oldWidget.initialSubTab.clamp(0, 2) && next != _subTabIndex) {
      setState(() => _subTabIndex = next);
      _fadeCtrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  void _selectSubTab(int index) {
    if (index == _subTabIndex) return;
    setState(() => _subTabIndex = index);
    _fadeCtrl.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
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
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text('Katalog', style: AppTypography.headingH2()),
                    ),
                  ),
                  if (_subTabIndex == 1)
                    InkWell(
                      onTap: () => _packagesKey.currentState?.openEditor(),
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
                              '+ Baru',
                              style: AppTypography.bodySmall(
                                color: AppColors.emerald,
                                weight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // 3 Sub-tab Pill Bar (`Kalender | Paket | Portofolio`)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                0,
                AppSpacing.screenHorizontal,
                AppSpacing.sm,
              ),
              child: Row(
                children: List<Widget>.generate(_tabs.length, (index) {
                  final active = _subTabIndex == index;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: index < _tabs.length - 1 ? AppSpacing.xs : 0,
                      ),
                      child: Semantics(
                        button: true,
                        selected: active,
                        label: 'Sub-tab ${_tabs[index]}',
                        child: InkWell(
                          onTap: () => _selectSubTab(index),
                          borderRadius: BorderRadius.circular(AppRadius.full),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              minHeight: AppSpacing.minTouchTarget,
                            ),
                            child: Center(
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                width: double.infinity,
                                height: 38,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color:
                                      active ? AppColors.ink : AppColors.white,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.full),
                                  border: active
                                      ? null
                                      : Border.all(
                                          color: AppColors.borderControl,
                                        ),
                                ),
                                child: Text(
                                  _tabs[index],
                                  style: AppTypography.bodySmall(
                                    color: active
                                        ? AppColors.white
                                        : AppColors.textSecondary,
                                    weight: FontWeight.w600,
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
            ),
            const Divider(),
            Expanded(
              child: FadeTransition(
                opacity: _fadeAnim,
                child: IndexedStack(
                  index: _subTabIndex,
                  children: <Widget>[
                    const CalendarTabView(),
                    PackagesTabView(key: _packagesKey),
                    const PortfolioTabView(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// M07 — Kalender Slot Real-Time dengan navigasi bulan penuh (`>= H-1`)
/// serta tambah/hapus slot jam kustom (slot `BOOKED` tetap terkunci ketat).
class CalendarTabView extends ConsumerStatefulWidget {
  const CalendarTabView({super.key});

  @override
  ConsumerState<CalendarTabView> createState() => _CalendarTabViewState();
}

class _CalendarTabViewState extends ConsumerState<CalendarTabView> {
  late DateTime _displayedMonth;
  late DateTime _selectedDate;

  static const List<String> _weekdays = <String>[
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  static const List<String> _hourChoices = <String>[
    '06:00',
    '07:00',
    '08:00',
    '09:00',
    '10:00',
    '11:00',
    '12:00',
    '13:00',
    '14:00',
    '15:00',
    '16:00',
    '17:00',
    '18:00',
    '19:00',
    '20:00',
    '21:00',
    '22:00',
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day).add(
      const Duration(days: 1),
    );
    _displayedMonth = DateTime(tomorrow.year, tomorrow.month);
    _selectedDate = tomorrow;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(calendarProvider.notifier).ensureSlotsForDate(_selectedDate);
      }
    });
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _isPastOrToday(DateTime day) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return !DateTime(day.year, day.month, day.day).isAfter(today);
  }

  List<DateTime?> _monthCells(DateTime month) {
    final first = DateTime(month.year, month.month);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leadingBlanks = first.weekday - 1; // Senin = 1 -> 0 blanks
    return <DateTime?>[
      ...List<DateTime?>.filled(leadingBlanks, null),
      ...List<DateTime?>.generate(
        daysInMonth,
        (i) => DateTime(month.year, month.month, i + 1),
      ),
    ];
  }

  void _changeMonth(int delta) {
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month + delta,
      );
    });
  }

  void _openAddCustomSlotSheet() {
    var startHour = '09:00';
    var endHour = '13:00';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Tambah Slot Jam • ${AppFormatters.dateShort(_selectedDate)}',
                      style: AppTypography.headingSection(),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Jam Mulai (WIB)',
                      style: AppTypography.bodySmall(
                        color: AppColors.textPrimary,
                        weight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    SizedBox(
                      height: 48,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _hourChoices.length - 1,
                        separatorBuilder: (_, _) =>
                            const SizedBox(width: AppSpacing.xs),
                        itemBuilder: (_, idx) {
                          final hour = _hourChoices[idx];
                          return FixxFilterChip(
                            label: hour,
                            selected: startHour == hour,
                            onTap: () => setSheetState(() => startHour = hour),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Jam Selesai (WIB)',
                      style: AppTypography.bodySmall(
                        color: AppColors.textPrimary,
                        weight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    SizedBox(
                      height: 48,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _hourChoices.length - 1,
                        separatorBuilder: (_, _) =>
                            const SizedBox(width: AppSpacing.xs),
                        itemBuilder: (_, idx) {
                          final hour = _hourChoices[idx + 1];
                          return FixxFilterChip(
                            label: hour,
                            selected: endHour == hour,
                            onTap: () => setSheetState(() => endHour = hour),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    FixxButton(
                      label: 'Tambahkan Slot',
                      pill: true,
                      onPressed: () {
                        try {
                          ref.read(calendarProvider.notifier).addCustomSlot(
                                date: _selectedDate,
                                jamMulai: startHour,
                                jamSelesai: endHour,
                              );
                          Navigator.of(sheetCtx).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Slot $startHour - $endHour WIB ditambahkan.',
                              ),
                            ),
                          );
                        } on DomainRuleException catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(e.message)),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final allSlots = ref.watch(calendarProvider);
    final selectedDaySlots = allSlots
        .where((s) => _sameDay(s.tanggal, _selectedDate))
        .toList()
      ..sort((a, b) => a.jamMulai.compareTo(b.jamMulai));
    final cells = _monthCells(_displayedMonth);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenHorizontal,
        vertical: AppSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          FixxCard(
            style: FixxCardStyle.outlined,
            radius: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // Navigasi Bulan Penuh (`<` Bulan Tahun `>`)
                Row(
                  children: <Widget>[
                    IconButton(
                      onPressed: () => _changeMonth(-1),
                      tooltip: 'Bulan sebelumnya',
                      icon: const Icon(
                        Icons.chevron_left_rounded,
                        size: 22,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        AppFormatters.monthYear(_displayedMonth),
                        style: AppTypography.headingSection(),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      onPressed: () => _changeMonth(1),
                      tooltip: 'Bulan berikutnya',
                      icon: const Icon(
                        Icons.chevron_right_rounded,
                        size: 22,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxs),
                Center(
                  child: Text(
                    'Pemesanan klien minimal H-1 (esok hari)',
                    style: AppTypography.captionMicro(),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Header hari
                Row(
                  children: _weekdays
                      .map(
                        (d) => Expanded(
                          child: Center(
                            child: Text(
                              d,
                              style: AppTypography.captionMicro(tabular: false),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: AppSpacing.xs),

                // Grid 1 bulan penuh
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: cells.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    crossAxisSpacing: 6,
                    mainAxisSpacing: 6,
                  ),
                  itemBuilder: (context, index) {
                    final day = cells[index];
                    if (day == null) return const SizedBox.shrink();

                    final isSelected = _sameDay(day, _selectedDate);
                    final daySlots =
                        allSlots.where((s) => _sameDay(s.tanggal, day)).toList();
                    final hasBooked = daySlots.any(
                      (s) => s.status == AvailabilityStatus.booked,
                    );
                    final hasLocked = daySlots.any(
                      (s) => s.status == AvailabilityStatus.locked,
                    );
                    final allOffline = daySlots.isNotEmpty &&
                        daySlots.every(
                          (s) => s.status == AvailabilityStatus.offline,
                        );
                    final pastOrToday = _isPastOrToday(day);

                    Color bg = AppColors.white;
                    Color fg = AppColors.textPrimary;
                    Color? border = AppColors.hairline;

                    if (isSelected) {
                      bg = AppColors.emerald;
                      fg = AppColors.white;
                      border = null;
                    } else if (hasBooked) {
                      bg = AppColors.emeraldSoft;
                      fg = AppColors.emeraldDeep;
                      border = AppColors.emeraldBorder;
                    } else if (hasLocked) {
                      bg = AppColors.warnBg;
                      fg = AppColors.ink;
                      border = AppColors.warnBorder;
                    } else if (allOffline || pastOrToday) {
                      bg = AppColors.bgSurfaceSoft;
                      fg = AppColors.textMuted;
                      border = null;
                    }

                    return Semantics(
                      button: !pastOrToday,
                      selected: isSelected,
                      label: hasBooked
                          ? 'Tanggal ${AppFormatters.dateShort(day)}, sudah dipesan'
                          : 'Tanggal ${AppFormatters.dateShort(day)}',
                      child: InkWell(
                        onTap: pastOrToday
                            ? null
                            : () {
                                ref
                                    .read(calendarProvider.notifier)
                                    .ensureSlotsForDate(day);
                                setState(() => _selectedDate = day);
                              },
                        borderRadius: BorderRadius.circular(AppRadius.mini),
                        child: Container(
                          decoration: BoxDecoration(
                            color: bg,
                            borderRadius: BorderRadius.circular(AppRadius.mini),
                            border:
                                border == null ? null : Border.all(color: border),
                          ),
                          alignment: Alignment.center,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Text(
                                '${day.day}',
                                style: AppTypography.bodyMedium(
                                  color: fg,
                                  weight: (isSelected || hasBooked)
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                  tabular: true,
                                ),
                              ),
                              if (hasBooked)
                                Container(
                                  width: 5,
                                  height: 5,
                                  margin: const EdgeInsets.only(top: 1),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.white
                                        : AppColors.emerald,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                const Divider(),
                const SizedBox(height: AppSpacing.sm),

                // Legenda status kalender
                const Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.xs,
                  children: <Widget>[
                    _LegendDot(color: AppColors.emerald, label: 'Dipilih'),
                    _LegendDot(
                      color: AppColors.emeraldSoft,
                      borderColor: AppColors.emerald,
                      label: 'Dipesan',
                    ),
                    _LegendDot(
                      color: AppColors.warnBg,
                      borderColor: AppColors.warnFg,
                      label: 'Menunggu Bayar',
                    ),
                    _LegendDot(
                      color: AppColors.bgSurfaceSoft,
                      borderColor: AppColors.borderControl,
                      label: 'Libur',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          // Detail slot + tombol tambah slot jam kustom
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Slot ${AppFormatters.dateShort(_selectedDate)}',
                      style: AppTypography.headingSection(),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Slot yang sudah dipesan tidak dapat diubah.',
                      style: AppTypography.bodySmall(
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: _openAddCustomSlotSheet,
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
                        '+ Tambah Slot',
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
          const SizedBox(height: AppSpacing.md),

          if (selectedDaySlots.isEmpty)
            FixxEmptyState(
              title: 'Belum ada slot jam pada tanggal ini',
              description:
                  'Tambahkan rentang jam kerja agar klien dapat memesan.',
              actionLabel: 'Tambah Slot Jam',
              onAction: _openAddCustomSlotSheet,
            )
          else
            ...selectedDaySlots.map(
              (slot) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _SlotRow(
                  slot: slot,
                  onToggle: () {
                    try {
                      ref
                          .read(calendarProvider.notifier)
                          .toggleSlotAvailability(slot.idKetersediaan);
                    } on DomainRuleException catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(e.message)),
                      );
                    }
                  },
                  onDelete: () {
                    try {
                      ref
                          .read(calendarProvider.notifier)
                          .deleteSlot(slot.idKetersediaan);
                    } on DomainRuleException catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(e.message)),
                      );
                    }
                  },
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.lg),

          FixxButton(
            label: 'Blokir Tanggal / Order Offline',
            variant: FixxButtonVariant.outline,
            pill: true,
            onPressed: () {
              ref
                  .read(calendarProvider.notifier)
                  .blockRemainingSlotsForDate(_selectedDate);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Slot tersisa pada ${AppFormatters.dateShort(_selectedDate)} diblokir tanpa mengubah pesanan aktif.',
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Icon(
                Icons.cloud_done_outlined,
                size: 15,
                color: AppColors.emerald,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'Perubahan slot tersimpan otomatis real-time.',
                  style: AppTypography.bodySmall(
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.color,
    required this.label,
    this.borderColor,
  });

  final Color color;
  final Color? borderColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
            border:
                borderColor == null ? null : Border.all(color: borderColor!),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppTypography.bodySmall(),
        ),
      ],
    );
  }
}

class _SlotRow extends StatelessWidget {
  const _SlotRow({
    required this.slot,
    required this.onToggle,
    required this.onDelete,
  });

  final AvailabilitySlot slot;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isAvailable = slot.status == AvailabilityStatus.available;
    final isLockedOrBooked = slot.status == AvailabilityStatus.booked ||
        slot.status == AvailabilityStatus.locked;

    final cardStyle = switch (slot.status) {
      AvailabilityStatus.available => FixxCardStyle.emeraldSoft,
      AvailabilityStatus.locked => FixxCardStyle.warn,
      AvailabilityStatus.booked => FixxCardStyle.outlined,
      AvailabilityStatus.offline => FixxCardStyle.outlined,
    };

    final statusColor = switch (slot.status) {
      AvailabilityStatus.available => AppColors.emeraldDeep,
      AvailabilityStatus.locked => AppColors.ink,
      AvailabilityStatus.booked => AppColors.textMuted,
      AvailabilityStatus.offline => AppColors.textSecondary,
    };

    return FixxCard(
      style: cardStyle,
      onTap: onToggle,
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
                Text(
                  slot.rentangJam,
                  style: AppTypography.bodyMain(
                    weight: FontWeight.w600,
                    tabular: true,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  slot.status.label,
                  style: AppTypography.bodySmall(
                    color: statusColor,
                    weight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (isLockedOrBooked)
            const Padding(
              padding: EdgeInsets.all(10),
              child: Icon(
                Icons.lock_outline_rounded,
                size: 18,
                color: AppColors.textMuted,
              ),
            )
          else ...<Widget>[
            IconButton(
              onPressed: onDelete,
              tooltip: 'Hapus slot ${slot.rentangJam}',
              icon: const Icon(
                Icons.delete_outline_rounded,
                size: 18,
                color: AppColors.textMuted,
              ),
            ),
            Switch(
              value: isAvailable,
              onChanged: (_) => onToggle(),
            ),
          ],
        ],
      ),
    );
  }
}

/// M07B — Katalog: Paket & Durasi Liputan (`durasi_jam`, estimasi hasil, transport, DP 30%).
class PackagesTabView extends ConsumerStatefulWidget {
  const PackagesTabView({super.key});

  @override
  ConsumerState<PackagesTabView> createState() => PackagesTabViewState();
}

class PackagesTabViewState extends ConsumerState<PackagesTabView> {
  void openEditor({ServicePackage? existing}) {
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (_) => _PackageEditorSheet(
        existing: existing,
        onSave: (pkg) {
          ref.read(packagesProvider.notifier).upsertPackage(pkg);
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Paket "${pkg.namaPaket}" berhasil disimpan.')),
          );
        },
        onDelete: existing == null
            ? null
            : () {
                ref
                    .read(packagesProvider.notifier)
                    .deletePackage(existing.idPaket);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Paket "${existing.namaPaket}" dihapus.'),
                  ),
                );
              },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final packages = ref.watch(packagesProvider);
    final activeCount = packages.where((p) => p.aktif).length;

    return ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenHorizontal,
        vertical: AppSpacing.lg,
      ),
      children: <Widget>[
        if (packages.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xl),
            child: FixxEmptyState(
              title: 'Belum ada paket layanan',
              description:
                  'Buat paket pertama dengan durasi liputan, harga transparan, dan estimasi pengiriman hasil.',
              icon: Icons.inventory_2_outlined,
              actionLabel: 'Buat Paket Pertama',
              onAction: openEditor,
            ),
          )
        else ...<Widget>[
          Text(
            '$activeCount paket aktif tampil di Web Klien',
            style: AppTypography.bodySmall(
              weight: FontWeight.w500,
              tabular: true,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ...packages.map((pkg) {
            final transportText = pkg.biayaTransport == 0
                ? 'Transport Gratis'
                : 'Transport ${AppFormatters.rupiah(pkg.biayaTransport)}';
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: FixxCard(
                style: FixxCardStyle.outlined,
                radius: 18,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                pkg.namaPaket,
                                style: AppTypography.cardTitle(),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${pkg.jenisJasaDisplay} • ${pkg.durasiJam} Jam • Hasil ${pkg.estimasiSelesaiHari} Hari',
                                style: AppTypography.bodySmall(
                                  weight: FontWeight.w500,
                                  tabular: true,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: pkg.aktif,
                          onChanged: (_) => ref
                              .read(packagesProvider.notifier)
                              .toggleActive(pkg.idPaket),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      AppFormatters.rupiah(pkg.harga),
                      style: AppTypography.priceHighlight(fontSize: 16),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            '$transportText • Uang Muka ${pkg.persenDp}%',
                            style: AppTypography.bodySmall(
                              color: AppColors.textMuted,
                              tabular: true,
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () => openEditor(existing: pkg),
                          borderRadius: BorderRadius.circular(AppRadius.mini),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              minHeight: AppSpacing.minTouchTarget,
                            ),
                            child: Center(
                              widthFactor: 1.0,
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 6),
                                child: Text(
                                  'Ubah paket',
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
                  ],
                ),
              ),
            );
          }),
        ],
      ],
    );
  }
}

class _PackageEditorSheet extends StatefulWidget {
  const _PackageEditorSheet({
    required this.existing,
    required this.onSave,
    this.onDelete,
  });

  final ServicePackage? existing;
  final ValueChanged<ServicePackage> onSave;
  final VoidCallback? onDelete;

  @override
  State<_PackageEditorSheet> createState() => _PackageEditorSheetState();
}

class _PackageEditorSheetState extends State<_PackageEditorSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _durCtrl;
  late final TextEditingController _estCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _transportCtrl;
  late final TextEditingController _descCtrl;
  late ServiceType _selectedType;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _nameCtrl = TextEditingController(text: existing?.namaPaket ?? '');
    _durCtrl = TextEditingController(
      text: (existing?.durasiJam ?? 4).toString(),
    );
    _estCtrl = TextEditingController(
      text: (existing?.estimasiSelesaiHari ?? 5).toString(),
    );
    _priceCtrl = TextEditingController(
      text: existing != null
          ? AppFormatters.thousandSeparated(existing.harga)
          : '2.000.000',
    );
    _transportCtrl = TextEditingController(
      text: existing != null
          ? AppFormatters.thousandSeparated(existing.biayaTransport)
          : '0',
    );
    _descCtrl = TextEditingController(text: existing?.deskripsi ?? '');
    _selectedType = existing?.jenisJasa ?? ServiceType.keduanya;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _durCtrl.dispose();
    _estCtrl.dispose();
    _priceCtrl.dispose();
    _transportCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final nama = _nameCtrl.text.trim();
    final durasi = int.tryParse(_durCtrl.text.trim()) ?? 0;
    final est = int.tryParse(_estCtrl.text.trim()) ?? 0;
    final harga = AppFormatters.parseRupiah(_priceCtrl.text);
    final transport = AppFormatters.parseRupiah(_transportCtrl.text);
    if (nama.isEmpty || durasi <= 0 || est <= 0 || harga <= 0) {
      setState(() {
        _errorText =
            'Nama paket, durasi jam, estimasi hari, dan harga wajib valid.';
      });
      return;
    }
    final existing = widget.existing;
    final pkg = ServicePackage(
      idPaket:
          existing?.idPaket ?? 'pkg-${DateTime.now().millisecondsSinceEpoch}',
      idPenyedia: MockMitraRepository.mitraProfileId,
      idKategori: existing?.idKategori ?? 'cat-wedding',
      namaPaket: nama,
      jenisJasa: _selectedType,
      durasiJam: durasi,
      estimasiSelesaiHari: est,
      harga: harga,
      biayaTransport: transport,
      deskripsi: _descCtrl.text.trim(),
      aktif: existing?.aktif ?? true,
    );
    Navigator.of(context).pop();
    widget.onSave(pkg);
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
              existing == null ? 'Buat Paket Baru' : 'Ubah Paket Layanan',
              style: AppTypography.headingSection(),
            ),
            const SizedBox(height: AppSpacing.md),
            FixxTextField(
              label: 'Nama Paket',
              controller: _nameCtrl,
              hintText: 'Contoh: Prewedding Outdoor 4 Jam',
              showIdleBorder: true,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Jenis Jasa',
              style: AppTypography.bodySmall(
                color: AppColors.textPrimary,
                weight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              children: ServiceType.values.map((t) {
                return FixxFilterChip(
                  label: t.label,
                  selected: _selectedType == t,
                  onTap: () => setState(() => _selectedType = t),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: <Widget>[
                Expanded(
                  child: FixxTextField(
                    label: 'Durasi (Jam)',
                    controller: _durCtrl,
                    keyboardType: TextInputType.number,
                    tabularNumbers: true,
                    showIdleBorder: true,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: FixxTextField(
                    label: 'Estimasi Hasil (Hari)',
                    controller: _estCtrl,
                    keyboardType: TextInputType.number,
                    tabularNumbers: true,
                    showIdleBorder: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: <Widget>[
                Expanded(
                  child: FixxTextField(
                    label: 'Harga Paket (Rp)',
                    controller: _priceCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: <RupiahInputFormatter>[
                      RupiahInputFormatter(),
                    ],
                    tabularNumbers: true,
                    showIdleBorder: true,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: FixxTextField(
                    label: 'Transport (Rp)',
                    controller: _transportCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: <RupiahInputFormatter>[
                      RupiahInputFormatter(),
                    ],
                    tabularNumbers: true,
                    showIdleBorder: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            FixxTextField(
              label: 'Deskripsi Fasilitas Paket',
              controller: _descCtrl,
              hintText: 'Rincian jumlah foto/video & fasilitas...',
              maxLines: 2,
              showIdleBorder: true,
            ),
            if (_errorText != null) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              Text(
                _errorText!,
                style: AppTypography.bodySmall(color: AppColors.dangerFg),
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            FixxButton(
              label: 'Simpan Paket',
              pill: true,
              onPressed: _submit,
            ),
            if (widget.onDelete != null) ...<Widget>[
              const SizedBox(height: AppSpacing.xs),
              FixxButton(
                label: 'Hapus Paket',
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

/// M07C — Katalog: Portofolio Auto-Watermark (`12 / 20 Karya`, pilih file dari perangkat,
/// pratinjau layar penuh, ubah judul/kategori, dan hapus karya).
class PortfolioTabView extends ConsumerStatefulWidget {
  const PortfolioTabView({super.key});

  @override
  ConsumerState<PortfolioTabView> createState() => _PortfolioTabViewState();
}

class _PortfolioTabViewState extends ConsumerState<PortfolioTabView> {
  String _selectedCategory = 'Semua';

  static const List<String> _categories = <String>[
    'Semua',
    'Wedding',
    'Event',
    'Family',
  ];

  Future<void> _pickAndUploadPortfolio() async {
    final result = await DeviceFilePicker.pickPortfolioMedia();
    if (!mounted) return;

    if (result.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.error!)),
      );
      return;
    }

    final file = result.file;
    if (file == null) return;

    _openConfirmSheet(file);
  }

  void _openConfirmSheet(PickedDeviceFile pickedFile) {
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (_) => _PortfolioFormSheet(
        pickedFile: pickedFile,
        initialTitle: pickedFile.cleanTitle,
        initialCategory: 'Wedding',
        headerTitle: 'Unggah Karya Portofolio',
        submitLabel: 'Simpan & Terapkan Auto-Watermark',
        onSubmit: (title, category) {
          try {
            ref.read(portfolioProvider.notifier).addPortfolio(
                  judul: title,
                  kategoriLabel: category,
                  assetPath: pickedFile.pathOrUri,
                  jenisMedia:
                      pickedFile.isVideo ? MediaType.video : MediaType.photo,
                  mediaBytes: pickedFile.bytes,
                );
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Karya "$title" berhasil diunggah dengan watermark LENSORA.',
                ),
              ),
            );
          } on DomainRuleException catch (e) {
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(e.message)),
            );
          }
        },
      ),
    );
  }

  void _openEditPortfolioSheet(PortfolioItem item) {
    final initCategory = const <String>['Wedding', 'Event', 'Family']
            .contains(item.kategoriLabel)
        ? item.kategoriLabel
        : 'Wedding';
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (_) => _PortfolioFormSheet(
        initialTitle: item.judul,
        initialCategory: initCategory,
        headerTitle: 'Ubah Detail Karya',
        submitLabel: 'Simpan Perubahan',
        onSubmit: (title, category) {
          ref.read(portfolioProvider.notifier).updatePortfolio(
                idPortofolio: item.idPortofolio,
                judul: title,
                kategoriLabel: category,
              );
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Detail karya portofolio diperbarui.'),
            ),
          );
        },
      ),
    );
  }

  void _openFullscreenPreview(PortfolioItem item) {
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
                height: 290,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(item.judul, style: AppTypography.headingSection()),
              const SizedBox(height: 2),
              Text(
                'Kategori ${item.kategoriLabel} • Watermark publik aktif',
                style: AppTypography.bodySmall(),
              ),
              const SizedBox(height: AppSpacing.lg),
              FixxButton(
                label: 'Ubah Judul & Kategori',
                variant: FixxButtonVariant.outline,
                compact: true,
                pill: true,
                onPressed: () {
                  Navigator.of(dialogCtx).pop();
                  _openEditPortfolioSheet(item);
                },
              ),
              const SizedBox(height: AppSpacing.xs),
              FixxButton(
                label: 'Hapus Karya',
                variant: FixxButtonVariant.destructiveText,
                compact: true,
                pill: true,
                onPressed: () {
                  ref
                      .read(portfolioProvider.notifier)
                      .removePortfolio(item.idPortofolio);
                  Navigator.of(dialogCtx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Karya "${item.judul}" dihapus.')),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allItems = ref.watch(portfolioProvider);
    final filtered = _selectedCategory == 'Semua'
        ? allItems
        : allItems
            .where((p) => p.kategoriLabel == _selectedCategory)
            .toList();

    return Column(
      children: <Widget>[
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenHorizontal,
              vertical: AppSpacing.lg,
            ),
            children: <Widget>[
              Align(
                alignment: Alignment.centerLeft,
                child: FixxStatusBadge(
                  label:
                      '${allItems.length} / ${PortfolioNotifier.maxPortfolioItems} Karya • Auto-Watermark Aktif',
                  showDot: true,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _categories.map((cat) {
                    return Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.xs),
                      child: FixxFilterChip(
                        label: cat,
                        selected: _selectedCategory == cat,
                        onTap: () => setState(() => _selectedCategory = cat),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (filtered.isEmpty)
                FixxEmptyState(
                  title: 'Belum ada karya pada kategori ini',
                  description:
                      'Unggah foto atau video karya asli dari perangkat Anda.',
                  icon: Icons.photo_library_outlined,
                  actionLabel: 'Unggah Karya',
                  onAction: _pickAndUploadPortfolio,
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filtered.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: AppSpacing.sm,
                    mainAxisSpacing: AppSpacing.md,
                    childAspectRatio: 0.90,
                  ),
                  itemBuilder: (context, index) {
                    final item = filtered[index];
                    return FixxCard(
                      style: FixxCardStyle.outlined,
                      padding: const EdgeInsets.all(AppSpacing.xs),
                      onTap: () => _openFullscreenPreview(item),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(
                            child: WatermarkPhoto(
                              assetPath: item.urlWatermark,
                              imageBytes: item.mediaBytes,
                              isVideo: item.jenisMedia == MediaType.video,
                              semanticLabel: 'Portofolio ${item.judul}',
                              height: double.infinity,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Text(
                              item.judul,
                              style: AppTypography.bodySmall(
                                color: AppColors.textPrimary,
                                weight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              const SizedBox(height: AppSpacing.xl),
              FixxButton(
                label: 'Unggah Karya',
                pill: true,
                onPressed: _pickAndUploadPortfolio,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PortfolioFormSheet extends StatefulWidget {
  const _PortfolioFormSheet({
    this.pickedFile,
    required this.initialTitle,
    required this.initialCategory,
    required this.headerTitle,
    required this.submitLabel,
    required this.onSubmit,
  });

  final PickedDeviceFile? pickedFile;
  final String initialTitle;
  final String initialCategory;
  final String headerTitle;
  final String submitLabel;
  final void Function(String title, String category) onSubmit;

  @override
  State<_PortfolioFormSheet> createState() => _PortfolioFormSheetState();
}

class _PortfolioFormSheetState extends State<_PortfolioFormSheet> {
  late final TextEditingController _titleCtrl;
  late String _category;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.initialTitle);
    _category = widget.initialCategory;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pickedFile = widget.pickedFile;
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
            Text(widget.headerTitle, style: AppTypography.headingSection()),
            if (pickedFile != null) ...<Widget>[
              const SizedBox(height: 4),
              Text(
                '${pickedFile.summaryInfo} • Auto-watermark LENSORA aktif.',
                style: AppTypography.bodySmall(tabular: true),
              ),
              const SizedBox(height: AppSpacing.md),
              WatermarkPhoto(
                assetPath: pickedFile.pathOrUri,
                imageBytes: pickedFile.bytes,
                isVideo: pickedFile.isVideo,
                semanticLabel: 'Pratinjau ${pickedFile.name}',
                height: 148,
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            FixxTextField(
              label: 'Judul Karya',
              controller: _titleCtrl,
              hintText: 'Contoh: Akad Intimate Lembang',
              errorText: _errorText,
              showIdleBorder: true,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Kategori Acara',
              style: AppTypography.bodySmall(
                color: AppColors.textPrimary,
                weight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              children: const <String>['Wedding', 'Event', 'Family']
                  .map(
                    (cat) => FixxFilterChip(
                      label: cat,
                      selected: _category == cat,
                      onTap: () => setState(() => _category = cat),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: AppSpacing.xl),
            FixxButton(
              label: widget.submitLabel,
              pill: true,
              onPressed: () {
                final title = _titleCtrl.text.trim();
                if (title.isEmpty) {
                  setState(() => _errorText = 'Judul karya wajib diisi.');
                  return;
                }
                Navigator.of(context).pop();
                widget.onSubmit(title, _category);
              },
            ),
          ],
        ),
      ),
    );
  }
}
