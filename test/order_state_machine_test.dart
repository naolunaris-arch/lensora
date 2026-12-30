import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lensora/models/entities.dart';
import 'package:lensora/models/enums.dart';
import 'package:lensora/models/order_state_machine.dart';
import 'package:lensora/providers/mitra_providers.dart';
import 'package:lensora/utils/formatters.dart';

void main() {
  group('OrderStateMachine & Pre-Shoot Guards', () {
    test('allows valid full lifecycle transitions', () {
      expect(
        OrderStateMachine.canTransition(
          OrderStatus.awaitingDp,
          OrderStatus.dpPaid,
        ),
        isTrue,
      );
      expect(
        OrderStateMachine.canTransition(
          OrderStatus.dpPaid,
          OrderStatus.onShoot,
        ),
        isTrue,
      );
      expect(
        OrderStateMachine.canTransition(
          OrderStatus.onShoot,
          OrderStatus.editing,
        ),
        isTrue,
      );
      expect(
        OrderStateMachine.canTransition(
          OrderStatus.editing,
          OrderStatus.previewReady,
        ),
        isTrue,
      );
      expect(
        OrderStateMachine.canTransition(
          OrderStatus.previewReady,
          OrderStatus.paidFull,
        ),
        isTrue,
      );
      expect(
        OrderStateMachine.canTransition(
          OrderStatus.paidFull,
          OrderStatus.completed,
        ),
        isTrue,
      );
    });

    test('rejects illegal transitions with 422', () {
      expect(
        () => OrderStateMachine.assertTransition(
          OrderStatus.awaitingDp,
          OrderStatus.completed,
        ),
        throwsA(
          isA<DomainRuleException>()
              .having((e) => e.statusCode, 'statusCode', 422),
        ),
      );
      expect(
        () => OrderStateMachine.assertTransition(
          OrderStatus.editing,
          OrderStatus.reassignmentPending,
        ),
        throwsA(
          isA<DomainRuleException>()
              .having((e) => e.statusCode, 'statusCode', 422),
        ),
      );
    });

    test('pre-shoot guard rejects reportUnavailable when status >= ON_SHOOT', () {
      for (final status in const <OrderStatus>[
        OrderStatus.onShoot,
        OrderStatus.editing,
        OrderStatus.previewReady,
        OrderStatus.paidFull,
        OrderStatus.completed,
      ]) {
        expect(OrderStateMachine.canReportUnavailable(status), isFalse);
        expect(OrderStateMachine.canCancelRefund(status), isFalse);
        expect(
          () => OrderStateMachine.assertReportUnavailable(
            status: status,
            category: EmergencyReasonCategory.medis,
            chronology: 'Demam tinggi mendadak sejak semalam.',
            evidencePath: 'surat_dokter.pdf',
          ),
          throwsA(
            isA<DomainRuleException>()
                .having((e) => e.statusCode, 'statusCode', 422),
          ),
        );
      }
    });

    test('reportUnavailable requires category, chronology, and evidence', () {
      expect(
        () => OrderStateMachine.assertReportUnavailable(
          status: OrderStatus.dpPaid,
          category: EmergencyReasonCategory.medis,
          chronology: 'Demam tinggi mendadak sejak semalam.',
          evidencePath: null,
        ),
        throwsA(
          isA<DomainRuleException>()
              .having((e) => e.statusCode, 'statusCode', 400),
        ),
      );

      expect(
        () => OrderStateMachine.assertReportUnavailable(
          status: OrderStatus.dpPaid,
          category: EmergencyReasonCategory.medis,
          chronology: 'Demam tinggi mendadak sejak semalam.',
          evidencePath: 'surat_dokter.pdf',
        ),
        returnsNormally,
      );
    });

    test('enforces booking date minimum H-1', () {
      final now = DateTime(2026, 12, 23, 14);
      expect(
        () => OrderStateMachine.assertBookingDateH1(
          eventDate: DateTime(2026, 12, 23),
          now: now,
        ),
        throwsA(
          isA<DomainRuleException>()
              .having((e) => e.statusCode, 'statusCode', 422),
        ),
      );
      expect(
        () => OrderStateMachine.assertBookingDateH1(
          eventDate: DateTime(2026, 12, 24),
          now: now,
        ),
        returnsNormally,
      );
    });

    test('validates KYC submission requirements and operational gate', () {
      expect(
        () => OrderStateMachine.assertKycSubmission(
          urlKtp: 'ktp.jpg',
          urlSwafotoKtp: 'swafoto.jpg',
          urlBukuTabungan: 'tabungan.pdf',
          portfolioCount: 3,
          setujuKetentuan: false,
        ),
        throwsA(
          isA<DomainRuleException>()
              .having((e) => e.statusCode, 'statusCode', 400),
        ),
      );

      expect(
        OrderStateMachine.canAccessOperationalFeatures(
          verificationStatus: VerificationStatus.pendingKyc,
          agreedToTerms: true,
          sanctionStatus: SanctionStatus.normal,
        ),
        isFalse,
      );
      expect(
        OrderStateMachine.canAccessOperationalFeatures(
          verificationStatus: VerificationStatus.approved,
          agreedToTerms: true,
          sanctionStatus: SanctionStatus.suspended,
        ),
        isFalse,
      );
      expect(
        OrderStateMachine.canAccessOperationalFeatures(
          verificationStatus: VerificationStatus.approved,
          agreedToTerms: true,
          sanctionStatus: SanctionStatus.normal,
        ),
        isTrue,
      );
    });
  });

  group('Providers Business Rules', () {
    test('CalendarNotifier refuses to unlock BOOKED slot', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final bookedSlot = AvailabilitySlot(
        idKetersediaan: 'avl-booked-test',
        idPenyedia: 'mtr-test',
        tanggal: DateTime(2026, 12, 27),
        jamMulai: '09:00',
        jamSelesai: '13:00',
        status: AvailabilityStatus.booked,
      );
      container.read(calendarProvider.notifier).state = <AvailabilitySlot>[
        bookedSlot,
      ];

      expect(
        () => container
            .read(calendarProvider.notifier)
            .toggleSlotAvailability('avl-booked-test'),
        throwsA(
          isA<DomainRuleException>()
              .having((e) => e.statusCode, 'statusCode', 422),
        ),
      );
    });

    test('WalletNotifier rejects payout above ready balance and deducts valid payout', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(walletProvider.notifier).state = const WalletState(
        saldoSiapTarik: 4275000,
        danaTertahan: 0,
        transactions: <WalletTransaction>[],
        payouts: <PayoutRecord>[],
        nextPayoutSeq: 1,
      );

      final profile = container.read(mitraSessionProvider).profile.copyWith(
            namaBank: 'BCA',
            noRekening: '847201944821',
            atasNamaRekening: 'Mitra Uji',
          );
      expect(
        () => container.read(walletProvider.notifier).submitPayout(
              amount: 9999999,
              profile: profile,
            ),
        throwsA(
          isA<DomainRuleException>()
              .having((e) => e.statusCode, 'statusCode', 400),
        ),
      );

      final before = container.read(walletProvider).saldoSiapTarik;
      final payout = container.read(walletProvider.notifier).submitPayout(
            amount: 1000000,
            profile: profile,
          );
      expect(payout.kodePayout, '#PAY-0001');
      expect(payout.biayaTransfer, 0);
      expect(container.read(walletProvider).saldoSiapTarik, before - 1000000);

      // Minimum payout validation (< Rp50.000 rejected when balance >= Rp50.000)
      expect(
        () => container.read(walletProvider.notifier).submitPayout(
              amount: 25000,
              profile: profile,
            ),
        throwsA(
          isA<DomainRuleException>()
              .having((e) => e.statusCode, 'statusCode', 400),
        ),
      );
    });

    test('PackagesNotifier upserts and deletes package cleanly', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(packagesProvider), isEmpty);
      const pkg = ServicePackage(
        idPaket: 'pkg-test-1',
        idPenyedia: 'mtr-test',
        idKategori: 'cat-wedding',
        namaPaket: 'Paket Uji',
        jenisJasa: ServiceType.foto,
        durasiJam: 4,
        estimasiSelesaiHari: 5,
        harga: 2000000,
        biayaTransport: 0,
        deskripsi: 'Deskripsi uji',
        aktif: true,
      );
      container.read(packagesProvider.notifier).upsertPackage(pkg);
      expect(container.read(packagesProvider).length, 1);

      container.read(packagesProvider.notifier).deletePackage('pkg-test-1');
      expect(container.read(packagesProvider), isEmpty);
    });

    test('AppFormatters formats integer rupiah and RupiahInputFormatter formats live input', () {
      expect(AppFormatters.rupiah(4275000), 'Rp4.275.000');
      expect(AppFormatters.rupiah(-2000000), '-Rp2.000.000');
      expect(AppFormatters.rupiah(1425000, showPlusSign: true), '+Rp1.425.000');
      expect(AppFormatters.rupiahCompact(4275000), 'Rp4,27 jt');

      final formatter = RupiahInputFormatter();
      final formatted = formatter.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(text: '2000000'),
      );
      expect(formatted.text, '2.000.000');
    });

    test('PRD v1.6 wire-format enums, Check-in Hari-H guard & revision cap work strictly', () {
      expect(OrderStatus.fromWire('DP_PAID'), OrderStatus.dpPaid);
      expect(OrderStatus.onShoot.wireValue, 'ON_SHOOT');
      expect(ServiceType.fromWire('KEDUANYA'), ServiceType.keduanya);
      expect(VerificationStatus.fromWire('PENDING_KYC'), VerificationStatus.pendingKyc);
      expect(OtpPurpose.fromWire('DELETE_ACCOUNT'), OtpPurpose.deleteAccount);

      // Check-in Hari-H guard: reject before event date (422)
      expect(
        () => OrderStateMachine.assertCheckInHariH(
          status: OrderStatus.dpPaid,
          eventDate: DateTime(2026, 12, 30),
          now: DateTime(2026, 12, 29, 10),
          inputCode: '739416',
          expectedCode: '739416',
        ),
        throwsA(
          isA<DomainRuleException>()
              .having((e) => e.statusCode, 'statusCode', 422),
        ),
      );

      // Check-in Hari-H guard: reject wrong 6-digit code (422)
      expect(
        () => OrderStateMachine.assertCheckInHariH(
          status: OrderStatus.dpPaid,
          eventDate: DateTime(2026, 12, 29),
          now: DateTime(2026, 12, 29, 9),
          inputCode: '111111',
          expectedCode: '739416',
        ),
        throwsA(
          isA<DomainRuleException>()
              .having((e) => e.statusCode, 'statusCode', 422),
        ),
      );

      // Check-in Hari-H guard: allow exact event date + matching code
      expect(
        () => OrderStateMachine.assertCheckInHariH(
          status: OrderStatus.dpPaid,
          eventDate: DateTime(2026, 12, 29),
          now: DateTime(2026, 12, 29, 9),
          inputCode: '739416',
          expectedCode: '739416',
        ),
        returnsNormally,
      );

      // Revision cap: max 2 revisions
      expect(() => OrderStateMachine.assertRevisionAllowed(0), returnsNormally);
      expect(() => OrderStateMachine.assertRevisionAllowed(1), returnsNormally);
      expect(
        () => OrderStateMachine.assertRevisionAllowed(2),
        throwsA(
          isA<DomainRuleException>()
              .having((e) => e.statusCode, 'statusCode', 422),
        ),
      );
    });
  });
}
