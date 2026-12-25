# PHASE 2 — LAPORAN PENYELESAIAN AUTH, PROFILE & ONBOARDING

**Tanggal:** 12 Desember 2026  
**Proyek:** Wardrobe Sense (`Chrizzy-Slatt/wardrobe_sense`, branch `feature/wardrobe-redesign`)  
**Status Tahap:** Stage 2.1–2.8 Selesai (Menunggu Review & Persetujuan Pengguna)  
**Database Utama:** `wardrobe_sense` (tidak dimodifikasi, tetap 7/7 migrations)

---

## 1. Ringkasan Eksekutif & Status Implementasi

Seluruh lingkup **Phase 2 — Auth, Profile & Onboarding Completion (Stage 2.2–2.8)** telah diimplementasikan dan diverifikasi pada backend NestJS, database PostgreSQL terisolasi (`wardrobe_sense_phase2_qa_test`), serta aplikasi Flutter tanpa menambahkan migration database baru (tetap 7/7 migrations), tanpa mengubah file `.env` aktual, dan tanpa mengubah logika payment maupun shipping.

Capaian utama:
- **Email Delivery Architecture:** `EmailDeliveryAdapter` dengan default `EMAIL_PROVIDER=MOCK` dan adapter opsional `SMTP` yang kompatibel dengan Mailpit lokal.
- **Forgot & Reset Password:** Token acak kriptografis ber-hash SHA-256, konsumsi atomik *single-use*, anti account enumeration, rate limiting, serta pencabutan seluruh sesi/refresh token setelah reset.
- **Email Verification:** Token verifikasi ber-hash SHA-256 yang terikat pada user, pembaruan `User.emailVerifiedAt`, serta kompatibilitas penuh bagi akun lama yang belum terverifikasi.
- **Change Password & Session Management:** Verifikasi password lama, rotasi sesi baru sambil mencabut seluruh sesi lama, daftar sesi aktif (`GET /auth/sessions`), pencabutan sesi tunggal dengan ownership check, dan pencabutan seluruh sesi lain (`DELETE /auth/sessions`).
- **Guard Hardening:** `AccessTokenGuard` kini memvalidasi `User.passwordChangedAt` serta menyinkronkan `role` langsung dari database.
- **Onboarding & Fashion Preferences:** Endpoint `GET /users/me/preferences` dan `PUT /users/me/preferences` terhubung ke `OnboardingScreen` (menyimpan preferensi gaya, warna, dan acara sebelum menandai onboarding selesai, serta memuat ulang preferensi saat diedit dari Profile).

---

## 2. Arsitektur Autentikasi & Keamanan

- **Token Opaque & Hashing (`TokenService`):** Token reset password dan verifikasi email menggunakan `generateOpaqueToken()` (32-byte `base64url`) dan disimpan ke PostgreSQL hanya dalam bentuk digest SHA-256 (`tokenHash`).
- **Password Hashing (`PasswordService`):** Menggunakan Argon2id untuk seluruh alur registrasi, reset password, dan perubahan password.
- **JWT Access Token (`AccessTokenService` + `AccessTokenGuard`):** Mengikat `sub`, `sid`, `role`, `jti`, dan `iat` terhadap status aktif `Session` dan `User` di PostgreSQL.
- **RBAC (`RolesGuard` + `@Roles(...)`):** Memvalidasi role pengguna terhadap metadata endpoint.

---

## 3. Matriks Status Fitur Autentikasi, Profil & Onboarding

| Fitur | Status Sebelum Phase 2 | Status Sesudah Phase 2 |
|---|---|---|
| Registration & Login | IMPLEMENTED & VERIFIED | **IMPLEMENTED & VERIFIED** |
| Refresh Token Rotation & Logout | IMPLEMENTED & VERIFIED | **IMPLEMENTED & VERIFIED** |
| Forgot Password (`POST /auth/forgot-password` + `ForgotPasswordScreen`) | UI ONLY | **IMPLEMENTED & VERIFIED** |
| Reset Password (`POST /auth/reset-password` + `ResetPasswordScreen`) | NOT IMPLEMENTED | **IMPLEMENTED & VERIFIED** |
| Email Verification (`POST /auth/verify-email`, `resend-verification`, `ProfileScreen`) | NOT IMPLEMENTED | **IMPLEMENTED & VERIFIED** |
| Change Password (`POST /auth/change-password` + `ChangePasswordScreen`) | NOT IMPLEMENTED | **IMPLEMENTED & VERIFIED** |
| Session Management (`GET/DELETE /auth/sessions` + `ActiveSessionsScreen`) | NOT IMPLEMENTED | **IMPLEMENTED & VERIFIED** |
| Fashion Preferences (`GET/PUT /users/me/preferences` + `OnboardingScreen`) | PARTIAL | **IMPLEMENTED & VERIFIED** |
| `AccessTokenGuard` (`passwordChangedAt` & DB role sync) | PARTIAL | **IMPLEMENTED & VERIFIED** |
| Profile Photo (`avatarObjectKey`) | PARTIAL (Schema Only) | **DEFERRED** (di luar scope Phase 2) |

