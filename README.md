# Lensora Mobile Mitra (`lensora`)

Aplikasi Flutter khusus **Mitra Penyedia Jasa Fotografi & Videografi** yang diselaraskan 1:1 dengan desain **`minimalism.figcraft`** (*Lensora FIXX Minimalist System — Editorial Minimalism*).

## Arsitektur Desain & Token (`minimalism.figcraft`)

- **Palet Warna (0% UI Blue, Nol Drop Shadow):** `#FFFFFF` (Putih), `#F6F7F7` (Alabaster), `#E8EBEE` (Hairline), `#DCE1E6` (Border), `#111315` (Ink), `#4E5562` (Sekunder), `#5C6473` (Redup), `#047857` (Emerald), `#065F46` (EmeraldDeep), `#ECFDF5` (EmeraldSoft), `#FEF3C7` (WarnBg + ambient corner aura), `#B91C1C` (DangerFg).
- **Logo & Splash (`M00A`):** Viewfinder rounded + cincin fokus optik + siluet subjek + titik fokus Emerald (`#047857`), koreografi autofocus `1800ms` tanpa subtitle dan tanpa tombol `MULAI`, otomatis masuk ke Welcome/Beranda.
- **Navigasi Utama:** Bottom Tab Bar 4 tab monoline (`Beranda`, `Pesanan`, `Katalog`, `Profil`) dengan indikator atas `#047857`.
- **Aturan Copywriting:** Tanpa jargon `Escrow`, tanpa `"DP Lunas (Aman)"` / `"DP 30% Aman"` (gunakan `"Terkonfirmasi"` & `"Uang Muka 30%"`), dan tanpa layar/menu `"Ketentuan & Kepatuhan"`.

## Peta File Layar & Sinkronisasi API / Database / Web Client

Struktur 15 file layar di `lib/screens/` yang selaras dengan kontrak 20 tabel DB (`PRD.md` v1.6) dan desain `minimalism.figcraft` (33 layar) ↔ `web minimalis.figcraft` (16 layar):

| File Flutter (`lib/screens/`) | Layar (`minimalism.figcraft`) | Pasangan Web Client (`web minimalis.figcraft`) | Endpoint API & Tabel DB Utama |
| :--- | :--- | :--- | :--- |
| `splash_screen.dart` | `M00A` Splash Autofocus | `W01` (`/`) | `GET /auth/me`, `POST /auth/refresh` (`users`, `user_sessions`) |
| `welcome_screen.dart` | `M00B1`–`M00B3` Welcome 1–3 | `W01` (`/`), `WM01` | — *(onboarding statis)* |
| `auth_screen.dart` | `M01` Login, `M01B` Daftar | `W04A`, `W04B` | `POST /auth/login`, `/register` (`users`) |
| `otp_verification_screen.dart` | `M01C` Verifikasi OTP & Reset Sandi | `W04C` | `POST /auth/otp/request`, `/auth/otp/verify` (`otp_verifications`) |
| `kyc_screen.dart` | `M02A`–`M02E` Verifikasi 4 Langkah | — *(review Admin)* | `GET/PUT /mitra/kyc`, `GET /mitra/terms-status` (`mitra_profiles`, `portfolios`) |
| `beranda_screen.dart` | `M03` Beranda Mitra | `W05`, `W06`, `W07A` | `GET /mitra/me` (`orders`, `availabilities`, `wallet_ledger`) |
| `orders_list_screen.dart` | `M04` Daftar Pesanan | `W07A`–`W07D` | `GET /orders` (`orders`, `payments`) |
| `order_detail_screen.dart` | `M05`, `M05A`, `M05B`, `M06` | `W07A`–`W07D` | `PATCH /mitra/orders/{id}/progress`, `POST /report-unavailable`, `POST /deliverables` (`orders`, `deliverables`, `order_reassignments`) |
| `order_checkin_screen.dart` | `M05C` Check-in Hari-H Liputan | `W07A` (Kode Check-in 6 digit) | `POST /mitra/orders/{id}/checkin` (`orders`) |
| `katalog_screen.dart` | `M07`, `M07B`, `M07C` | `W01`–`W03` | `CRUD /mitra/packages`, `/portfolios`, `/availabilities` (`service_packages`, `portfolios`, `availabilities`) |
| `chat_screen.dart` | `M09A`, `M09` Chat Klien | `W08` (`/messages`) | `GET/POST /chat/{id}/messages` + WS (`chat_rooms`, `chat_messages`) |
| `wallet_screen.dart` | `M08B`, `M08D` Dompet & Payout | `W06`, `W09B` (`/profile/invoices`) | `GET /mitra/wallet`, `POST /mitra/payouts` (`wallet_ledger`, `payments`, `payouts`) |
| `profile_screen.dart` | `M08`, `M08C`, `M08E`, `M11` | `W03`, `W07B`, `W09` | `GET/PATCH /mitra/profile`, `POST /mitra/bank-change-request`, `POST /mitra/feedbacks/{id}/reply` (`mitra_profiles`, `order_feedbacks`) |
| `account_security_screen.dart` | `M14` Keamanan Akun & Privasi (UU PDP) | `W09C` (`/profile/security`) | `POST /auth/password/change`, `GET/DELETE /auth/devices`, `POST /auth/account/delete` (`auth_devices_tokens`, `audit_logs`) |
| `notifications_screen.dart` | `M12` Pusat Notifikasi | `W07C` (Bell Popover), `W09` | `GET /notifications`, `POST /notifications/read-all` (`notifications`) |

## Verifikasi

```bash
flutter analyze
flutter test
```
