import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lensora/models/entities.dart';
import 'package:lensora/models/order_state_machine.dart';
import 'package:lensora/providers/mitra_providers.dart';
import 'package:lensora/services/lensora_api_client.dart';
import 'package:lensora/theme/app_colors.dart';
import 'package:lensora/theme/app_spacing.dart';
import 'package:lensora/theme/app_typography.dart';
import 'package:lensora/utils/formatters.dart';
import 'package:lensora/widgets/app_buttons.dart';
import 'package:lensora/widgets/app_components.dart';
import 'package:lensora/widgets/app_inputs.dart';
import 'package:lensora/widgets/app_state_views.dart';

/// M08B — Dompet & Pencairan Dana (Komisi 5% transparan, biaya transfer Rp0,
/// struk rincian transaksi & RefreshIndicator).
class WalletScreen extends ConsumerWidget {
  const WalletScreen({super.key});

  void _openTransactionReceipt(BuildContext context, WalletTransaction tx) {
    final isCredit = tx.kind == WalletTransactionKind.credit;
    final isPayout = tx.kind == WalletTransactionKind.payout;
    final bruto = isCredit ? (tx.nominal * 100 ~/ 95) : tx.nominal.abs();
    final komisi = isCredit ? bruto - tx.nominal : 0;

    showModalBottomSheet<void>(
      context: context,
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    'Rincian Transaksi',
                    style: AppTypography.headingSection(),
                  ),
                  FixxStatusBadge(
                    label: tx.badgeLabel,
                    tone: isCredit
                        ? FixxBadgeTone.emerald
                        : isPayout
                            ? FixxBadgeTone.neutral
                            : FixxBadgeTone.warning,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              FixxCard(
                style: FixxCardStyle.outlined,
                child: Column(
                  children: <Widget>[
                    _ReceiptRow(label: 'Keterangan', value: tx.judul),
                    const SizedBox(height: AppSpacing.xs),
                    _ReceiptRow(label: 'Detail', value: tx.subjudul),
                    const SizedBox(height: AppSpacing.xs),
                    _ReceiptRow(
                      label: 'Waktu',
                      value: AppFormatters.dateTimeWib(tx.tanggal),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                      child: Divider(),
                    ),
                    if (isCredit) ...<Widget>[
                      _ReceiptRow(
                        label: 'Nominal Bruto',
                        value: AppFormatters.rupiah(bruto),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      _ReceiptRow(
                        label: 'Komisi Platform (5%)',
                        value: '-${AppFormatters.rupiah(komisi)}',
                        valueColor: AppColors.textSecondary,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                    ],
                    if (isPayout) ...<Widget>[
                      const _ReceiptRow(
                        label: 'Biaya Transfer Bank',
                        value: 'Rp0 (Gratis)',
                        valueColor: AppColors.emerald,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                    ],
                    _ReceiptRow(
                      label: isCredit
                          ? 'Bersih Masuk Saldo'
                          : isPayout
                              ? 'Total Diterima'
                              : 'Nominal Tertahan',
                      value: AppFormatters.rupiah(tx.nominal.abs()),
                      bold: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              FixxButton(
                label: 'Tutup',
                variant: FixxButtonVariant.secondaryInk,
                compact: true,
                pill: true,
                onPressed: () => Navigator.of(sheetCtx).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallet = ref.watch(walletProvider);

    return Scaffold(
      backgroundColor: AppColors.bgSurfaceSoft,
      appBar: const FixxAppBar(title: 'Dompet & Pencairan'),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          color: AppColors.emerald,
          backgroundColor: AppColors.white,
          onRefresh: () => ref.read(walletProvider.notifier).refresh(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenHorizontal,
              vertical: AppSpacing.xl,
            ),
            children: <Widget>[
              FixxCard(
                style: FixxCardStyle.outlined,
                radius: 20,
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'SALDO SIAP TARIK',
                      style: AppTypography.captionMicro().copyWith(
                        letterSpacing: 1.1,
                      ),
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
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          'Dana Tertahan (Proses)',
                          style: AppTypography.bodySmall(),
                        ),
                        Text(
                          AppFormatters.rupiah(wallet.danaTertahan),
                          style: AppTypography.priceHighlight(
                            color: AppColors.ink,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    FixxButton(
                      label: 'Ajukan Pencairan Dana',
                      pill: true,
                      onPressed: wallet.saldoSiapTarik > 0
                          ? () => context.push('/dompet/tarik')
                          : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Komisi platform 5% per proyek • Biaya transfer bank Rp0',
                style: AppTypography.bodySmall(
                  color: AppColors.textMuted,
                  tabular: true,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xxl),
              Text('Riwayat Transaksi', style: AppTypography.headingSection()),
              const SizedBox(height: AppSpacing.sm),
              if (wallet.transactions.isEmpty)
                const FixxEmptyState(
                  title: 'Belum ada transaksi dompet',
                  description:
                      'Dana dari pesanan selesai dan riwayat pencairan akan tercatat otomatis di sini.',
                  icon: Icons.account_balance_wallet_outlined,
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
                    children: List<Widget>.generate(wallet.transactions.length,
                        (idx) {
                      final tx = wallet.transactions[idx];
                      final (
                        Color amountColor,
                        FixxBadgeTone badgeTone,
                        String amount,
                      ) = switch (tx.kind) {
                        WalletTransactionKind.credit => (
                            AppColors.emerald,
                            FixxBadgeTone.emerald,
                            AppFormatters.rupiah(tx.nominal, showPlusSign: true),
                          ),
                        WalletTransactionKind.payout => (
                            AppColors.textPrimary,
                            FixxBadgeTone.neutral,
                            AppFormatters.rupiah(tx.nominal),
                          ),
                        WalletTransactionKind.held => (
                            AppColors.ink,
                            FixxBadgeTone.warning,
                            AppFormatters.rupiah(tx.nominal),
                          ),
                      };

                      return Column(
                        children: <Widget>[
                          InkWell(
                            onTap: () => _openTransactionReceipt(context, tx),
                            borderRadius:
                                BorderRadius.circular(AppRadius.control),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: AppSpacing.md,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          tx.judul,
                                          style: AppTypography.bodyMedium(
                                            color: AppColors.textPrimary,
                                            weight: FontWeight.w600,
                                            tabular: true,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          tx.subjudul,
                                          style: AppTypography.bodySmall(
                                            tabular: true,
                                          ),
                                        ),
                                        const SizedBox(height: AppSpacing.xs),
                                        FixxStatusBadge(
                                          label: tx.badgeLabel,
                                          tone: badgeTone,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: <Widget>[
                                      Text(
                                        amount,
                                        style: AppTypography.priceHighlight(
                                          color: amountColor,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Rincian →',
                                        style: AppTypography.micro(
                                          color: AppColors.emerald,
                                          weight: FontWeight.w600,
                                          tabular: false,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (idx < wallet.transactions.length - 1)
                            const Divider(),
                        ],
                      );
                    }),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.bold = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: bold
                ? AppTypography.bodyMain(weight: FontWeight.w600)
                : AppTypography.bodySmall(),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: bold
                ? AppTypography.priceHighlight(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                  )
                : AppTypography.bodySmall(
                    color: valueColor ?? AppColors.textPrimary,
                    weight: FontWeight.w600,
                    tabular: true,
                  ),
          ),
        ),
      ],
    );
  }
}

/// M08D — Form Ajukan Pencairan Dana (`#PAY-XXXX`, auto-format ribuan,
/// minimum Rp50.000, biaya Rp0, dan dialog konfirmasi akhir).
class PayoutFormScreen extends ConsumerStatefulWidget {
  const PayoutFormScreen({super.key});

  @override
  ConsumerState<PayoutFormScreen> createState() => _PayoutFormScreenState();
}

class _PayoutFormScreenState extends ConsumerState<PayoutFormScreen> {
  final _amountCtrl = TextEditingController(text: '2.000.000');
  String? _amountError;
  bool _submitting = false;

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  void _selectPreset(int amount) {
    setState(() {
      _amountCtrl.text = AppFormatters.thousandSeparated(amount);
      _amountError = null;
    });
  }

  Future<void> _confirmAndSubmit() async {
    final amount = AppFormatters.parseRupiah(_amountCtrl.text);
    final wallet = ref.read(walletProvider);
    final profile = ref.read(mitraSessionProvider).profile;

    if (amount <= 0) {
      setState(() => _amountError = 'Nominal pencairan harus lebih dari Rp0.');
      return;
    }
    if (amount < WalletNotifier.minPayoutAmount &&
        amount < wallet.saldoSiapTarik) {
      setState(
        () => _amountError =
            'Nominal pencairan minimal ${AppFormatters.rupiah(WalletNotifier.minPayoutAmount)}.',
      );
      return;
    }
    if (amount > wallet.saldoSiapTarik) {
      setState(
        () => _amountError =
            'Nominal melebihi Saldo Siap Tarik (${AppFormatters.rupiah(wallet.saldoSiapTarik)}).',
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(
          'Konfirmasi Pencairan Dana',
          style: AppTypography.headingSection(),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Pastikan nominal dan rekening tujuan sudah benar sebelum diproses.',
              style: AppTypography.bodySmall(),
            ),
            const SizedBox(height: AppSpacing.md),
            FixxCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    AppFormatters.rupiah(amount),
                    style: AppTypography.headingSection(
                      color: AppColors.emerald,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Bank ${profile.namaBank} • ${profile.noRekening}',
                    style: AppTypography.bodySmall(
                      color: AppColors.textPrimary,
                      weight: FontWeight.w600,
                      tabular: true,
                    ),
                  ),
                  Text(
                    'a.n. ${profile.atasNamaRekening} • Biaya Rp0',
                    style: AppTypography.bodySmall(),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: Text(
              'Batal',
              style: AppTypography.bodySmall(weight: FontWeight.w600),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: Text(
              'Ya, Cairkan',
              style: AppTypography.bodySmall(
                color: AppColors.emerald,
                weight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _submitting = true;
      _amountError = null;
    });
    if (AppEnvironment.isRemoteBackendEnabled) {
      await Future<void>.delayed(const Duration(milliseconds: 220));
    }
    if (!mounted) return;

    try {
      final payout = ref
          .read(walletProvider.notifier)
          .submitPayout(amount: amount, profile: profile);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Pengajuan pencairan ${payout.kodePayout} (${AppFormatters.rupiah(payout.jumlah)}) terkirim. Estimasi maks. 1x24 jam kerja.',
          ),
        ),
      );
      context.pop();
    } on DomainRuleException catch (e) {
      setState(() {
        _submitting = false;
        _amountError = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final wallet = ref.watch(walletProvider);
    final profile = ref.watch(mitraSessionProvider).profile;
    final parsedAmount = AppFormatters.parseRupiah(_amountCtrl.text);

    return Scaffold(
      backgroundColor: AppColors.bgCanvas,
      appBar: FixxAppBar(
        title: 'Ajukan Pencairan',
        subtitle: 'Referensi ${wallet.nextPayoutCode}',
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
              // Rekening tujuan terverifikasi KYC (terkunci)
              FixxCard(
                style: FixxCardStyle.outlined,
                radius: 18,
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(AppRadius.mini),
                        border: Border.all(color: AppColors.hairline),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.account_balance_outlined,
                        size: 20,
                        color: AppColors.emerald,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Rekening Tujuan (Terverifikasi)',
                            style: AppTypography.captionMicro(
                              color: AppColors.emeraldDeep,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Bank ${profile.namaBank} • ${profile.noRekening}',
                            style: AppTypography.bodyMain(
                              weight: FontWeight.w600,
                              tabular: true,
                            ),
                          ),
                          Text(
                            'a.n. ${profile.atasNamaRekening}',
                            style: AppTypography.bodySmall(),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.lock_outline_rounded,
                      size: 16,
                      color: AppColors.textMuted,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    'Nominal Pencairan',
                    style: AppTypography.bodySmall(
                      color: AppColors.textPrimary,
                      weight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Maks. ${AppFormatters.rupiah(wallet.saldoSiapTarik)}',
                    style: AppTypography.bodySmall(
                      color: AppColors.textMuted,
                      tabular: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              FixxTextField(
                label: '',
                controller: _amountCtrl,
                prefixText: 'Rp ',
                hintText: '2.000.000',
                helperText: 'Minimal pencairan Rp50.000',
                errorText: _amountError,
                keyboardType: TextInputType.number,
                tabularNumbers: true,
                showIdleBorder: true,
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.digitsOnly,
                  RupiahInputFormatter(),
                ],
                onChanged: (_) => setState(() => _amountError = null),
              ),
              const SizedBox(height: AppSpacing.sm),

              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: <Widget>[
                  FixxFilterChip(
                    label: 'Rp500rb',
                    selected: parsedAmount == 500000,
                    onTap: () => _selectPreset(500000),
                  ),
                  FixxFilterChip(
                    label: 'Rp1 jt',
                    selected: parsedAmount == 1000000,
                    onTap: () => _selectPreset(1000000),
                  ),
                  FixxFilterChip(
                    label: 'Rp2 jt',
                    selected: parsedAmount == 2000000,
                    onTap: () => _selectPreset(2000000),
                  ),
                  FixxFilterChip(
                    label: 'Tarik Semua',
                    selected: parsedAmount == wallet.saldoSiapTarik &&
                        wallet.saldoSiapTarik > 0,
                    onTap: () => _selectPreset(wallet.saldoSiapTarik),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),

              FixxCard(
                style: FixxCardStyle.outlined,
                radius: 18,
                child: Column(
                  children: <Widget>[
                    _SummaryRow(
                      label: 'Nominal Diajukan',
                      value: AppFormatters.rupiah(parsedAmount),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    const _SummaryRow(
                      label: 'Biaya Transfer Bank',
                      value: 'Rp0 (Gratis)',
                      valueColor: AppColors.emerald,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    const _SummaryRow(
                      label: 'Estimasi Masuk',
                      value: 'Maks. 1x24 jam kerja',
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                      child: Divider(),
                    ),
                    _SummaryRow(
                      label: 'Total Diterima',
                      value: AppFormatters.rupiah(parsedAmount),
                      bold: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),

              FixxButton(
                label: 'Konfirmasi Pencairan',
                pill: true,
                isLoading: _submitting,
                onPressed: parsedAmount > 0 ? _confirmAndSubmit : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.bold = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(
          label,
          style: bold
              ? AppTypography.bodyMain(weight: FontWeight.w600)
              : AppTypography.bodySmall(),
        ),
        Text(
          value,
          style: bold
              ? AppTypography.priceHighlight(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                )
              : AppTypography.bodySmall(
                  color: valueColor ?? AppColors.textPrimary,
                  weight: FontWeight.w600,
                  tabular: true,
                ),
        ),
      ],
    );
  }
}