---

## 4. Strategi Pengiriman Email (`EmailDeliveryAdapter`)

- `backend/src/auth/email/email-delivery.interface.ts`: Kontrak `EmailDeliveryAdapter` (`send(message)`).
- `backend/src/auth/email/mock-email-delivery.service.ts`: Adapter default (`EMAIL_PROVIDER=MOCK`). Tidak pernah mencetak token mentah ke log aplikasi, dan menonaktifkan penyimpanan pesan memori saat `APP_ENV=production`.
- `backend/src/auth/email/smtp-email-delivery.service.ts`: Adapter `SMTP` berbasis `node:net` yang kompatibel dengan Mailpit lokal (`SMTP_HOST=127.0.0.1`, `SMTP_PORT=1025`) tanpa menambah dependensi eksternal.
- `backend/src/auth/email/email-delivery.registry.ts`: Memilih adapter berdasarkan `EMAIL_PROVIDER`.

---

## 5. Forgot Password & Reset Password

- `POST /auth/forgot-password` (`ForgotPasswordDto`):
  - Mengembalikan respons generik `200 OK` untuk email terdaftar maupun tidak terdaftar guna mencegah *account enumeration*.
  - Tetap menghasilkan opaque token meskipun akun tidak ditemukan untuk menekan perbedaan timing yang mencolok.
  - Menandai token reset lama yang belum terpakai sebagai `consumedAt = now`, menyimpan `tokenHash` baru dengan TTL `PASSWORD_RESET_TTL_MINUTES` (default 15 menit), lalu mengirim email via `EmailDeliveryRegistry`.
- `POST /auth/reset-password` (`ResetPasswordDto`):
  - Menggunakan `tx.passwordResetToken.updateMany({ where: { id, consumedAt: null, expiresAt: { gt: now } }, data: { consumedAt: now } })` untuk menjamin konsumsi atomik *single-use* saat terjadi *concurrent requests*.
  - Meng-hash password baru, memperbarui `User.passwordHash` & `User.passwordChangedAt`, membatalkan token reset lain, dan mencabut seluruh `Session` & `RefreshToken` aktif user.

---

## 6. Email Verification

- `POST /auth/resend-verification` (Dilindungi `AccessTokenGuard`):
  - Jika `User.emailVerifiedAt` sudah terisi, mengembalikan `{ verified: true }`.
  - Jika belum, menonaktifkan token verifikasi lama, membuat token baru dengan TTL `EMAIL_VERIFICATION_TTL_HOURS` (default 24 jam), dan mengirim via `EmailDeliveryRegistry`.
- `POST /auth/verify-email` (`VerifyEmailDto`):
  - Klaim atomik `EmailVerificationToken` (`consumedAt === null` dan `expiresAt > now`), mengisi `User.emailVerifiedAt`, serta menolak penggunaan ulang token yang sama secara konsisten (`400 Bad Request`).
- `GET /auth/me` sekarang menyertakan field `emailVerifiedAt`. User lama dengan `emailVerifiedAt === null` tetap dapat login agar kompatibel dengan data dan pengujian sebelumnya.

---

## 7. Change Password & Manajemen Sesi

- `POST /auth/change-password` (`ChangePasswordDto`, dilindungi `AccessTokenGuard`):
  - Memverifikasi `currentPassword`, menolak jika `newPassword === currentPassword`.
  - Dalam satu `prisma.$transaction`, mencabut seluruh `Session` dan `RefreshToken` lama, memperbarui `passwordHash` & `passwordChangedAt`, lalu membuat sesi baru yang valid dan mengembalikan `AuthSessionResult` baru.
- `GET /auth/sessions`: Menampilkan sesi aktif milik user (`id`, `userAgent`, `lastSeenAt`, `expiresAt`, `createdAt`, `isCurrent`) tanpa mengekspos `ipAddress`, `deviceId`, atau token mentah.
- `DELETE /auth/sessions/:sessionId`: Memeriksa kepemilikan sesi (`session.userId === request.auth.userId`) sebelum mencabut sesi; mengembalikan `404` jika bukan milik user.
- `DELETE /auth/sessions`: Mencabut seluruh sesi aktif lain kecuali `currentSessionId`.

---

## 8. Hardening `AccessTokenGuard` & `RolesGuard`

- `AccessTokenGuard` (`backend/src/auth/security/access-token.guard.ts`) kini memilih `passwordChangedAt` dan `createdAt` sesi:
  - Menolak access token jika `claims.iat < Math.floor(passwordChangedAt.getTime() / 1000)` atau `session.createdAt < passwordChangedAt`.
  - Memastikan `session.user.role === claims.role` dan mengisi `request.auth.role = session.user.role` langsung dari database.
- `RolesGuard` terverifikasi menolak `CUSTOMER` pada endpoint yang membutuhkan `@Roles('ADMIN')` (`ForbiddenException`).

---

## 9. Onboarding & Manajemen Preferensi Fashion

