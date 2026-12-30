import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lensora/providers/mitra_providers.dart';
import 'package:lensora/theme/app_colors.dart';
import 'package:lensora/theme/app_spacing.dart';
import 'package:lensora/theme/app_typography.dart';
import 'package:lensora/widgets/app_buttons.dart';
import 'package:lensora/widgets/app_inputs.dart';
import 'package:lensora/widgets/app_motion.dart';
import 'package:lensora/widgets/lensora_logo.dart';
import 'package:lensora/widgets/preauth_chrome.dart';

/// M01 — Masuk Mitra (`minimalism.figcraft`: header uppercase, input bordered,
/// tombol pill Emerald + OAuth Google/Apple, footer pinned hairline).
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _emailError;
  String? _passwordError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    final email = _emailController.text.trim();
    final pass = _passwordController.text;
    setState(() {
      _emailError =
          email.isEmpty ? 'Alamat email atau no. HP wajib diisi.' : null;
      _passwordError =
          pass.length < 6 ? 'Kata sandi minimal 6 karakter.' : null;
    });
    if (_emailError != null || _passwordError != null) return;

    ref.read(mitraSessionProvider.notifier).signInApproved(email: email);
    context.go('/beranda');
  }

  void _handleOAuth(String providerName) {
    ref.read(mitraSessionProvider.notifier).signInApproved();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Berhasil masuk melalui $providerName.')),
    );
    context.go('/beranda');
  }

  void _showForgotPasswordDialog() {
    final target = Uri.encodeComponent(_emailController.text.trim());
    context.push('/otp?purpose=RESET_PASSWORD&target=$target');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgCanvas,
      appBar: MinimalismPreAuthAppBar(
        title: 'Masuk Mitra',
        onBack: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/welcome');
          }
        },
      ),
      bottomNavigationBar: MinimalismStickyFooter(
        verticalPadding: 6,
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          children: <Widget>[
            Text(
              'Belum punya akun mitra?',
              style: AppTypography.bodyMedium(),
            ),
            InkWell(
              onTap: () => context.push('/register'),
              borderRadius: BorderRadius.circular(AppRadius.mini),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: AppSpacing.minTouchTarget,
                  minHeight: AppSpacing.minTouchTarget,
                ),
                child: Center(
                  widthFactor: 1.0,
                  heightFactor: 1.0,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      'Daftar',
                      style: AppTypography.labelButton(
                        color: AppColors.emerald,
                      ).copyWith(fontSize: 13),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          const Positioned(
            right: -60,
            top: -80,
            child: MinimalismAmbientAura(
              diameter: 220,
              color: AppColors.emeraldSoft,
              peakOpacity: 0.78,
            ),
          ),
          SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(28, 28, 28, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Semantics(
                    header: true,
                    child: Text(
                      'Masuk ke Lensora',
                      style: AppTypography.headingH2().copyWith(fontSize: 24),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Kelola pesanan, jadwal, dan pencairan dana Anda.',
                    style: AppTypography.bodyMedium(
                      
                    ),
                  ),
                  const SizedBox(height: 28),
                  FixxTextField(
                    label: 'Alamat Email / No. HP',
                    controller: _emailController,
                    hintText: 'Masukkan email atau nomor HP',
                    errorText: _emailError,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    showIdleBorder: true,
                  ),
                  const SizedBox(height: 18),
                  FixxTextField(
                    label: 'Kata Sandi',
                    controller: _passwordController,
                    hintText: 'Masukkan kata sandi',
                    errorText: _passwordError,
                    obscureText: true,
                    showPasswordToggle: true,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _handleLogin(),
                    showIdleBorder: true,
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: InkWell(
                      onTap: _showForgotPasswordDialog,
                      borderRadius: BorderRadius.circular(AppRadius.mini),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: AppSpacing.minTouchTarget,
                        ),
                        child: Align(
                          alignment: Alignment.centerRight,
                          widthFactor: 1.0,
                          heightFactor: 1.0,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Text(
                              'Lupa kata sandi?',
                              style: AppTypography.bodySmall(
                                color: AppColors.emeraldDeep,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  FixxButton(
                    label: 'Masuk ke Beranda',
                    pill: true,
                    onPressed: _handleLogin,
                  ),
                  const SizedBox(height: 26),
                  Row(
                    children: <Widget>[
                      const Expanded(child: Divider()),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                        child: Text(
                          'atau',
                          style: AppTypography.bodySmall(
                            color: AppColors.textMuted,
                            weight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const Expanded(child: Divider()),
                    ],
                  ),
                  const SizedBox(height: 22),
                  FixxButton(
                    label: 'Lanjutkan dengan Google',
                    variant: FixxButtonVariant.outline,
                    pill: true,
                    leading: const GoogleOAuthMark(),
                    onPressed: () => _handleOAuth('Google'),
                  ),
                  const SizedBox(height: 12),
                  FixxButton(
                    label: 'Lanjutkan dengan Apple',
                    variant: FixxButtonVariant.outline,
                    pill: true,
                    leading: const Icon(
                      Icons.apple,
                      size: 20,
                      color: AppColors.textPrimary,
                    ),
                    onPressed: () => _handleOAuth('Apple'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// M01B — Daftar Akun Mitra (`minimalism.figcraft`: seluruh kolom mulai kosong,
/// bordered inputs, tombol pill Emerald, catatan estimasi 1x24 jam, footer pinned).
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  String? _nameErr;
  String? _emailErr;
  String? _phoneErr;
  String? _passErr;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() {
      _nameErr =
          _nameCtrl.text.trim().isEmpty ? 'Nama lengkap wajib diisi.' : null;
      _emailErr = !_emailCtrl.text.contains('@')
          ? 'Masukkan alamat email yang valid.'
          : null;
      _phoneErr = _phoneCtrl.text.trim().length < 9
          ? 'Nomor WhatsApp aktif wajib diisi.'
          : null;
      _passErr = _passCtrl.text.length < 8
          ? 'Kata sandi minimal 8 karakter.'
          : null;
    });

    if (_nameErr != null ||
        _emailErr != null ||
        _phoneErr != null ||
        _passErr != null) {
      return;
    }

    ref.read(mitraSessionProvider.notifier).registerAndStartKyc(
          nama: _nameCtrl.text,
          email: _emailCtrl.text,
          noHp: _phoneCtrl.text,
        );
    context.push('/kyc/step1');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgCanvas,
      appBar: MinimalismPreAuthAppBar(
        title: 'Daftar Akun Mitra',
        onBack: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/welcome');
          }
        },
      ),
      bottomNavigationBar: MinimalismStickyFooter(
        verticalPadding: 6,
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          children: <Widget>[
            Text(
              'Sudah terdaftar?',
              style: AppTypography.bodyMedium(),
            ),
            InkWell(
              onTap: () => context.go('/login'),
              borderRadius: BorderRadius.circular(AppRadius.mini),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: AppSpacing.minTouchTarget,
                  minHeight: AppSpacing.minTouchTarget,
                ),
                child: Center(
                  widthFactor: 1.0,
                  heightFactor: 1.0,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      'Masuk',
                      style: AppTypography.labelButton(
                        color: AppColors.emerald,
                      ).copyWith(fontSize: 13),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 22, 28, 24),
          child: FixxFadeSlideIn(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text(
                    'Buat Akun Mitra',
                    style: AppTypography.headingH2().copyWith(fontSize: 24),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Verifikasi identitas 4 langkah menyusul setelah pendaftaran.',
                  style: AppTypography.bodyMedium(
                    
                  ),
                ),
                const SizedBox(height: 22),
                FixxTextField(
                  label: 'Nama Lengkap',
                  controller: _nameCtrl,
                  hintText: 'Masukkan nama lengkap Anda',
                  errorText: _nameErr,
                  textInputAction: TextInputAction.next,
                  showIdleBorder: true,
                ),
                const SizedBox(height: 16),
                FixxTextField(
                  label: 'Alamat Email',
                  controller: _emailCtrl,
                  hintText: 'contoh@studio.id',
                  errorText: _emailErr,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  showIdleBorder: true,
                ),
                const SizedBox(height: 16),
                FixxTextField(
                  label: 'Nomor WhatsApp',
                  controller: _phoneCtrl,
                  hintText: '0812 3456 7890',
                  errorText: _phoneErr,
                  keyboardType: TextInputType.phone,
                  tabularNumbers: true,
                  textInputAction: TextInputAction.next,
                  showIdleBorder: true,
                ),
                const SizedBox(height: 16),
                FixxTextField(
                  label: 'Kata Sandi (min. 8 karakter)',
                  controller: _passCtrl,
                  hintText: 'Minimal 8 karakter',
                  errorText: _passErr,
                  obscureText: true,
                  showPasswordToggle: true,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  showIdleBorder: true,
                ),
                const SizedBox(height: 24),
                FixxButton(
                  label: 'Daftar & Lanjut Verifikasi',
                  pill: true,
                  onPressed: _submit,
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.bgSurfaceSoft,
                    borderRadius: BorderRadius.circular(AppRadius.control),
                    border: Border.all(color: AppColors.hairline),
                  ),
                  child: Text(
                    'Estimasi peninjauan verifikasi Admin maksimal 1x24 jam kerja.',
                    style: AppTypography.bodySmall(
                      
                    ),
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
