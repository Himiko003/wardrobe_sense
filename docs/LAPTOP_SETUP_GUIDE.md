# PANDUAN SETUP LAPTOP — WARDROBE SENSE (WINDOWS)

Panduan ini disusun untuk menyiapkan environment pengembangan **Wardrobe Sense** di laptop Windows baru setelah melakukan perpindahan dari PC. Seluruh jalur folder menggunakan path relatif dari root repository agar fleksibel di lokasi mana pun.

---

## 1. Instalasi Software & Versi yang Diperlukan

Pastikan software berikut terinstal pada laptop Windows Anda:
1. **Git for Windows** (terbaru, `git --version`)
2. **Node.js LTS** (disarankan v20 LTS atau v22 LTS, disertai `npm`)
3. **Flutter SDK** (kompatibel dengan Dart `^3.x` / Flutter Web & Android, jalankan `flutter doctor` hingga bersih untuk Chrome/Web dan Android toolchain jika diperlukan)
4. **Docker Desktop for Windows** (dengan WSL 2 backend aktif untuk menjalankan `postgres:18.6-alpine` & `redis:8.10.2-alpine`)
5. **Android Studio + Android SDK / Emulator** *(opsional, jika ingin menjalankan/menguji di Android)*
6. **IDE / Editor** (VS Code atau Antigravity IDE)

---

## 2. Clone atau Pull Repository Kelompok

Jika belum ada clone di laptop:
```powershell
git clone https://github.com/Chrizzy-Slatt/wardrobe_sense.git
cd wardrobe_sense
```
Jika sudah ada clone dari repository kelompok:
```powershell
cd <folder-repo-anda>\wardrobe_sense
git fetch origin
```

---

## 3. Menggunakan Branch `feature/wardrobe-redesign`

```powershell
git checkout feature/wardrobe-redesign
git pull origin feature/wardrobe-redesign
```

---

## 4. Instalasi Dependencies Backend

```powershell
cd backend
npm install
cd ..
```

---

## 5. Instalasi Dependencies Flutter

```powershell
cd mobile
flutter pub get
```
Pastikan file web worker Drift sudah ada di `mobile\web\`:
- `mobile\web\drift_worker.js`
- `mobile\web\sqlite3.wasm`

Jika belum ada (misalnya saat setup manual dari nol), unduh versi yang cocok dengan `mobile\pubspec.lock` (`drift 2.35.0` dan `sqlite3 3.6.0`):
```powershell
Invoke-WebRequest -Uri "https://github.com/simolus3/drift/releases/download/drift-2.35.0/drift_worker.js" -OutFile "web\drift_worker.js"
Invoke-WebRequest -Uri "https://github.com/simolus3/sqlite3.dart/releases/download/sqlite3-3.6.0/sqlite3.wasm" -OutFile "web\sqlite3.wasm"
```
Lalu kembali ke root repo:
```powershell
cd ..
```

---

## 6. Menjalankan Docker Compose (PostgreSQL & Redis)

Pastikan Docker Desktop sedang berjalan, lalu jalankan dari root repository:
```powershell
docker compose -f infrastructure\docker\compose.yaml up -d
docker ps
```
Pastikan kedua container berstatus `healthy`:
- `wardrobe-sense-postgres` (`127.0.0.1:5433->5432`)
- `wardrobe-sense-redis` (`127.0.0.1:6379->6379`)

---

## 7. Konfigurasi `backend\.env` Secara Aman

1. Salin template `backend\.env.example` menjadi `backend\.env`:
   ```powershell
   Copy-Item backend\.env.example backend\.env
   ```
   *(Atau pindahkan file `backend\.env` asli dari PC ke laptop melalui media terenkripsi/password manager — jangan pernah commit file `.env` ke Git.)*
2. Pastikan nilai penting di `backend\.env` terisi sesuai kebutuhan lokal:
   - `PORT=3000`
   - `DATABASE_URL=postgresql://wardrobe:wardrobe_dev_password@localhost:5433/wardrobe_sense` *(sesuaikan password dengan `infrastructure/docker/compose.yaml`)*
   - `REDIS_URL=redis://localhost:6379`
   - `AUTH_ACCESS_TOKEN_SECRET=<isi-secret-panjang-yang-aman>`
   - `GEMINI_API_KEY=<isi-api-key-gemini>`
   - `PAYMENT_PROVIDER=MOCK` *(ubah ke `XENDIT` hanya saat pengujian Xendit Test Mode)*
   - `XENDIT_MODE=test`, `XENDIT_SECRET_KEY=xnd_development_...`, `XENDIT_CALLBACK_TOKEN=...`