- `UsersService.getPreferences` & `UsersService.updatePreferences` (`backend/src/users/users.service.ts`):
  - `GET /users/me/preferences` mengembalikan `{ preferredStyles, preferredColors, occasions, updatedAt }` (array kosong jika belum pernah diatur).
  - `PUT /users/me/preferences` memvalidasi `WardrobeStyle[]`, `string[]`, dan `WardrobeOccasion[]` melalui `UpdatePreferencesDto`, melakukan deduplikasi nilai, lalu menyimpan via `upsert` ke `UserStylePreference`.

---

## 10. Integrasi Aplikasi Flutter

- **Models & Repository:**
  - `SessionInfo` (`mobile/lib/features/auth/data/models/session_info.dart`)
  - `UserPreferences` (`mobile/lib/features/auth/data/models/user_preferences.dart`)
  - `DioAuthRemoteDataSource` & `DefaultAuthRepository` diperluas untuk seluruh endpoint Phase 2.
- **Screens & Routing (`app_router.dart`):**
  - `ForgotPasswordScreen`: Terhubung ke `POST /auth/forgot-password` dengan tombol lanjut ke `/auth/reset-password`.
  - `ResetPasswordScreen` (`/auth/reset-password`): Input token reset, password baru, dan konfirmasi password.
  - `ChangePasswordScreen` (`/profile/change-password`): Input current password, new password, dan konfirmasi.
  - `ActiveSessionsScreen` (`/profile/sessions`): Daftar perangkat aktif, badge `CURRENT`, revokasi per sesi, dan *Sign Out All Other Sessions*.
  - `ProfileScreen`: Menambahkan `_EmailVerificationTile` (status verified/unverified, resend, dialog input token) serta tautan `Change Password` dan `Active Sessions`.
  - `OnboardingScreen`: Memuat preferensi awal via `getPreferences()` saat dibuka, dan memanggil `updatePreferences(...)` **sebelum** `completeOnboarding()` agar kegagalan simpan preferensi tidak menandai onboarding selesai secara parsial.

---

## 11. Skema Database & Verifikasi Tanpa Migration ke-8

Seluruh model yang dibutuhkan (`User`, `UserProfile`, `UserStylePreference`, `PasswordResetToken`, `EmailVerificationToken`, `Session`, `RefreshToken`, `UserRole`) sudah tersedia pada `backend/prisma/schema.prisma`. Tidak ada perubahan skema maupun migration baru yang dibuat.

---

## 12. Rate Limiting & Mitigasi Anti-Enumeration

`AuthRateLimiterService` (`backend/src/auth/security/auth-rate-limiter.service.ts`) menerapkan pembatasan *sliding-window* berbasis IP dan identifier ter-normalisasi (`forgot:ip`, `forgot:email`, `reset:ip`, `resend:ip`, `resend:user`, `verify:ip`), mengembalikan HTTP `429 Too Many Requests` saat melebihi batas.

---

## 13. Isolasi Environment & Keamanan Konfigurasi

`backend/.env.example` telah diperbarui untuk mendokumentasikan `EMAIL_PROVIDER=MOCK`, `EMAIL_FROM`, `SMTP_HOST=127.0.0.1`, `SMTP_PORT=1025`, `PASSWORD_RESET_TTL_MINUTES=15`, dan `EMAIL_VERIFICATION_TTL_HOURS=24`. File `.env` aktual tidak diubah dan tidak ada kredensial yang ditampilkan.

---

## 14. Pengujian Automated Unit & Widget (`P2-TC01`–`P2-TC30b`)

- **Backend (`backend/src/auth/phase2-auth.spec.ts`):** 12 unit test baru (`P2-TC01`–`P2-TC12`) menguji `MockEmailDeliveryService`, `EmailDeliveryRegistry`, `AuthRateLimiterService`, `forgotPassword`, `resetPassword`, `verifyEmail`, `changePassword`, ownership `revokeSession`, `AccessTokenGuard`, `RolesGuard`, dan `UsersService.updatePreferences`.
- **Flutter (`mobile/test/features/auth/phase2_auth_flow_test.dart`):** 5 widget test baru (`P2-TC27`, `P2-TC28`, `P2-TC29`, `P2-TC30`, `P2-TC30b`) menguji `ForgotPasswordScreen`, `ResetPasswordScreen`, `ActiveSessionsScreen`, `ChangePasswordScreen`, dan urutan atomik `OnboardingScreen`.

---

## 15. Verifikasi Real PostgreSQL QA (`wardrobe_sense_phase2_qa_test`)

