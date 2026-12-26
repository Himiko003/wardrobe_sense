# Panduan Deploy Wardrobe Sense (Hybrid Cloud)

Arsitektur & framework proyek **tidak berubah sama sekali**:
- **Backend (`backend/`)**: NestJS + Fastify + Prisma 7 → **Render / Railway / Cloud Run** (pakai `backend/Dockerfile`)
- **Database PostgreSQL**: **Neon** / **Supabase** / **Railway Postgres**
- **Cache Redis**: **Upstash Redis** / **Railway Redis**
- **Flutter Web (`mobile/`) & Admin CMS (`admin/`)**: **Firebase Hosting** (multi-site, gratis HTTPS)
- **Android APK**: Build `--dart-define=APP_ENV=production --dart-define=API_BASE_URL=https://<domain-backend>/api/v1`

> Docker Desktop di laptop **tidak perlu menyala** saat aplikasi sudah online.

---

## 1. Siapkan PostgreSQL Cloud (Neon / Supabase)
1. Buat project PostgreSQL baru di [Neon](https://neon.tech) atau [Supabase](https://supabase.com).
2. Salin connection string **`DATABASE_URL`** (format `postgresql://user:pass@host/db?sslmode=require`).
3. *(Opsional — pindahkan data lokal sekarang, termasuk 32 produk, akun `user1`/`admin`, review, voucher):*
   Dari komputer lokal, restore backup `backups\20261226_local_backup\wardrobe_sense_local_20261226.dump`:
   ```powershell
   pg_restore --no-owner --no-privileges -d "<DATABASE_URL_CLOUD>" "C:\Tugas\Semester 7\Pemograman Mobile\praktikum\new_ui_projek_akhir\backups\20261226_local_backup\wardrobe_sense_local_20261226.dump"
   ```
   *(Jika `pg_restore` belum ada di PATH Windows, jalankan lewat container Postgres lokal:)*
   ```powershell
   cmd /c "docker exec -i wardrobe-sense-postgres pg_restore --no-owner --no-privileges -d `"<DATABASE_URL_CLOUD>`" < `"C:\Tugas\Semester 7\Pemograman Mobile\praktikum\new_ui_projek_akhir\backups\20261226_local_backup\wardrobe_sense_local_20261226.dump`""
   ```
   *(Jika tidak restore dump, migration akan otomatis berjalan saat container backend start: `npx prisma migrate deploy`, lalu jalankan seed jika perlu).*

---

## 2. Siapkan Redis Cloud (Upstash)
1. Buat database Redis gratis di [Upstash](https://upstash.com).
2. Salin connection string **`REDIS_URL`** (gunakan TLS `rediss://...`).

---

## 3. Deploy Backend NestJS (Render / Railway)
1. Hubungkan repo GitHub (`Himiko003/wardrobe_sense` branch `main`, atau `Chrizzy-Slatt/wardrobe_sense` branch `feature/wardrobe-redesign`).
2. Set **Root Directory** = `backend`, **Environment** = `Docker` (otomatis memakai `backend/Dockerfile`).
3. Isi Environment Variables (jangan commit `.env` ke Git!):
   - `APP_ENV=production`
   - `PORT=3000` *(atau biarkan platform mengatur)*
   - `DATABASE_URL=<dari Neon/Supabase>`
   - `REDIS_URL=<dari Upstash>`
   - `STORAGE_BASE_URL=https://<domain-backend-kamu>` *(tanpa `/` di akhir)*
   - `AUTH_ACCESS_TOKEN_SECRET=<random string panjang minimal 32 karakter>`
   - `AUTH_ACCESS_TOKEN_TTL_SECONDS=900`
   - `AUTH_REFRESH_TOKEN_TTL_DAYS=30`
   - `AUTH_TOKEN_ISSUER=wardrobe-sense-api`
   - `AUTH_TOKEN_AUDIENCE=wardrobe-sense-mobile`
   - `GEMINI_API_KEY=<API key Gemini kamu>`
   - `GEMINI_MODEL=gemini-3.5-flash-lite`
   - `GEMINI_TIMEOUT_MS=15000`
   - `PAYMENT_PROVIDER=MOCK` *(atau `XENDIT` dengan `XENDIT_MODE=test` + key `xnd_development_...`)*
   - `SHIPPING_PROVIDER=MOCK`
   - `EMAIL_PROVIDER=MOCK`
4. Setelah deploy selesai, uji health check:
   `https://<domain-backend-kamu>/api/v1/health/ready`

> **Catatan Storage Upload:** Container free-tier memiliki disk sementara (*ephemeral*), sehingga foto yang di-upload ke `/uploads/` dapat terhapus saat container di-redeploy/restart. Gambar katalog berbasis URL Unsplash tetap aman 100%. Untuk persistensi foto upload jangka panjang di production, sambungkan `StorageService` ke Supabase Storage / Cloudflare R2 / Firebase Storage.

---

## 4. Deploy Flutter Web & Admin CMS ke Firebase Hosting
1. Pastikan Firebase CLI terpasang & login:
   ```powershell
   npm install -g firebase-tools
   firebase login
   ```
2. Buat project Firebase dan 2 Hosting site (`app` & `admin`) di Firebase Console, lalu salin `.firebaserc.example` menjadi `.firebaserc` dan isi Project ID + Site ID.
3. Build **Admin CMS** dengan URL backend cloud:
   ```powershell
   cd "wardrobe_sense\admin"
   $env:VITE_API_BASE_URL="https://<domain-backend-kamu>/api/v1"
   npm run build
   ```
4. Build **Flutter Web** dengan URL backend cloud (`APP_ENV=production` mematikan *auto-discovery* LAN lokal):
   ```powershell
   cd "..\mobile"
   flutter build web --release --dart-define=APP_ENV=production --dart-define=API_BASE_URL=https://<domain-backend-kamu>/api/v1
   ```
5. Deploy keduanya ke Firebase Hosting dari root `wardrobe_sense`:
   ```powershell
   cd ..
   firebase deploy --only hosting
   ```

---

## 5. Build APK Android (Terhubung ke Backend Online)
Setelah backend online HTTPS, HP tidak perlu satu Wi-Fi dengan laptop (`APP_ENV=production` memastikan APK selalu memakai URL cloud dan tidak mencari IP LAN lokal):
```powershell
cd "wardrobe_sense\mobile"
flutter build apk --release --dart-define=APP_ENV=production --dart-define=API_BASE_URL=https://<domain-backend-kamu>/api/v1
```
Output: `mobile\build\app\outputs\flutter-apk\app-release.apk`
