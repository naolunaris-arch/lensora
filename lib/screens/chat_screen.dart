import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lensora/models/entities.dart';
import 'package:lensora/models/order_state_machine.dart';
import 'package:lensora/providers/mitra_providers.dart';
import 'package:lensora/theme/app_colors.dart';
import 'package:lensora/theme/app_spacing.dart';
import 'package:lensora/theme/app_typography.dart';
import 'package:lensora/utils/device_file_picker.dart';
import 'package:lensora/utils/formatters.dart';
import 'package:lensora/widgets/app_components.dart';
import 'package:lensora/widgets/app_inputs.dart';
import 'package:lensora/widgets/app_motion.dart';
import 'package:lensora/widgets/app_state_views.dart';

/// Daftar klien yang pernah berkirim pesan dengan Mitra (menuju `M09` Chat Klien).
class ChatListScreen extends ConsumerStatefulWidget {
  const ChatListScreen({super.key});

  @override
  ConsumerState<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends ConsumerState<ChatListScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(ordersProvider);
    final chatsMap = ref.watch(chatProvider);
    final query = _searchCtrl.text.trim().toLowerCase();

    final threads = <({
      OrderRecord order,
      ChatMessage lastMessage,
      int unreadCount,
    })>[];

    for (final entry in chatsMap.entries) {
      if (entry.value.isEmpty) continue;
      final orderMatch =
          orders.where((o) => o.idPemesanan == entry.key).toList();
      if (orderMatch.isEmpty) continue;
      final order = orderMatch.first;
      final lastMsg = entry.value.last;
      final unread =
          entry.value.where((m) => !m.isFromMitra && !m.dibaca).length;

      if (query.isNotEmpty) {
        final matches = order.namaPelanggan.toLowerCase().contains(query) ||
            order.kodePesanan.toLowerCase().contains(query) ||
            order.namaPaket.toLowerCase().contains(query) ||
            lastMsg.isiPesan.toLowerCase().contains(query);
        if (!matches) continue;
      }

      threads.add((order: order, lastMessage: lastMsg, unreadCount: unread));
    }

    threads.sort(
      (a, b) => b.lastMessage.createdAt.compareTo(a.lastMessage.createdAt),
    );