Dijalankan melalui `backend/test/phase2-auth-qa.integration.ts` pada database terisolasi `wardrobe_sense_phase2_qa_test` (7/7 migrations diterapkan):
- Registrasi dan login user belum terverifikasi tetap berfungsi.
- `forgotPassword` menyimpan `tokenHash` SHA-256 (bukan token mentah).
- **Concurrent `resetPassword` race test:** 2 pemanggilan paralel dengan token yang sama menghasilkan **tepat 1 berhasil dan 1 ditolak**.
- Access token dan refresh token lama ditolak oleh `AccessTokenGuard` dan `AuthService.refresh` setelah reset, sedangkan login baru di detik yang sama tetap berhasil.
- `resendVerification` + `verifyEmail` menyimpan `emailVerifiedAt` dan menolak penggunaan ulang token yang sama.
- `changePassword` mencabut seluruh sesi lama dan menerbitkan sesi baru yang aktif; revokasi sesi lintas-user ditolak.
- `updatePreferences` & `getPreferences` menyimpan dan memuat ulang `WardrobeStyle[]`, `preferredColors`, dan `WardrobeOccasion[]`.
- Perubahan `User.role` di database langsung menggugurkan JWT dengan claim role lama pada `AccessTokenGuard`.
- Hasil akhir eksekusi: **`PHASE2_REAL_DB_QA_PASSED`**.

---

## 16. Hasil Regresi Backend

- `npx prisma validate`: **Valid**
- `npx prisma migrate status` (pada `wardrobe_sense`): **7/7 migrations, Database schema is up to date**
- `npx tsc -p tsconfig.build.json --noEmit`: **0 errors**
- `npm run lint` (`oxlint --type-aware src/ test/`): **0 errors**, 12 pre-existing warnings (`unbound-method` pada file spec lama)
- `npm run build` (`nest build`): **PASS**
- `npm test`: **41/41 suites passed, 212/212 tests passed**

---

## 17. Hasil Regresi Flutter

- `flutter analyze --no-pub`: **0 issues**
- `flutter test --no-pub`: **164/164 tests passed**
- `flutter build web --no-pub --dart-define=API_BASE_URL=http://127.0.0.1:3000/api/v1`: **PASS (`build/web`, 81.8s)**

---

## 18. Batasan & Item yang Ditunda

- `EMAIL_PROVIDER=MOCK` dan mode `SMTP` lokal tidak mengirim email ke inbox internet publik pada tahap demonstrasi ini.
- Upload foto profil (`UserProfile.avatarObjectKey`) dan Phase 13 (Admin Web Dashboard) tetap ditunda sesuai roadmap.
- Belum dilakukan commit maupun push ke GitHub.

---

## 19. Daftar File yang Dibuat & Dimodifikasi

- **Backend Baru:**
  - `backend/src/auth/email/email-delivery.interface.ts`
  - `backend/src/auth/email/mock-email-delivery.service.ts`
  - `backend/src/auth/email/smtp-email-delivery.service.ts`
  - `backend/src/auth/email/email-delivery.registry.ts`
  - `backend/src/auth/security/auth-rate-limiter.service.ts`
  - `backend/src/auth/dto/forgot-password.dto.ts`
  - `backend/src/auth/dto/reset-password.dto.ts`
  - `backend/src/auth/dto/verify-email.dto.ts`
  - `backend/src/auth/dto/change-password.dto.ts`
  - `backend/src/users/dto/update-preferences.dto.ts`
  - `backend/src/auth/phase2-auth.spec.ts`
  - `backend/test/phase2-auth-qa.integration.ts`
- **Backend Dimodifikasi:**
  - `backend/.env.example`
  - `backend/src/auth/auth.module.ts`
  - `backend/src/auth/auth.service.ts`
  - `backend/src/auth/auth.controller.ts`
  - `backend/src/auth/security/access-token.guard.ts`
  - `backend/src/users/users.service.ts`
  - `backend/src/users/users.controller.ts`
- **Flutter Baru:**
  - `mobile/lib/features/auth/data/models/session_info.dart`
  - `mobile/lib/features/auth/data/models/user_preferences.dart`
  - `mobile/lib/features/auth/presentation/screens/reset_password_screen.dart`
  - `mobile/lib/features/profile/presentation/screens/change_password_screen.dart`
  - `mobile/lib/features/profile/presentation/screens/active_sessions_screen.dart`
  - `mobile/test/features/auth/phase2_auth_flow_test.dart`
- **Flutter Dimodifikasi:**
  - `mobile/lib/app/router/app_router.dart`
  - `mobile/lib/features/auth/data/datasources/auth_remote_data_source.dart`
  - `mobile/lib/features/auth/data/repositories/auth_repository.dart`
  - `mobile/lib/features/auth/presentation/screens/forgot_password_screen.dart`
  - `mobile/lib/features/profile/presentation/screens/profile_screen.dart`
  - `mobile/lib/features/onboarding/presentation/screens/onboarding_screen.dart`
- **Dokumentasi:**
  - `docs/PHASE_2_AUTH_PROFILE_ONBOARDING_REPORT.md`

---

## 20. Targeted Manual UAT Evidence (Flutter Web + Backend Lokal)

Pengujian UAT dilakukan pada `http://127.0.0.1:54321` (Flutter Web, viewport desktop `1280x800`) dan `http://127.0.0.1:3000/api/v1` (`PAYMENT_PROVIDER=MOCK`, `SHIPPING_PROVIDER=MOCK`, `EMAIL_PROVIDER=MOCK`) menggunakan akun sintetis baru `uat.p2.1212@wardrobesense.test` (seluruh password dan token mentah disamarkan).