*(Jangan lupa pindahkan juga folder `backend\uploads\wardrobe\` dari PC ke `backend\uploads\wardrobe\` di laptop jika ingin foto wardrobe user tetap tampil.)*

---

## 8. Restore Database PostgreSQL dari Backup

Jika Anda memindahkan file backup `.dump` dan `.sha256` dari PC (misalnya ke `..\wardrobe_sense_backups\`):

1. Verifikasi checksum SHA-256 terlebih dahulu:
   ```powershell
   Get-FileHash "..\wardrobe_sense_backups\wardrobe_sense_checkpoint_20261207_031949.dump" -Algorithm SHA256
   Get-Content "..\wardrobe_sense_backups\wardrobe_sense_checkpoint_20261207_031949.dump.sha256"
   ```
2. Salin file backup ke container dan restore ke database `wardrobe_sense`:
   ```powershell
   docker cp "..\wardrobe_sense_backups\wardrobe_sense_checkpoint_20261207_031949.dump" wardrobe-sense-postgres:/tmp/restore.dump
   docker exec wardrobe-sense-postgres pg_restore -U wardrobe -d wardrobe_sense --clean --if-exists --no-owner --no-acl /tmp/restore.dump
   docker exec wardrobe-sense-postgres rm -f /tmp/restore.dump
   ```
   *(Alternatif jika tidak membawa backup dan hanya butuh data awal seed: jalankan `npx prisma migrate deploy` lalu `npx prisma db seed` di folder `backend`.)*

---

## 9. Verifikasi Prisma Migration

```powershell
cd backend
npx prisma migrate status
```
Pastikan seluruh 6 migration terdeteksi `Database schema is up to date!`.

---

## 10. Generate Prisma Client

```powershell
npx prisma generate
```

---

## 11. Menjalankan Backend

Mode development (hot-reload):
```powershell
npm run start:dev
```
Atau mode build + production-like lokal:
```powershell
npm run build
node dist/main.js
```
Pastikan endpoint kesehatan merespons:
```powershell
Invoke-RestMethod http://127.0.0.1:3000/api/v1/health
```

---

## 12. Menjalankan Flutter Web (Dengan `/api/v1`)

> **PENTING:** Selalu sertakan path `/api/v1` pada `--dart-define=API_BASE_URL`.

Opsi A — Build statis + `http-server` (konsisten dengan QA Phase R1–R4):
```powershell
cd ..\mobile
flutter build web --dart-define=API_BASE_URL=http://127.0.0.1:3000/api/v1
cd build\web
npx --yes http-server -a 127.0.0.1 -p 54321 -c-1
```
Opsi B — Langsung via `flutter run` di Chrome:
```powershell
cd ..\mobile
flutter run -d chrome --web-port=54321 --dart-define=API_BASE_URL=http://127.0.0.1:3000/api/v1
```
Buka browser ke `http://127.0.0.1:54321`.

---

## 13. Menjalankan Android Emulator *(Opsional)*

Jika menguji di Android Emulator:
1. Jalankan emulator dari Android Studio / `flutter emulators --launch <id>`.
2. Pastikan `API_BASE_URL` mengarah ke host lokal dari emulator (`http://10.0.2.2:3000/api/v1`) atau aktifkan `adb reverse tcp:3000 tcp:3000` agar `http://127.0.0.1:3000/api/v1` dapat diakses:
   ```powershell
   flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api/v1
   ```

---

## 14. Verifikasi Konektivitas Aplikasi

1. Pastikan `http://127.0.0.1:3000/api/v1/health` mengembalikan `status: ok`.
2. Pastikan `http://127.0.0.1:54321/drift_worker.js` dan `http://127.0.0.1:54321/sqlite3.wasm` mengembalikan **HTTP 200** (dengan `Content-Type: application/wasm` untuk `.wasm`).
3. Login pada aplikasi web menggunakan akun uji dev lokal atau buat akun baru via menu Register, lalu verifikasi halaman Home, Wardrobe, Shop, Bag, dan Orders dapat mengambil data dari backend.

---

## 15. Menjalankan Automated Tests

**Flutter (clear proxy env vars bila ada proxy sistem di Windows):**
```powershell
cd mobile
$env:HTTP_PROXY=$null; $env:HTTPS_PROXY=$null; $env:http_proxy=$null; $env:https_proxy=$null; $env:NO_PROXY='127.0.0.1,localhost'; $env:no_proxy='127.0.0.1,localhost'
flutter analyze --no-pub
flutter test --no-pub
```
Target baseline: **0 analyzer issues**, **155/155 tests passed**.

**Backend:**
```powershell
cd ..\backend
npm run lint
npx tsc -p tsconfig.build.json --noEmit
npm run build
npm test
```
Target baseline: **0 lint/TS/build errors**, **161/161 tests passed**.

---

## 16. Troubleshooting Umum

- **`flutter test` gagal / menggantung di Windows karena proxy:** Bersihkan environment variable `HTTP_PROXY`, `HTTPS_PROXY`, `http_proxy`, `https_proxy` seperti contoh pada langkah 15.
- **Koneksi PostgreSQL ditolak di port `5432`:** Docker Compose memetakan Postgres ke port **`5433`** di localhost (`127.0.0.1:5433`). Pastikan `DATABASE_URL` menggunakan port `5433`.
- **Semua request API Flutter Web mengembalikan 404:** Pastikan `--dart-define=API_BASE_URL=http://127.0.0.1:3000/api/v1` menyertakan `/api/v1` di akhir URL.
- **`sqlite3.wasm` gagal dimuat saat dihosting di server custom:** Pastikan server mengirim header `Content-Type: application/wasm` untuk ekstensi `.wasm`.
- **Clear Bag / request API gagal setelah berpindah host:** Periksa `Profile -> System & Environment -> API Base URL` pada UI atau rebuild ulang Web dengan `--dart-define=API_BASE_URL=...`.