    return Scaffold(
      backgroundColor: AppColors.bgSurfaceSoft,
      appBar: const FixxAppBar(
        title: 'Chat Klien',
        subtitle: 'Koordinasi tema & jadwal pesanan',
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                AppSpacing.md,
                AppSpacing.screenHorizontal,
                AppSpacing.md,
              ),
              child: FixxSearchBar(
                controller: _searchCtrl,
                hintText: 'Cari nama klien atau #LNS...',
                onChanged: (_) => setState(() {}),
              ),
            ),
            const Divider(),
            Expanded(
              child: threads.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
                      child: Center(
                        child: FixxEmptyState(
                          title: 'Belum ada percakapan ditemukan',
                          description:
                              'Pesan koordinasi tema bersama klien akan tampil di sini.',
                          icon: Icons.chat_bubble_outline_rounded,
                          actionLabel: query.isNotEmpty ? 'Reset Pencarian' : null,
                          onAction: query.isNotEmpty
                              ? () {
                                  _searchCtrl.clear();
                                  setState(() {});
                                }
                              : null,
                        ),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.screenHorizontal,
                        vertical: AppSpacing.lg,
                      ),
                      children: <Widget>[
                        FixxCard(
                          style: FixxCardStyle.outlined,
                          radius: 18,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                            vertical: AppSpacing.xs,
                          ),
                          child: Column(
                            children:
                                List<Widget>.generate(threads.length, (index) {
                              final item = threads[index];
                              final order = item.order;
                              final last = item.lastMessage;
                              final unread = item.unreadCount;

                              return Column(
                                children: <Widget>[
                                  FixxFadeSlideIn(
                                    delay: Duration(milliseconds: 35 * index),
                                    offsetY: 8,
                                    child: InkWell(
                                      onTap: () {
                                        ref
                                            .read(chatProvider.notifier)
                                            .markThreadRead(order.idPemesanan);
                                        context.push(
                                          '/chat/${order.idPemesanan}',
                                        );
                                      },
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.control,
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: AppSpacing.md,
                                        ),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: <Widget>[
                                            Stack(
                                              clipBehavior: Clip.none,
                                              children: <Widget>[
                                                Hero(
                                                  tag:
                                                      'hero_chat_avatar_${order.idPemesanan}',
                                                  child: ClipOval(
                                                    child: Image.asset(
                                                      order.avatarPelanggan,
                                                      width: 48,
                                                      height: 48,
                                                      fit: BoxFit.cover,
                                                      semanticLabel:
                                                          'Avatar klien ${order.namaPelanggan}',
                                                      errorBuilder: (_, _, _) =>
                                                          Container(
                                                        width: 48,
                                                        height: 48,
                                                        color: AppColors
                                                            .bgSurfaceSoft,
                                                        alignment:
                                                            Alignment.center,
                                                        child: const Icon(
                                                          Icons
                                                              .person_outline_rounded,
                                                          color: AppColors
                                                              .textMuted,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                if (unread > 0)
                                                  Positioned(
                                                    top: 0,
                                                    right: 0,
                                                    child: Container(
                                                      width: 11,
                                                      height: 11,
                                                      decoration: BoxDecoration(
                                                        color:
                                                            AppColors.emerald,
                                                        shape: BoxShape.circle,
                                                        border: Border.all(
                                                          color:
                                                              AppColors.white,
                                                          width: 2,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                            const SizedBox(
                                              width: AppSpacing.md,
                                            ),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: <Widget>[
                                                  Row(
                                                    children: <Widget>[
                                                      Expanded(
                                                        child: Text(
                                                          order.namaPelanggan,
                                                          style: AppTypography
                                                              .cardTitle(),
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                        ),
                                                      ),
                                                      const SizedBox(
                                                        width: AppSpacing.xs,
                                                      ),
                                                      Text(
                                                        last.waktuWib
                                                            .replaceAll(
                                                          ' • Dibaca',
                                                          '',
                                                        ),
                                                        style: AppTypography
                                                            .captionMicro(
                                                          color: unread > 0
                                                              ? AppColors
                                                                  .emerald
                                                              : AppColors
                                                                  .textMuted,
                                                          weight: unread > 0
                                                              ? FontWeight.w700
                                                              : FontWeight.w500,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    '${order.kodePesanan} • ${order.namaPaket}',
                                                    style: AppTypography
                                                        .captionMicro(
                                                      color:
                                                          AppColors.emeraldDeep,
                                                    ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Row(
                                                    children: <Widget>[
                                                      Expanded(
                                                        child: Text(
                                                          last.isFromMitra
                                                              ? 'Anda: ${last.isiPesan}'
                                                              : last.isiPesan,
                                                          style: AppTypography
                                                              .bodySmall(
                                                            color: unread > 0
                                                                ? AppColors
                                                                    .textPrimary
                                                                : AppColors
                                                                    .textSecondary,
                                                            weight: unread > 0
                                                                ? FontWeight
                                                                    .w600
                                                                : FontWeight
                                                                    .w400,
                                                          ),
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                        ),
                                                      ),
                                                      if (unread > 0) ...<Widget>[
                                                        const SizedBox(
                                                          width: AppSpacing.xs,
                                                        ),
                                                        Container(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                            horizontal: 7,
                                                            vertical: 2,
                                                          ),
                                                          decoration:
                                                              BoxDecoration(
                                                            color: AppColors
                                                                .emerald,
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                              AppRadius.full,
                                                            ),
                                                          ),
                                                          child: Text(
                                                            '$unread',
                                                            style: AppTypography
                                                                .micro(
                                                              color: AppColors
                                                                  .white,
                                                              weight: FontWeight
                                                                  .w700,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (index < threads.length - 1)
                                    const Divider(),
                                ],
                              );
                            }),
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// M09 — Chat Klien & Koordinasi Tema dengan Sticky Order Summary Strip,
/// pemisah tanggal dinamis, dan lampiran foto lokasi/referensi dari perangkat.
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(chatProvider.notifier).markThreadRead(widget.orderId);
      }
    });
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _send(String recipientId) {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    ref.read(chatProvider.notifier).sendMessage(
          orderId: widget.orderId,
          recipientId: recipientId,
          text: text,
        );
    _msgCtrl.clear();
    _scrollToBottom();
  }

  Future<void> _sendPhoto(String recipientId) async {
    final result = await DeviceFilePicker.pickProfilePhoto();
    if (!mounted) return;
    if (result.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.error!)),
      );
      return;
    }
    final file = result.file;
    if (file == null || file.bytes == null) return;

    ref.read(chatProvider.notifier).sendMessage(
          orderId: widget.orderId,
          recipientId: recipientId,
          text: _msgCtrl.text.trim(),
          imageBytes: file.bytes,
          imageName: file.name,
        );
    _msgCtrl.clear();
    _scrollToBottom();
  }

  String _dateDividerLabel(DateTime dt) {
    final now = DateTime.now();
    if (dt.year == now.year && dt.month == now.month && dt.day == now.day) {
      return 'Hari ini';
    }
    return AppFormatters.dateShort(dt);
  }

  bool _sameDate(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(ordersProvider);
    final order = orders.firstWhere(
      (o) => o.idPemesanan == widget.orderId,
      orElse: () => orders.first,
    );
    final messages = ref.watch(chatProvider)[order.idPemesanan] ?? const [];

    return Scaffold(
      backgroundColor: AppColors.bgCanvas,
      appBar: FixxAppBar(
        title: order.namaPelanggan,
        subtitle: 'Klien • ${order.kodePesanan}',
        leading: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            IconButton(
              onPressed: () => Navigator.of(context).maybePop(),
              tooltip: 'Kembali',
              icon: const Icon(
                Icons.chevron_left_rounded,
                size: 26,
                color: AppColors.textPrimary,
              ),
            ),
            Hero(
              tag: 'hero_chat_avatar_${order.idPemesanan}',
              child: ClipOval(
                child: Image.asset(
                  order.avatarPelanggan,
                  width: 34,
                  height: 34,
                  fit: BoxFit.cover,
                  semanticLabel: 'Foto klien ${order.namaPelanggan}',
                  errorBuilder: (_, _, _) => Container(
                    width: 34,
                    height: 34,
                    color: AppColors.bgSurfaceSoft,
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.person_outline_rounded,
                      size: 18,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
          ],
        ),
      ),
      body: Column(
        children: <Widget>[
          // Sticky Order Summary Strip
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenHorizontal,
              vertical: AppSpacing.sm,
            ),
            decoration: const BoxDecoration(
              color: AppColors.bgSurfaceSoft,
              border: Border(bottom: BorderSide(color: AppColors.hairline)),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '${order.namaPaket} (${order.durasiJam} Jam) • ${AppFormatters.dateDayMonth(order.tanggalAcara)}, ${order.jamMulai} WIB',
                        style: AppTypography.bodySmall(
                          color: AppColors.textPrimary,
                          weight: FontWeight.w600,
                          tabular: true,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Tema: ${order.requestTemaJudul.split('•').first.trim()} • ${OrderStateMachine.statusLabel(order.status)}',
                        style: AppTypography.captionMicro(
                          color: AppColors.emeraldDeep,
                          weight: FontWeight.w500,
                          tabular: false,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                InkWell(
                  onTap: () => context.push('/pesanan/${order.idPemesanan}'),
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
                          'Detail',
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
          ),

          // Banner Keamanan Anti-Transaksi Luar Platform (`PRD.md` v1.6 US-M08)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenHorizontal,
              vertical: 8,
            ),
            decoration: const BoxDecoration(
              color: AppColors.emeraldSoft,
              border: Border(bottom: BorderSide(color: AppColors.emeraldBorder)),
            ),
            child: Row(
              children: <Widget>[
                const Icon(
                  Icons.verified_user_outlined,
                  size: 14,
                  color: AppColors.emeraldDeep,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Demi keamanan bersama, seluruh pembayaran wajib melalui Lensora.',
                    style: AppTypography.captionMicro(
                      color: AppColors.emeraldDeep,
                      weight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Daftar pesan chat dengan pemisah tanggal dinamis
          Expanded(
            child: ListView.builder(
              controller: _scrollCtrl,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenHorizontal,
                vertical: AppSpacing.lg,
              ),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[index];
                final showDateDivider = index == 0 ||
                    !_sameDate(
                      messages[index - 1].createdAt,
                      msg.createdAt,
                    );
                final fromMe = msg.isFromMitra;

                return Column(
                  children: <Widget>[
                    if (showDateDivider) ...<Widget>[
                      Padding(
                        padding: EdgeInsets.only(
                          top: index == 0 ? 0 : AppSpacing.sm,
                          bottom: AppSpacing.md,
                        ),
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.bgSurfaceSoft,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.full),
                            ),
                            child: Text(
                              _dateDividerLabel(msg.createdAt),
                              style: AppTypography.micro(),
                            ),
                          ),
                        ),
                      ),
                    ],
                    FixxFadeSlideIn(
                      key: ValueKey<String>(msg.idPesan),
                      offsetY: 6,
                      duration: const Duration(milliseconds: 180),
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: Align(
                          alignment: fromMe
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth:
                                  MediaQuery.of(context).size.width * 0.76,
                            ),
                            child: Column(
                              crossAxisAlignment: fromMe
                                  ? CrossAxisAlignment.end
                                  : CrossAxisAlignment.start,
                              children: <Widget>[
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.md,
                                    vertical: AppSpacing.sm,
                                  ),
                                  decoration: BoxDecoration(
                                    color: fromMe
                                        ? AppColors.ink
                                        : AppColors.bgSurfaceSoft,
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.card,
                                    ),
                                    border: fromMe
                                        ? null
                                        : Border.all(color: AppColors.hairline),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      if (msg.imageBytes != null) ...<Widget>[
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            AppRadius.control,
                                          ),
                                          child: Image.memory(
                                            msg.imageBytes!,
                                            height: 156,
                                            width: double.infinity,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                        const SizedBox(height: AppSpacing.xs),
                                      ],
                                      Text(
                                        msg.isiPesan,
                                        style: AppTypography.bodyMedium(
                                          color: fromMe
                                              ? AppColors.white
                                              : AppColors.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  msg.waktuWib,
                                  style: AppTypography.micro(),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),

          // Composer pesan bawah (+ tombol lampirkan foto lokasi/referensi)
          Container(
            decoration: const BoxDecoration(
              color: AppColors.bgCanvas,
              border: Border(top: BorderSide(color: AppColors.hairline)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  children: <Widget>[
                    IconButton(
                      onPressed: () => _sendPhoto(order.idPelanggan),
                      tooltip: 'Lampirkan foto referensi',
                      icon: const Icon(
                        Icons.add_photo_alternate_outlined,
                        size: 22,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.bgSurfaceSoft,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          border: Border.all(color: AppColors.borderControl),
                        ),
                        child: TextField(
                          controller: _msgCtrl,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _send(order.idPelanggan),
                          style: AppTypography.bodyMedium(
                            color: AppColors.textPrimary,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Tulis pesan...',
                            hintStyle: AppTypography.bodyMedium(
                              color: AppColors.textMuted,
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg,
                              vertical: AppSpacing.sm,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Semantics(
                      button: true,
                      label: 'Kirim pesan',
                      child: Material(
                        color: AppColors.ink,
                        shape: const CircleBorder(),
                        child: InkWell(
                          onTap: () => _send(order.idPelanggan),
                          customBorder: const CircleBorder(),
                          child: const SizedBox(
                            width: 48,
                            height: 48,
                            child: Icon(
                              Icons.send_rounded,
                              size: 20,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ),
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