| Item UAT | Skenario | Hasil Aktual | Status |
|---|---|---|---|
| 1–2 | Register akun `CUSTOMER` & login | Akun terdaftar melalui `/auth/register`, role `CUSTOMER`, langsung diarahkan ke `#/onboarding`. | **PASS** |
| 3–5 | Selesaikan onboarding & pilih styles/colors/occasions + verifikasi DB | Memilih 4 styles, 6 colors, 5 occasions, displayName `"UAT Phase2 Curator"` -> mendarat di `#/home`; data tersimpan di PostgreSQL (`UserStylePreference`). | **PASS** |
| 6–7 | Logout, login kembali, & verifikasi preferences tetap tersimpan | Membuka `Profile -> Style Preferences` menampilkan seluruh pilihan sebelumnya ter-prefill. | **PASS** |
| 8–9 | Edit Profile & Edit Fashion Preferences | Display name diperbarui ke `"UAT Curator Edited"`, snackbar `"Profile updated successfully."`, preferences tetap konsisten. | **PASS** |
| 10–11 | Forgot Password & Reset Password dengan valid token | UI `ForgotPasswordScreen` menampilkan konfirmasi generik & CTA `Enter Reset Token`; eksekusi token reset dari fixture email MOCK diverifikasi melalui `phase2-auth-qa.integration.ts` pada DB terisolasi `wardrobe_sense_phase2_qa_test`. | **PASS** |
| 12 | Email Verification & Resend Verification | UI `ProfileScreen` memicu `POST /auth/resend-verification` (snackbar terkirim + dialog `Verify Email`); konsumsi token tunggal diverifikasi melalui fixture MOCK pada `wardrobe_sense_phase2_qa_test`. | **PASS** |
| 13–15 | Change Password, login password baru, & penolakan password lama | Password diperbarui di `ChangePasswordScreen`; login password lama ditolak `401 Invalid email or password.`; login password baru berhasil ke `#/home`. | **PASS** |
| 16–19 | Active Sessions, Revoke Individual, Revoke Other Sessions, & penolakan token | `ActiveSessionsScreen` menampilkan badge `CURRENT`; pengujian API multi-sesi pada `uat.p2.1212@wardrobesense.test` membuktikan `DELETE /auth/sessions/:sessionId` (`200` -> token sesi target `401`) dan `DELETE /auth/sessions` (`revokedCount: 2` -> kedua sesi lain `401`, sesi aktif tetap `200`). | **PASS** |
| 20 | Existing customer akses katalog & checkout | Navigasi ke `#/shop` memuat 8 curated pieces & 12 collection pieces tanpa error; alur checkout/commerce terverifikasi oleh regresi terarah. | **PASS** |

**Bukti Screenshot Browser UAT:** `final_step_63.png` (origin terverifikasi host: `http://127.0.0.1:54321`, `blocked_origins: none`).

**Temuan Minor UI (Belum Diubah Sesuai Batasan Redesign):**
1. **Low:** Pada muat awal browser jika terdapat token lama yang sudah kedaluwarsa (`GET /auth/me` -> `401`), redirect `#/splash` baru kembali ke `#/auth/login` setelah *Sign Out* manual. *Proposed fix:* perketat fallback `_initialize()` di `AuthController` agar langsung memanggil `clearSession()` dan set `AuthState.unauthenticated()`.
2. **Cosmetic:** Snackbar setelah menyimpan Style Preferences menampilkan `"Style Preferences save"` (kurang huruf `d`). *Proposed fix:* perbarui teks ke `"Style Preferences saved"`.

---

## 21. Final Test Matrix (`P2-TC01`–`P2-TC30`)

