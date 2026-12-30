import 'package:flutter/material.dart';
import 'package:lensora/theme/app_colors.dart';
import 'package:lensora/theme/app_spacing.dart';
import 'package:lensora/theme/app_typography.dart';

/// Bottom Tab Bar persisten 4 tab (`Beranda`, `Pesanan`, `Katalog`, `Profil`).
///
/// Spesifikasi `DESIGN.md` §4.2:
/// - Tinggi `76px`, latar `#FFFFFF`, hairline atas `1px #E8EBEE`, nol drop shadow.
/// - Garis aktif atas `28×2px #047857`.
/// - Ikon `20×20px` + label `Inter 11px` (`#047857` aktif, `#5C6473` pasif).
class MitraBottomNav extends StatelessWidget {
  const MitraBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.orderBadgeCount = 0,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final int orderBadgeCount;

  static const List<({String label, IconData icon})> _items =
      <({String label, IconData icon})>[
    (label: 'Beranda', icon: Icons.home_outlined),
    (label: 'Pesanan', icon: Icons.assignment_outlined),
    (label: 'Katalog', icon: Icons.calendar_today_outlined),
    (label: 'Profil', icon: Icons.person_outline_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bgCanvas,
        border: Border(top: BorderSide(color: AppColors.hairline)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: AppSpacing.bottomTabHeight,
          child: Row(
            children: List<Widget>.generate(_items.length, (index) {
              final item = _items[index];
              final selected = index == currentIndex;
              final color = selected ? AppColors.emerald : AppColors.textMuted;

              return Expanded(
                child: Semantics(
                  button: true,
                  selected: selected,
                  label: 'Tab ${item.label}',
                  child: InkWell(
                    onTap: () => onTap(index),
                    child: Column(
                      children: <Widget>[
                        const SizedBox(height: 2),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          width: selected ? 28 : 0,
                          height: 3,
                          decoration: BoxDecoration(
                            color: AppColors.emerald,
                            borderRadius: BorderRadius.circular(
                              AppRadius.indicator,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Stack(
                                clipBehavior: Clip.none,
                                children: <Widget>[
                                  Icon(
                                    item.icon,
                                    size: 20,
                                    color: color,
                                  ),
                                  if (index == 1 && orderBadgeCount > 0)
                                    Positioned(
                                      top: -2,
                                      right: -4,
                                      child: Container(
                                        width: 7,
                                        height: 7,
                                        decoration: const BoxDecoration(
                                          color: AppColors.dangerDot,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.xxs),
                              Text(
                                item.label,
                                style: AppTypography.captionMicro(
                                  color: color,
                                  weight: selected
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                  tabular: false,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
