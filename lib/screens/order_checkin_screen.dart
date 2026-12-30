import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lensora/models/order_state_machine.dart';
import 'package:lensora/providers/mitra_providers.dart';
import 'package:lensora/services/lensora_api_client.dart';
import 'package:lensora/theme/app_colors.dart';
import 'package:lensora/theme/app_spacing.dart';
import 'package:lensora/theme/app_typography.dart';
import 'package:lensora/utils/formatters.dart';
import 'package:lensora/widgets/app_buttons.dart';
import 'package:lensora/widgets/app_components.dart';
import 'package:lensora/widgets/app_motion.dart';
import 'package:lensora/widgets/app_state_views.dart';
import 'package:lensora/widgets/preauth_chrome.dart';

/// M05C — Check-in Hari-H Liputan (`minimalism.figcraft` + `PRD.md` v1.6 US-M04).
///
/// Memverifikasi kehadiran Mitra di lokasi acara menggunakan Kode Check-in
/// 6 digit dari halaman pesanan Klien (`W07A`) sebelum transisi `DP_PAID -> ON_SHOOT`.
class OrderCheckInScreen extends ConsumerStatefulWidget {
  const OrderCheckInScreen({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<OrderCheckInScreen> createState() => _OrderCheckInScreenState();
}

class _OrderCheckInScreenState extends ConsumerState<OrderCheckInScreen> {
  late final List<TextEditingController> _codeCtrls;
  late final List<FocusNode> _codeNodes;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _codeCtrls = List<TextEditingController>.generate(
      6,
      (_) => TextEditingController(),
    );
    _codeNodes = List<FocusNode>.generate(6, (_) => FocusNode());
  }

  @override
  void dispose() {
    for (final c in _codeCtrls) {
      c.dispose();
    }
    for (final n in _codeNodes) {
      n.dispose();
    }
    super.dispose();
  }

  String get _code => _codeCtrls.map((c) => c.text.trim()).join();

  void _onDigitChanged(int index, String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 1) {
      for (var i = 0; i < 6 && i < digits.length; i++) {
        _codeCtrls[i].text = digits[i];
      }
      _codeNodes[digits.length.clamp(0, 5)].requestFocus();
      setState(() => _errorMessage = null);
      return;
    }
    if (digits.isNotEmpty && index < 5) {
      _codeNodes[index + 1].requestFocus();
    } else if (digits.isEmpty && index > 0) {
      _codeNodes[index - 1].requestFocus();
    }
    setState(() => _errorMessage = null);
  }

  void _submitCheckIn() {
    try {
      ref.read(ordersProvider.notifier).verifyCheckInAndStartShoot(
            orderId: widget.orderId,
            checkinCode: _code,
            // Pada mode backend remote, enforceSameDay selalu aktif penuh.
            enforceSameDay: AppEnvironment.isRemoteBackendEnabled,
          );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Check-in Hari-H berhasil. Status diperbarui ke Sedang Liputan.',
          ),
        ),
      );
      if (context.canPop()) {
        context.pop(true);
      } else {
        context.go('/pesanan/${widget.orderId}');
      }
    } on DomainRuleException catch (e) {
      setState(() => _errorMessage = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(ordersProvider);
    final match = orders.where((o) => o.idPemesanan == widget.orderId).toList();

    if (match.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.bgCanvas,
        appBar: const MinimalismPreAuthAppBar(title: 'Check-in Hari-H'),
        body: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
          child: Center(
            child: FixxErrorState(
              title: 'Pesanan tidak ditemukan',
              description: 'Data pesanan tidak tersedia untuk proses check-in.',
              retryLabel: 'Kembali ke Pesanan',
              onRetry: () => context.go('/pesanan'),
            ),
          ),
        ),
      );
    }

    final order = match.first;

    return Scaffold(
      backgroundColor: AppColors.bgCanvas,
      appBar: MinimalismPreAuthAppBar(
        title: 'Check-in Hari-H',
        trailing: Padding(
          padding: const EdgeInsets.only(right: 4),
          child: Text(
            order.kodePesanan,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.captionMicro(
              color: AppColors.emeraldDeep,
            ),
          ),
        ),
      ),
      bottomNavigationBar: MinimalismStickyFooter(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            FixxButton(
              label: 'Verifikasi & Mulai Liputan',
              pill: true,
              onPressed: _submitCheckIn,
            ),
            const SizedBox(height: 10),
            FixxButton(
              label: 'Chat Klien untuk Minta Kode',
              variant: FixxButtonVariant.outline,
              pill: true,
              onPressed: () => context.push('/chat/${order.idPemesanan}'),
            ),
          ],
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
                const FixxStatusBadge(
                  label: 'HARI-H • GUARD ON_SHOOT AKTIF',
                  showDot: true,
                ),
                const SizedBox(height: 14),
                Semantics(
                  header: true,
                  child: Text(
                    'Verifikasi Kehadiran Liputan',
                    style: AppTypography.headingH2(),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Minta Kode Check-in 6 digit dari halaman pesanan Klien di lokasi acara untuk memulai liputan.',
                  style: AppTypography.bodyMedium(),
                ),
                const SizedBox(height: 20),

                // Kartu Ringkasan Jadwal & Lokasi (`minimalism.figcraft`)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.bgSurfaceSoft,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.hairline),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '${order.namaPelanggan} • ${order.namaPaket} (${order.durasiJam} Jam)',
                        style: AppTypography.labelButton(
                          color: AppColors.textPrimary,
                        ).copyWith(fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${AppFormatters.dateShort(order.tanggalAcara)} • ${order.rentangWaktuWib}',
                        style: AppTypography.bodySmall(
                          weight: FontWeight.w500,
                          tabular: true,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        order.lokasi,
                        style: AppTypography.bodySmall(
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                Text(
                  'Kode Check-in 6 Digit dari Klien',
                  style: AppTypography.bodySmall(
                    color: AppColors.textPrimary,
                    weight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List<Widget>.generate(6, (index) {
                    return SizedBox(
                      width: 48,
                      height: 54,
                      child: TextField(
                        controller: _codeCtrls[index],
                        focusNode: _codeNodes[index],
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        maxLength: 6,
                        inputFormatters: <TextInputFormatter>[
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        onChanged: (v) => _onDigitChanged(index, v),
                        style: AppTypography.headingH2().copyWith(
                          fontSize: 22,
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                        decoration: InputDecoration(
                          counterText: '',
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 11),
                          filled: true,
                          fillColor: AppColors.white,
                          enabledBorder: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(AppRadius.control),
                            borderSide: const BorderSide(
                              color: AppColors.emerald,
                              width: 1.5,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(AppRadius.control),
                            borderSide: const BorderSide(
                              color: AppColors.emeraldDeep,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),

                if (_errorMessage != null) ...<Widget>[
                  const SizedBox(height: 10),
                  Text(
                    _errorMessage!,
                    style: AppTypography.bodySmall(
                      color: AppColors.dangerFg,
                      weight: FontWeight.w500,
                    ),
                  ),
                ],
                const SizedBox(height: 20),

                // Guard Notice (`#FEF3C7` border `#FDE68A`)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.warnBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.warnBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Aturan Perlindungan Pra-Liputan',
                        style: AppTypography.captionMicro(
                          color: AppColors.warnFg,
                          weight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Check-in hanya aktif pada tanggal acara. Setelah terverifikasi, status berubah ke Sedang Liputan dan pembatalan pra-liputan ditutup otomatis.',
                        style: AppTypography.captionMicro(
                          color: AppColors.warnFg,
                          weight: FontWeight.w400,
                        ).copyWith(height: 1.45),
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