| ID | Test Scenario | Expected Result | Actual Result | Evidence | Status |
|---|---|---|---|---|---|
| P2-TC01 | `MockEmailDeliveryService` dev vs production | Simpan pesan di dev, sembunyikan di `production` | `devMock=1`, `prodMock=0` | Automated Unit (`phase2-auth.spec.ts`) | **PASS** |
| P2-TC02 | `EmailDeliveryRegistry` default `MOCK` & opsi `SMTP` | Memilih adapter sesuai `EMAIL_PROVIDER` | `MOCK` & `SMTP` terpilih akurat | Automated Unit (`phase2-auth.spec.ts`) | **PASS** |
| P2-TC03 | `AuthRateLimiterService` sliding-window limit | Mengembalikan `429` saat melebihi ambang & reset bekerja | `HttpException` 429 dilempar | Automated Unit (`phase2-auth.spec.ts`) | **PASS** |
| P2-TC04 | `forgotPassword` untuk email tidak terdaftar | Generic 200 tanpa mengirim email | Generic message, 0 email terkirim | Automated Unit + Manual UAT | **PASS** |
| P2-TC05 | `forgotPassword` simpan SHA-256 `tokenHash` | `tokenHash` SHA-256 di DB, raw token tidak di-log | `hash(rawToken) === tokenHash` | Automated Unit + Isolated PostgreSQL QA | **PASS** |
| P2-TC06 | `resetPassword` tolak token kedaluwarsa/terpakai | `400 BadRequestException` | Ditolak sesuai ekspektasi | Automated Unit + Isolated PostgreSQL QA | **PASS** |
| P2-TC07 | `verifyEmail` konsumsi tunggal & tolak pemakaian ulang | `emailVerifiedAt` terisi, pemakaian ulang `400` | `emailVerifiedAt` persisten, reuse `400` | Automated Unit + Isolated PostgreSQL QA | **PASS** |
| P2-TC08 | `changePassword` tolak password lama yang salah | `401 UnauthorizedException` | Ditolak `401` | Automated Unit (`phase2-auth.spec.ts`) | **PASS** |
| P2-TC09 | `revokeSession` proteksi kepemilikan lintas user | `404 NotFoundException` | Ditolak `404` | Automated Unit + Isolated PostgreSQL QA | **PASS** |
| P2-TC10 | `AccessTokenGuard` tolak token sebelum `passwordChangedAt` | `401 UnauthorizedException` | Token lama ditolak `401` | Automated Unit + Isolated PostgreSQL QA | **PASS** |
| P2-TC11 | `RolesGuard` tolak `CUSTOMER` pada route `@Roles('ADMIN')` | `403 ForbiddenException` | Ditolak `403` | Automated Unit (`phase2-auth.spec.ts`) | **PASS** |
| P2-TC12 | `UsersService.updatePreferences` deduplikasi & upsert | Styles, colors, occasions ter-deduplikasi | Deduplikasi & upsert akurat | Automated Unit (`phase2-auth.spec.ts`) | **PASS** |
| P2-TC13 | Concurrent `resetPassword` race test di PostgreSQL nyata | Tepat 1 sukses, 1 gagal | `succeeded=1, rejected=1` | Isolated PostgreSQL QA (`wardrobe_sense_phase2_qa_test`) | **PASS** |
| P2-TC14 | Old access & refresh token pasca `resetPassword` | Keduanya ditolak | `AccessTokenGuard` & `refresh()` gagal | Isolated PostgreSQL QA (`wardrobe_sense_phase2_qa_test`) | **PASS** |
| P2-TC15 | Login ulang di detik yang sama pasca `resetPassword` | Login baru tetap diizinkan | `aliceLogin2` diterima `AccessTokenGuard` | Isolated PostgreSQL QA (`wardrobe_sense_phase2_qa_test`) | **PASS** |
| P2-TC16 | Backward compatibility akun lama (`emailVerifiedAt=null`) | Tetap bisa login tanpa dipaksa verifikasi | Login & `/auth/me` berhasil | Isolated PostgreSQL QA + Regresi | **PASS** |
| P2-TC17 | `changePassword` cabut semua sesi lama & terbitkan sesi baru | Sesi lama `401`, sesi baru `200` | Terverifikasi pada PostgreSQL nyata | Isolated PostgreSQL QA + Manual UAT | **PASS** |
| P2-TC18 | Role manipulation via DB menggugurkan JWT role lama | Token dengan stale role ditolak | `verifyAccessTokenWithGuard` ditolak | Isolated PostgreSQL QA (`wardrobe_sense_phase2_qa_test`) | **PASS** |
| P2-TC19 | Role injection pada `POST /auth/register` (`role: ADMIN`) | Ditolak `ValidationPipe` (`400`) | HTTP `400` | Live API Verification (`127.0.0.1:3000`) | **PASS** |
| P2-TC20 | Role injection pada `PATCH /users/me/profile` (`role: ADMIN`) | Ditolak `ValidationPipe` (`400`) | HTTP `400` | Live API Verification (`127.0.0.1:3000`) | **PASS** |
| P2-TC21 | Revokasi sesi individual (`DELETE /auth/sessions/:id`) | Sesi target `401`, sesi lain tetap `200` | `REVOKE_ONE=200`, target `401` | Live API Verification (`uat.p2.1212`) | **PASS** |
| P2-TC22 | Revokasi semua sesi lain (`DELETE /auth/sessions`) | Seluruh sesi lain `401`, current `200` | `revokedCount=2`, `200 401 401` | Live API Verification (`uat.p2.1212`) | **PASS** |
| P2-TC23 | Persistensi `UserStylePreference` di PostgreSQL utama | Styles, colors, occasions tersimpan | Query PostgreSQL cocok 100% | Main DB Read-Only Query (`uat.p2.1212`) | **PASS** |
| P2-TC24 | Integrasi `RecommendationsService`, `CatalogService`, `StylistChatService` | Membaca `UserStylePreference` | Terkonfirmasi membaca `userStylePreference` | Code & Regresi Suite (`25/25`) | **PASS** |
| P2-TC25 | Otorisasi `ShipmentsController` (`ADMIN`, `FULFILLMENT_MANAGER`) | Dilindungi `AccessTokenGuard` + `RolesGuard` | Decorator & guard aktif | Code Check + `shipping-e6.spec.ts` | **PASS** |
| P2-TC26 | Pengiriman email `SMTP` / Mailpit nyata | Mengirim via SMTP lokal | Adapter tersedia, belum diuji ke Mailpit | `smtp-email-delivery.service.ts` | **NOT VERIFIED** |
| P2-TC27 | `ForgotPasswordScreen` memanggil `forgotPassword` | Menampilkan `"Check your inbox"` & CTA token | Lulus widget test & browser UAT | Automated Widget + Manual Web UAT | **PASS** |
| P2-TC28 | `ResetPasswordScreen` validasi & submit reset | Memanggil `resetPassword` & tampil sukses | Lulus widget test (`phase2_auth_flow_test.dart`) | Automated Widget (`phase2_auth_flow_test.dart`) | **PASS** |
| P2-TC29 | `ActiveSessionsScreen` tampilkan & cabut sesi lain | Badge `CURRENT` & `revokeOtherSessions` | Lulus widget test & browser UAT | Automated Widget + Manual Web UAT | **PASS** |
| P2-TC30 | `ChangePasswordScreen` & urutan atomik `OnboardingScreen` | `updatePreferences` sebelum `completeOnboarding` | Lulus widget test (`P2-TC30`, `P2-TC30b`) & browser UAT | Automated Widget + Manual Web UAT | **PASS** |

