import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lensora/models/entities.dart';
import 'package:lensora/models/enums.dart';
import 'package:lensora/providers/mitra_providers.dart';
import 'package:lensora/router/app_router.dart';
import 'package:lensora/screens/account_security_screen.dart';
import 'package:lensora/screens/auth_screen.dart';
import 'package:lensora/screens/beranda_screen.dart';
import 'package:lensora/screens/chat_screen.dart';
import 'package:lensora/screens/katalog_screen.dart';
import 'package:lensora/screens/kyc_screen.dart';
import 'package:lensora/screens/order_checkin_screen.dart';
import 'package:lensora/screens/order_detail_screen.dart';
import 'package:lensora/screens/otp_verification_screen.dart';
import 'package:lensora/screens/profile_screen.dart';
import 'package:lensora/screens/splash_screen.dart';
import 'package:lensora/screens/welcome_screen.dart';
import 'package:lensora/theme/app_theme.dart';
import 'package:lensora/widgets/app_motion.dart';
import 'package:lensora/widgets/app_state_views.dart';
import 'package:lensora/widgets/lensora_logo.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('Static Design & Copywriting Contract Audit', () {
    test('0% forbidden blue UI tokens and 0 hardcoded hex in features/widgets', () {
      final libDir = Directory('lib');
      final dartFiles = libDir
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .toList();

      final forbiddenBlue = RegExp(
        r'Colors\.(blue|lightBlue|indigo|cyan|blueAccent|indigoAccent|cyanAccent)|0x[0-9A-Fa-f]{2}(2563EB|3B82F6|1B365D)',
      );
      final hardcodedHex = RegExp(r'Color\(0x[0-9A-Fa-f]{8}\)');

      for (final file in dartFiles) {
        final content = file.readAsStringSync();
        expect(
          forbiddenBlue.hasMatch(content),
          isFalse,
          reason: 'Forbidden blue color found in ${file.path}',
        );

        final normalized = file.path.replaceAll('\\', '/');
        if (normalized.contains('lib/screens/') ||
            normalized.contains('lib/widgets/')) {
          expect(
            hardcodedHex.hasMatch(content),
            isFalse,
            reason: 'Hardcoded hex Color() found in ${file.path}',
          );
        }
      }
    });

    test('0 occurrences of forbidden technical jargon "Escrow" or "DP Lunas" in UI', () {
      final uiDirs = <Directory>[
        Directory('lib/screens'),
        Directory('lib/widgets'),
      ];
      final forbiddenWord = RegExp(
        'escrow|dp lunas|dp 30% aman',
        caseSensitive: false,
      );

      for (final dir in uiDirs) {
        for (final file
            in dir.listSync(recursive: true).whereType<File>()) {
          if (!file.path.endsWith('.dart')) continue;
          final content = file.readAsStringSync();
          expect(
            forbiddenWord.hasMatch(content),
            isFalse,
            reason: 'Forbidden copy found in ${file.path}',
          );
        }
      }
    });
  });

  group('Mutual Exclusion (M05 vs M05A) & WCAG Accessibility Guidelines', () {
    Future<void> pumpWrapped(
      WidgetTester tester,
      Widget child, {
      bool settle = true,
    }) async {
      await tester.binding.setSurfaceSize(const Size(390, 845));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.light,
            home: child,
          ),
        ),
      );
      if (settle) {
        await tester.pumpAndSettle();
      } else {
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    OrderRecord buildSampleOrder(OrderStatus status) {
      return OrderRecord(
        idPemesanan: 'ord-test-1',
        kodePesanan: '#LNS-102418',
        idPelanggan: 'usr-client-1',
        namaPelanggan: 'Klien Uji',
        avatarPelanggan: 'assets/images/photo_2.jpg',
        idPenyedia: 'mtr-mitra-01',
        idPaket: 'pkg-1',
        namaPaket: 'Wedding Full Day',
        idKetersediaan: 'avl-1',
        tanggalAcara: DateTime(2026, 12, 24),
        jamMulai: '09:00',
        jamSelesai: '17:00',
        durasiJam: 8,
        estimasiSelesaiHari: 5,
        lokasi: 'Bandung, Jawa Barat',
        requestTemaJudul: 'Cinematic Warm',
        requestTemaCatatan: 'Fokus ekspresi natural.',
        referensiTemaUrl: 'https://lensora.id/moodboard/test',
        totalHarga: 4500000,
        nominalDp: 1350000,
        sisaPelunasan: 3150000,
        komisiPlatform: 225000,
        status: status,
        batasBayarDp: DateTime(2026, 12, 22, 11),
        tenggatPengiriman: DateTime(2026, 12, 29),
        riwayatProgres: <OrderProgressEntry>[
          OrderProgressEntry(
            title: 'Uang Muka 30% Terkonfirmasi',
            timestamp: DateTime(2026, 12, 22, 10),
            completed: true,
          ),
        ],
      );
    }

    testWidgets('M05 Pra-Liputan renders emergency report link and passes a11y',
        (tester) async {
      final handle = tester.ensureSemantics();
      final dpPaidOrder = buildSampleOrder(OrderStatus.dpPaid);
      await pumpWrapped(tester, OrderPreShootView(order: dpPaidOrder));

      expect(find.text('Mulai Liputan Sekarang'), findsOneWidget);
      expect(
        find.text('Laporkan Berhalangan ke Admin'),
        findsOneWidget,
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets(
        'M05A Berjalan hides emergency report link and renders deadline & progress',
        (tester) async {
      final handle = tester.ensureSemantics();
      final editingOrder = buildSampleOrder(OrderStatus.editing);
      await pumpWrapped(tester, OrderRunningView(order: editingOrder));

      expect(find.text('Tenggat Pengiriman Hasil'), findsOneWidget);
      expect(find.text('Riwayat Progres'), findsOneWidget);
      expect(find.textContaining('Laporkan Berhalangan'), findsNothing);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('M00B Welcome, M01 Login & 3 FIXX State Widgets pass a11y',
        (tester) async {
      final handle = tester.ensureSemantics();

      await pumpWrapped(tester, const WelcomeScreen());
      expect(find.text('Abadikan Setiap Momen\nTanpa Ribet'), findsOneWidget);
      expect(find.text('Lewati'), findsOneWidget);
      expect(find.text('Lanjut'), findsOneWidget);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      await tester.tap(find.text('Lanjut'));
      await tester.pumpAndSettle();
      expect(
        find.text('Fokus Berkarya,\nUrusan Jadwal Kami Bantu'),
        findsOneWidget,
      );

      await tester.tap(find.text('Lanjut'));
      await tester.pumpAndSettle();
      expect(find.text('Jangkau Klien\ndi Mana Saja'), findsOneWidget);
      expect(find.text('Daftar Jadi Mitra'), findsOneWidget);
      expect(find.text('Masuk'), findsOneWidget);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      await pumpWrapped(tester, const LoginScreen());
      expect(find.text('Masuk ke Beranda'), findsOneWidget);
      expect(find.text('Masuk Akun Demo'), findsNothing);
      for (final tf in tester.widgetList<TextField>(find.byType(TextField))) {
        expect(tf.controller?.text ?? '', isEmpty);
      }
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      await pumpWrapped(
        tester,
        Scaffold(
          body: ListView(
            children: <Widget>[
              FixxEmptyState(
                title: 'Belum ada jadwal terbooking',
                description: 'Buka slot ketersediaan agar klien dapat memesan.',
                actionLabel: 'Atur Slot Jadwal',
                onAction: () {},
              ),
              const FixxLoadingSkeleton(),
              FixxErrorState(onRetry: () {}),
            ],
          ),
        ),
        settle: false,
      );
      expect(find.text('Belum ada jadwal terbooking'), findsOneWidget);
      expect(find.text('Gagal memuat jadwal'), findsOneWidget);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      handle.dispose();
    });

    testWidgets(
        'Register starts empty, Profile hides M02E/M13 rows, and ChatList shows clients',
        (tester) async {
      await pumpWrapped(tester, const RegisterScreen());
      final textFields = tester.widgetList<TextField>(find.byType(TextField));
      for (final tf in textFields) {
        expect(tf.controller?.text ?? '', isEmpty);
      }

      await pumpWrapped(tester, const ProfileScreen());
      expect(find.text('3 State UI Wajib (FIXX)'), findsNothing);
      expect(find.text('Status Verifikasi & Banding'), findsNothing);
      expect(find.text('Ketentuan & Kepatuhan'), findsNothing);
      expect(find.text('Chat Klien'), findsOneWidget);

      await pumpWrapped(tester, const ChatListScreen());
      expect(find.text('Belum ada percakapan ditemukan'), findsOneWidget);

      await pumpWrapped(tester, const KycStep2Screen());
      expect(find.text('Rekening Pencairan'), findsOneWidget);
      expect(find.textContaining('e-KTP'), findsNothing);
      expect(find.text('Foto Diri (Wajib)'), findsNothing);
      expect(find.textContaining('Swafoto'), findsNothing);
      expect(find.textContaining('Buku Tabungan'), findsNothing);
      expect(find.textContaining('NPWP'), findsNothing);
      expect(find.text('Bank Tujuan'), findsOneWidget);
      expect(find.text('Nomor Rekening'), findsOneWidget);
      expect(find.text('Nama Pemilik Rekening'), findsOneWidget);
    });

    testWidgets('all 6 active page transition types build cleanly',
        (tester) async {
      expect(FixxPageTransitionType.values.length, 6);
      for (final type in FixxPageTransitionType.values) {
        final page = buildFixxTransitionPage(
          key: ValueKey<String>('transition_${type.name}'),
          type: type,
          child: const Scaffold(body: Center(child: Text('Target'))),
        );
        const anim = AlwaysStoppedAnimation<double>(0.5);
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            home: Builder(
              builder: (ctx) => page.transitionsBuilder(
                ctx,
                anim,
                const AlwaysStoppedAnimation<double>(0),
                page.child,
              ),
            ),
          ),
        );
        expect(find.text('Target'), findsOneWidget);
      }
    });

    testWidgets(
        'bottom tabs switch freely back and forth (Beranda -> Profil -> Beranda -> Pesanan)',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 845));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.read(mitraSessionProvider.notifier).signInApproved();

      final router = container.read(appRouterProvider);
      router.go('/beranda');

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Awal di Beranda
      expect(find.text('Pesanan Terbaru'), findsOneWidget);

      // Pindah ke Profil
      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(find.text('Dompet & Pencairan Dana'), findsOneWidget);

      // Pindah balik ke Beranda (regression test untuk bug tab macet!)
      await tester.tap(find.text('Beranda'));
      await tester.pumpAndSettle();
      expect(find.text('Pesanan Terbaru'), findsOneWidget);

      // Pindah ke Pesanan lalu Katalog lalu kembali ke Beranda
      await tester.tap(find.text('Pesanan'));
      await tester.pumpAndSettle();
      expect(find.text('Cari #LNS atau nama klien...'), findsOneWidget);

      await tester.tap(find.text('Katalog'));
      await tester.pumpAndSettle();
      expect(find.text('+ Tambah Slot'), findsOneWidget);

      await tester.tap(find.text('Beranda'));
      await tester.pumpAndSettle();
      expect(find.text('Pesanan Terbaru'), findsOneWidget);
    });

    testWidgets(
        'newly registered account starts with empty profile photo and allows upload',
        (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(mitraSessionProvider.notifier).registerAndStartKyc(
            nama: 'Alang',
            email: 'alang@lensora.id',
            noHp: '+628123456789',
          );
      final profile = container.read(mitraSessionProvider).profile;
      expect(profile.avatarAsset, isNull);
      expect(profile.avatarBytes, isNull);

      // Verifikasi isolasi akun baru: setelah disetujui tidak mewarisi saldo/order demo
      container.read(mitraSessionProvider.notifier).simulateGateStatus(
            verificationStatus: VerificationStatus.approved,
            sanctionStatus: SanctionStatus.normal,
          );
      expect(container.read(ordersProvider), isEmpty);
      expect(container.read(walletProvider).saldoSiapTarik, 0);
      expect(container.read(chatProvider), isEmpty);

      await tester.binding.setSurfaceSize(const Size(390, 845));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light,
            home: const ProfileScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Unggah foto profil'), findsOneWidget);
      expect(find.text('Edit Profil'), findsOneWidget);

      await pumpWrapped(tester, const EditProfileScreen());
      expect(find.text('Edit Profil & Rekening'), findsOneWidget);
      expect(find.text('Bank Tujuan'), findsOneWidget);

      // Fresh account Beranda shows 3-step onboarding checklist
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light,
            home: const BerandaScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Lengkapi Profil Mitra Anda'), findsOneWidget);

      // Fresh account PackagesTabView shows empty state + Buat Paket Pertama
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light,
            home: const Scaffold(body: PackagesTabView()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Belum ada paket layanan'), findsOneWidget);
      expect(find.text('Buat Paket Pertama'), findsOneWidget);
    });

    testWidgets('M09 ChatScreen shows dynamic date dividers and photo attachment button',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 845));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer();
      addTearDown(container.dispose);
      final order = buildSampleOrder(OrderStatus.dpPaid);
      container.read(ordersProvider.notifier).state = <OrderRecord>[order];
      container.read(chatProvider.notifier).state = <String, List<ChatMessage>>{
        order.idPemesanan: <ChatMessage>[
          ChatMessage(
            idPesan: 'msg-1',
            idPemesanan: order.idPemesanan,
            pengirimId: order.idPelanggan,
            penerimaId: 'usr-mitra-01',
            isFromMitra: false,
            isiPesan: 'Halo, konfirmasi jadwal besok.',
            dibaca: true,
            waktuWib: '09:14 WIB',
            createdAt: DateTime(2026, 12, 22, 9, 14),
          ),
        ],
      };

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light,
            home: ChatScreen(orderId: order.idPemesanan),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('22 Des 2026'), findsOneWidget);
      expect(find.byTooltip('Lampirkan foto referensi'), findsOneWidget);
    });

    testWidgets(
        'Atur Paket & Slot navigation and rapid Katalog sub-tab switching never crash',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 845));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.read(mitraSessionProvider.notifier).registerAndStartKyc(
            nama: 'Alang',
            email: 'alang@lensora.id',
            noHp: '+628123456789',
          );
      container.read(mitraSessionProvider.notifier).simulateGateStatus(
            verificationStatus: VerificationStatus.approved,
            sanctionStatus: SanctionStatus.normal,
          );

      final router = container.read(appRouterProvider);
      router.go('/beranda');

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Buka Katalog dulu (tab Kalender), balik Beranda, lalu tap "Atur Paket & Slot"
      await tester.tap(find.text('Katalog'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Beranda'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Atur Paket & Slot'));
      await tester.tap(find.text('Atur Paket & Slot'));
      await tester.pumpAndSettle();
      expect(find.text('Belum ada paket layanan'), findsOneWidget);

      // Pindah cepat antar sub-tab (regresi Duplicate GlobalKey & _dependents.isEmpty)
      await tester.tap(find.text('Kalender'));
      await tester.pump(const Duration(milliseconds: 40));
      await tester.tap(find.text('Paket'));
      await tester.pump(const Duration(milliseconds: 40));
      await tester.tap(find.text('Portofolio'));
      await tester.pump(const Duration(milliseconds: 40));
      await tester.tap(find.text('Paket'));
      await tester.pumpAndSettle();
      expect(find.text('Belum ada paket layanan'), findsOneWidget);

      // Buka editor paket, isi nama (fokus di TextField), simpan & tutup sheet tanpa dispose prematur
      await tester.tap(find.text('Buat Paket Pertama'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Paket Wedding Full');
      await tester.pump();
      await tester.ensureVisible(find.text('Simpan Paket'));
      await tester.tap(find.text('Simpan Paket'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(find.text('Paket Wedding Full'), findsOneWidget);
    });

    testWidgets(
        'Section 01 Minimalism (M00A Splash + M02A..M02E KYC) renders cleanly and passes a11y',
        (tester) async {
      final handle = tester.ensureSemantics();

      // M00A Splash Screen (viewfinder animation + LENSORA wordmark)
      await pumpWrapped(tester, const SplashScreen(), settle: false);
      await tester.pump(const Duration(milliseconds: 1100));
      expect(find.text('LENSORA'), findsOneWidget);
      expect(find.byType(LensoraViewfinderLogo), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Logo Lensora Mitra')), findsOneWidget);

      // M02A KYC 1/4
      await pumpWrapped(tester, const KycStep1Screen());
      expect(find.text('LANGKAH 1 DARI 4'), findsOneWidget);
      expect(find.text('Profil Usaha & Peralatan'), findsOneWidget);
      expect(find.text('Lanjut ke Rekening'), findsOneWidget);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      // M02B KYC 2/4
      await pumpWrapped(tester, const KycStep2Screen());
      expect(find.text('LANGKAH 2 DARI 4'), findsOneWidget);
      expect(find.text('Rekening Pencairan'), findsOneWidget);
      expect(find.text('Lanjut ke Portofolio'), findsOneWidget);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      // M02C KYC 3/4
      await pumpWrapped(tester, const KycStep3Screen());
      expect(find.text('LANGKAH 3 DARI 4'), findsOneWidget);
      expect(find.text('Portofolio Karya Asli'), findsOneWidget);
      expect(find.text('Lanjut ke Ketentuan'), findsOneWidget);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      // M02D KYC 4/4
      await pumpWrapped(tester, const KycStep4Screen());
      expect(find.text('LANGKAH 4 DARI 4'), findsOneWidget);
      expect(find.text('Ketentuan Penyedia Jasa'), findsOneWidget);
      expect(find.text('Kirim Verifikasi Mitra'), findsOneWidget);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      // M02E KYC Status (Menunggu Verifikasi — single active card)
      await pumpWrapped(tester, const KycStatusScreen(), settle: false);
      expect(find.text('Status Verifikasi Akun'), findsOneWidget);
      expect(find.text('MENUNGGU VERIFIKASI'), findsOneWidget);
      expect(find.text('REJECTED'), findsNothing);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      // Flush pending timers before teardown
      await tester.pump(const Duration(seconds: 4));
      handle.dispose();
    });

    testWidgets(
        'PRD v1.6 new Minimalism screens (M01C OTP, M05C Check-in, M14 UU PDP) render cleanly and pass a11y',
        (tester) async {
      final handle = tester.ensureSemantics();

      // M01C OTP Verification
      await pumpWrapped(
        tester,
        const OtpVerificationScreen(
          purpose: OtpPurpose.resetPassword,
          target: 'mitra@lensora.id',
        ),
        settle: false,
      );
      expect(find.text('Atur Ulang Kata Sandi'), findsOneWidget);
      expect(find.text('Verifikasi Kode OTP'), findsOneWidget);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      // M05C Check-in Hari-H Liputan
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final sampleOrder = buildSampleOrder(OrderStatus.dpPaid);
      container.read(ordersProvider.notifier).state = <OrderRecord>[
        sampleOrder,
      ];
      await tester.binding.setSurfaceSize(const Size(390, 845));
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light,
            home: OrderCheckInScreen(orderId: sampleOrder.idPemesanan),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Verifikasi Kehadiran Liputan'), findsOneWidget);
      expect(find.text('Verifikasi & Mulai Liputan'), findsOneWidget);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      // M14 Keamanan Akun & Privasi (UU PDP)
      await pumpWrapped(tester, const AccountSecurityScreen());
      expect(find.text('Keamanan Akun Mitra'), findsOneWidget);
      expect(find.text('Hapus & Anonimisasi Akun'), findsOneWidget);
      expect(find.text('Ajukan Penghapusan Akun'), findsOneWidget);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      handle.dispose();
    });
  });
}
