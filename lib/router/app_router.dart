import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lensora/models/enums.dart';
import 'package:lensora/providers/mitra_providers.dart';
import 'package:lensora/screens/account_security_screen.dart';
import 'package:lensora/screens/auth_screen.dart';
import 'package:lensora/screens/beranda_screen.dart';
import 'package:lensora/screens/chat_screen.dart';
import 'package:lensora/screens/katalog_screen.dart';
import 'package:lensora/screens/kyc_screen.dart';
import 'package:lensora/screens/notifications_screen.dart';
import 'package:lensora/screens/order_checkin_screen.dart';
import 'package:lensora/screens/order_detail_screen.dart';
import 'package:lensora/screens/orders_list_screen.dart';
import 'package:lensora/screens/otp_verification_screen.dart';
import 'package:lensora/screens/profile_screen.dart';
import 'package:lensora/screens/splash_screen.dart';
import 'package:lensora/screens/wallet_screen.dart';
import 'package:lensora/screens/welcome_screen.dart';
import 'package:lensora/widgets/app_motion.dart';
import 'package:lensora/widgets/mitra_bottom_nav.dart';

/// Rute deklaratif lengkap Mobile Mitra dengan 6 transisi kohesif:
/// 1. Slide          — Alur linear (Login, Register, KYC 1–4), Dompet & semua menu sejajar Profil
/// 2. Fade           — Splash, Welcome, Status Verifikasi, 4 Tab Utama
/// 3. Zoom           — Pusat Notifikasi (M12)
/// 4. Shared Element — Ruang Chat (`Hero` avatar klien)
/// 5. Modal Sheet    — Form aksi sementara (Lapor Berhalangan, Unggah Hasil, Ajukan Pencairan)
/// 6. Card Stack     — Horizontal parallax card deck untuk Detail Pesanan (M05/M05A)
final appRouterProvider = Provider<GoRouter>((ref) {
  final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
  final sessionNotifier = _RouterRefreshNotifier();
  ref.listen<MitraSessionState>(
    mitraSessionProvider,
    (_, _) => sessionNotifier.notify(),
  );
  ref.onDispose(sessionNotifier.dispose);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/splash',
    refreshListenable: sessionNotifier,
    redirect: (context, state) {
      final session = ref.read(mitraSessionProvider);
      final loc = state.matchedLocation;

      const publicPreAuth = <String>{
        '/splash',
        '/welcome',
        '/login',
        '/register',
        '/otp',
      };
      final isKycRoute = loc.startsWith('/kyc');

      if (!session.isAuthenticated) {
        if (publicPreAuth.contains(loc)) return null;
        return '/welcome';
      }

      if (!session.canAccessOperational &&
          !isKycRoute &&
          !publicPreAuth.contains(loc)) {
        return '/kyc/status';
      }

      return null;
    },
    routes: <RouteBase>[
      // Fade — Splash & Welcome
      GoRoute(
        path: '/splash',
        pageBuilder: (_, state) => buildFixxTransitionPage(
          key: state.pageKey,
          type: FixxPageTransitionType.fade,
          child: const SplashScreen(),
        ),
      ),
      GoRoute(
        path: '/welcome',
        pageBuilder: (_, state) => buildFixxTransitionPage(
          key: state.pageKey,
          type: FixxPageTransitionType.fade,
          child: const WelcomeScreen(),
        ),
      ),

      // Slide — Alur linear Login, Register & Verifikasi 1–4
      GoRoute(
        path: '/login',
        pageBuilder: (_, state) => buildFixxTransitionPage(
          key: state.pageKey,
          child: const LoginScreen(),
        ),
      ),
      GoRoute(
        path: '/register',
        pageBuilder: (_, state) => buildFixxTransitionPage(
          key: state.pageKey,
          child: const RegisterScreen(),
        ),
      ),
      // Slide — Verifikasi OTP 6 Digit & Reset Kata Sandi (M01C)
      GoRoute(
        path: '/otp',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (_, state) {
          final q = state.uri.queryParameters;
          return buildFixxTransitionPage(
            key: state.pageKey,
            child: OtpVerificationScreen(
              purpose: OtpPurpose.fromWire(q['purpose']),
              target: q['target'] ?? '',
              pendingBank: q['bank'],
              pendingRekening: q['rekening'],
              pendingAtasNama: q['owner'],
            ),
          );
        },
      ),
      GoRoute(
        path: '/kyc/step1',
        pageBuilder: (_, state) => buildFixxTransitionPage(
          key: state.pageKey,
          child: const KycStep1Screen(),
        ),
      ),
      GoRoute(
        path: '/kyc/step2',
        pageBuilder: (_, state) => buildFixxTransitionPage(
          key: state.pageKey,
          child: const KycStep2Screen(),
        ),
      ),
      GoRoute(
        path: '/kyc/step3',
        pageBuilder: (_, state) => buildFixxTransitionPage(
          key: state.pageKey,
          child: const KycStep3Screen(),
        ),
      ),
      GoRoute(
        path: '/kyc/step4',
        pageBuilder: (_, state) => buildFixxTransitionPage(
          key: state.pageKey,
          child: const KycStep4Screen(),
        ),
      ),

      // Fade — Status Verifikasi (M02E)
      GoRoute(
        path: '/kyc/status',
        pageBuilder: (_, state) => buildFixxTransitionPage(
          key: state.pageKey,
          type: FixxPageTransitionType.fade,
          child: const KycStatusScreen(),
        ),
      ),

      // Fade — 4 Tab Utama Persisten (IndexedStack + transisi fade-slide halus)
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _MitraShellScaffold(navigationShell: navigationShell);
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/beranda',
                builder: (_, _) => const BerandaScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/pesanan',
                builder: (_, _) => const OrdersListScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/katalog',
                pageBuilder: (_, state) {
                  final tabParam = state.uri.queryParameters['tab'];
                  final idx = switch (tabParam) {
                    'paket' => 1,
                    'portofolio' => 2,
                    _ => 0,
                  };
                  return NoTransitionPage<void>(
                    key: const ValueKey<String>('katalog_tab'),
                    child: KatalogScreen(initialSubTab: idx),
                  );
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/profil',
                builder: (_, _) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),

      // Card Stack — Detail Pesanan (M05/M05A)
      GoRoute(
        path: '/pesanan/:id',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (_, state) => buildFixxTransitionPage(
          key: state.pageKey,
          type: FixxPageTransitionType.cardStack,
          child: OrderDetailScreen(orderId: state.pathParameters['id']!),
        ),
      ),

      // Modal Sheet — Check-in Hari-H (M05C), Lapor Berhalangan (M05B) & Unggah Hasil (M06)
      GoRoute(
        path: '/pesanan/:id/checkin',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (_, state) => buildFixxTransitionPage(
          key: state.pageKey,
          type: FixxPageTransitionType.modalSheet,
          child: OrderCheckInScreen(orderId: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/pesanan/:id/lapor-berhalangan',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (_, state) => buildFixxTransitionPage(
          key: state.pageKey,
          type: FixxPageTransitionType.modalSheet,
          child: ReportUnavailableScreen(orderId: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/pesanan/:id/unggah-hasil',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (_, state) => buildFixxTransitionPage(
          key: state.pageKey,
          type: FixxPageTransitionType.modalSheet,
          child: UploadDeliverablesScreen(orderId: state.pathParameters['id']!),
        ),
      ),

      // Slide — Dompet & Pencairan Dana (M08B)
      GoRoute(
        path: '/dompet',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (_, state) => buildFixxTransitionPage(
          key: state.pageKey,
          child: const WalletScreen(),
        ),
      ),

      // Modal Sheet — Form Ajukan Pencairan Dana (M08D)
      GoRoute(
        path: '/dompet/tarik',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (_, state) => buildFixxTransitionPage(
          key: state.pageKey,
          type: FixxPageTransitionType.modalSheet,
          child: const PayoutFormScreen(),
        ),
      ),

      // Slide — Ulasan & Keluhan Terpadu (M08C) — konsisten antar menu Profil
      GoRoute(
        path: '/ulasan-keluhan',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (_, state) => buildFixxTransitionPage(
          key: state.pageKey,
          child: const ReviewsComplaintsScreen(),
        ),
      ),

      // Slide — Daftar Chat Klien
      GoRoute(
        path: '/chat',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (_, state) => buildFixxTransitionPage(
          key: state.pageKey,
          child: const ChatListScreen(),
        ),
      ),

      // Shared Element (`Hero` avatar klien) — Ruang Chat (M09)
      GoRoute(
        path: '/chat/:orderId',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (_, state) => buildFixxTransitionPage(
          key: state.pageKey,
          type: FixxPageTransitionType.sharedElement,
          child: ChatScreen(orderId: state.pathParameters['orderId']!),
        ),
      ),

      // Slide — Peralatan Kerja (M11) — konsisten menu Profil
      GoRoute(
        path: '/peralatan',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (_, state) => buildFixxTransitionPage(
          key: state.pageKey,
          child: const GearScreen(),
        ),
      ),

      // Zoom — Pusat Notifikasi (M12)
      GoRoute(
        path: '/notifikasi',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (_, state) => buildFixxTransitionPage(
          key: state.pageKey,
          type: FixxPageTransitionType.zoom,
          child: const NotificationsScreen(),
        ),
      ),

      // Slide — Edit Profil Usaha & Ubah Rekening Pencairan (M08E)
      GoRoute(
        path: '/profil/edit',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (_, state) => buildFixxTransitionPage(
          key: state.pageKey,
          child: const EditProfileScreen(),
        ),
      ),

      // Slide — Keamanan Akun, Perangkat & Privasi UU PDP (M14)
      GoRoute(
        path: '/profil/keamanan',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (_, state) => buildFixxTransitionPage(
          key: state.pageKey,
          child: const AccountSecurityScreen(),
        ),
      ),
    ],
  );
});

class _RouterRefreshNotifier extends ChangeNotifier {
  void notify() => notifyListeners();
}

/// Shell 4 tab utama memakai `StatefulShellRoute.indexedStack` dengan transisi
/// Fade + micro-slide halus setiap kali tab berganti (tanpa memblokir tab lain).
class _MitraShellScaffold extends ConsumerStatefulWidget {
  const _MitraShellScaffold({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<_MitraShellScaffold> createState() =>
      _MitraShellScaffoldState();
}

class _MitraShellScaffoldState extends ConsumerState<_MitraShellScaffold>
    with SingleTickerProviderStateMixin {
  late final AnimationController _tabAnim;
  late final Animation<double> _tabFade;
  late final Animation<Offset> _tabSlide;
  int _lastIndex = 0;

  @override
  void initState() {
    super.initState();
    _lastIndex = widget.navigationShell.currentIndex;
    _tabAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
      value: 1.0,
    );
    final curved = CurvedAnimation(
      parent: _tabAnim,
      curve: Curves.easeOutCubic,
    );
    _tabFade = Tween<double>(begin: 0.84, end: 1.0).animate(curved);
    _tabSlide = Tween<Offset>(
      begin: const Offset(0, 0.012),
      end: Offset.zero,
    ).animate(curved);
  }

  @override
  void didUpdateWidget(covariant _MitraShellScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    final current = widget.navigationShell.currentIndex;
    if (current != _lastIndex) {
      _lastIndex = current;
      _tabAnim.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _tabAnim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(ordersProvider);
    final urgentCount = orders
        .where(
          (o) =>
              o.status == OrderStatus.dpPaid ||
              o.status == OrderStatus.disputed,
        )
        .length;
    final disableAnim = MediaQuery.of(context).disableAnimations;

    return Scaffold(
      body: disableAnim
          ? widget.navigationShell
          : FadeTransition(
              opacity: _tabFade,
              child: SlideTransition(
                position: _tabSlide,
                child: widget.navigationShell,
              ),
            ),
      bottomNavigationBar: MitraBottomNav(
        currentIndex: widget.navigationShell.currentIndex,
        orderBadgeCount: urgentCount,
        onTap: (index) {
          widget.navigationShell.goBranch(
            index,
            initialLocation: index == widget.navigationShell.currentIndex,
          );
        },
      ),
    );
  }
}