---

## 22. Email Delivery Verification Status

- **`EMAIL_PROVIDER=MOCK`:** **IMPLEMENTED & VERIFIED** (unit test, isolated PostgreSQL QA, dan alur resend/forgot password UAT).
- **`EMAIL_PROVIDER=SMTP` (Mailpit lokal):** **IMPLEMENTED BUT NOT VERIFIED** (belum diuji terhadap server Mailpit/SMTP nyata karena Mailpit tidak diaktifkan pada tahap UAT ini).
- **Catatan Production Readiness:** Sistem saat ini **belum production-ready untuk pengiriman email eksternal** karena masih menggunakan mode `MOCK` secara default.

---

## 23. Preference Persistence Evidence

Query PostgreSQL pada akun UAT `uat.p2.1212@wardrobesense.test`:
- `role`: `CUSTOMER`
- `displayName`: `"UAT Curator Edited"`
- `onboardingCompletedAt`: `"2026-12-12T00:29:52.613Z"`
- `passwordChangedAt`: `"2026-12-12T00:30:54.622Z"`
- `preferredStyles`: `{MINIMAL,CASUAL,SMART_CASUAL,WORKWEAR}`
- `preferredColors`: `["Noir Void","Chalk White","Charcoal","Midnight Navy","Military Olive","Merlot Wine"]`
- `occasions`: `{DAILY,WORK,CASUAL,DINNER,TRAVEL}`

`RecommendationsService`, `CatalogService`, dan `StylistChatService` terverifikasi membaca tabel `UserStylePreference`.

---

## 24. Session Revocation Evidence

Pengujian live API terhadap 4 sesi aktif `uat.p2.1212@wardrobesense.test`:
- `SESSIONS_COUNT_BEFORE: 4`
- `DELETE /auth/sessions/:id` -> `200 OK`; pemeriksaan `/auth/me` pada sesi yang dicabut menghasilkan `401 Unauthorized`.
- `DELETE /auth/sessions` -> `200 OK` (`{"revokedCount":2}`); kedua sesi lain mengembalikan `401 Unauthorized`, sedangkan sesi aktif tetap `200 OK`.

---

## 25. Admin CMS Authorization Readiness

- `AccessTokenGuard` menyinkronkan `role` langsung dari database dan memblokir token yang terbit sebelum `passwordChangedAt`.
- `RolesGuard` + `@Roles(...)` aktif pada `ShipmentsController` (`ADMIN`, `FULFILLMENT_MANAGER`).
- `ValidationPipe` (`whitelist: true`, `forbidNonWhitelisted: true`) menolak field `role` pada `POST /auth/register` (`400`) dan `PATCH /users/me/profile` (`400`).
- Fondasi RBAC backend siap untuk pengembangan Admin CMS (Phase 13) di masa mendatang.

---

## 26. Commerce Regression Results

- **Targeted Jest Regression (`src/cart/`, `src/checkout/`, `src/orders/`, `src/payments/`, `src/auth/`, `src/users/`):** **25/25 suites passed, 144/144 tests passed** (termasuk `AccessTokenGuard`, `CartService`, `CheckoutService`, `OrdersService`, `PaymentsService`, `ShippingQuoteService`).
- **Full Backend Jest Suite:** **41/41 suites passed, 212/212 tests passed**.
- **Full Flutter Suite:** **164/164 tests passed**, `flutter analyze --no-pub`: **0 issues**, `flutter build web --no-pub`: **PASS**.
- **Historical Evidence (Phase E7, tidak diulang karena payment/shipping logic tidak berubah):** PostgreSQL Payment QA `12/12`, PostgreSQL Shipping QA `3/3`, Concurrency Stress `80/80`.

---

## 27. Updated Phase 0–14 Progress

| Phase | Nama Phase | Estimasi Sebelumnya | Estimasi Terbaru | Catatan |
|---|---|---|---|---|
| 0–1 | Architecture & Foundation | 95% | **95%** | Stabil, 7/7 migrations |
| 2 | Auth, Profile & Onboarding | 68% | **95%** | Forgot/Reset Password, Email Verification, Change Password, Active Sessions, Preferences & RBAC Guard selesai |
| 3–6 | Wardrobe, Recs, AI, Catalog | 80–90% | **85–90%** | Catalog/Recs/AI membaca `UserStylePreference` |
| 7–8 | Cart, Checkout, Payments & Logistics | 90% | **90%** | Closed for demo scope, regresi lulus |
| 11 | Testing & Verification | 92% | **94%** | 212 backend + 164 Flutter + Real DB QA + Web UAT |
| **Overall** | **Wardrobe Sense** | **~79%** | **~82%** | Phase 13–14 tetap deferred |

---

## 28. Keputusan Penutupan Phase 2

**Status:** **CONDITIONAL GO**

Phase 2 dinyatakan **layak ditutup** untuk lingkup proyek akhir Pemrograman Mobile dan siap untuk di-review sebelum commit/push ke `feature/wardrobe-redesign`, dengan catatan transparan bahwa pengiriman email masih berjalan pada mode `EMAIL_PROVIDER=MOCK` (adapter `SMTP`/Mailpit belum diverifikasi secara langsung) serta upload foto profil (`avatarObjectKey`) berada di luar scope perubahan saat ini.

---

## 29. Final Minor Fix & Verification (Pre-Commit)

### A. Root Cause
1. **Perilaku Stale Cached Session saat Startup Web:**
   - Pada startup aplikasi, `AuthController._initialize()` tetap berada pada `AuthState.initial()` (`#/splash`) hingga validasi token selesai (`getCurrentUser()`). Saat browser masih menyimpan token sesi lama dengan `accessToken` yang sudah kedaluwarsa (`>15 menit`), permintaan awal `GET /auth/me` menghasilkan `401 Unauthorized` (tercatat di console browser), lalu `AuthInterceptor.onError()` menukar `refreshToken` yang masih valid melalui `POST /auth/refresh` dan mengulang `GET /auth/me` (`200 OK`), sehingga pengguna yang memiliki `refreshToken` valid otomatis masuk ke `#/home`.
   - Celah kecil ditemukan pada `AuthInterceptor` saat `refreshToken == null`: `_onSessionExpired()` dipanggil tanpa `await _tokenStorage.clearSession()`, serta endpoint publik baru Phase 2 (`/auth/forgot-password`, `/auth/reset-password`, `/auth/verify-email`) belum terdaftar di `_publicPaths`.
2. **Minor UI Typo Snackbar:**
   - `OnboardingScreen` menggabungkan `'${l10n.stylePreferencesTitle} ${l10n.save.toLowerCase()}'` sehingga menghasilkan teks `"Style Preferences save"`.

### B. Modified Files (Minor Fix)
- `mobile/lib/core/network/auth_interceptor.dart` — menambahkan `/auth/forgot-password`, `/auth/reset-password`, `/auth/verify-email` ke `_publicPaths` & `onError` skip list, serta memanggil `await _tokenStorage.clearSession()` ketika `refreshToken == null`.
- `mobile/lib/features/onboarding/presentation/screens/onboarding_screen.dart` — mengubah teks snackbar menjadi `'Style preferences saved successfully'`.
- `mobile/test/features/auth/phase2_auth_flow_test.dart` — menambahkan `P2-TC31` (validasi pembersihan session tidak valid saat startup) dan `P2-TC32` (refresh token valid saat `accessToken` kedaluwarsa).

### C. Fix Verification & Regression Results
- **Flutter Analyzer (`flutter analyze --no-pub`):** **0 issues**
- **Flutter Tests (`flutter test --no-pub`):** **166/166 tests passed** (termasuk `P2-TC31` dan `P2-TC32`)
- **Flutter Web Build (`flutter build web --no-pub --dart-define=API_BASE_URL=http://127.0.0.1:3000/api/v1`):** **PASS (`build/web`, 55.7s)**
- **Backend Baseline (tidak ada perubahan backend pada minor fix ini):** **41/41 suites passed, 212/212 tests passed**, `oxlint` **0 errors** (12 pre-existing warnings), Prisma **7/7 migrations up to date**.

### D. Remaining Limitations & Final Status
- **Remaining Limitations:** `EMAIL_PROVIDER=MOCK` aktif; `SMTP`/Mailpit dan external email delivery tetap ditunda (*IMPLEMENTED BUT NOT VERIFIED*); upload foto profil (`avatarObjectKey`) ditunda; 47 file generated Freezed/Drift dengan perubahan CRLF historis pada working tree tetap dibiarkan tidak disentuh.
- **Final Status:** **CONDITIONAL GO** — siap untuk review, commit, dan push oleh pengguna.
