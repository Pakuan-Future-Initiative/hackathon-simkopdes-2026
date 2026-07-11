# Simkopdes — Template Simkopdes

Aplikasi Flutter untuk Simkopdes (Sistem Informasi Koperasi Desa).

Repo ini berisi aplikasi Flutter **dan** pondasi infrastruktur lokal (database
server + object storage) yang akan digunakan aplikasi tersebut agar bisa
berjalan secara realistis, terhubung ke data koperasi, datamart, dan asset
template desain.

## Arsitektur Singkat

```text
Flutter App
    ↓
Backend API (nanti)
    ↓
PostgreSQL + MinIO
```

- **PostgreSQL** — menyimpan metadata template, data koperasi, dan datamart
  server (tabel `koperasi_profile`, `koperasi_variables`, `design_templates`).
- **MinIO** — object storage lokal untuk file SVG, JSON manifest, thumbnail,
  dan asset template desain lainnya.
- **Flutter** — nantinya menyimpan cache/datamart lokal di perangkat
  menggunakan SQLite/Drift, yang disinkronkan dari backend API (belum
  diimplementasikan pada tahap ini).

> Catatan: Backend API belum dibuat pada tahap ini. Fokus tahap ini hanya
> menyiapkan wadah infrastruktur (PostgreSQL + MinIO) beserta dokumentasinya.

## Struktur Infrastruktur

```text
/
├── docker-compose.yml
├── .env.example
├── database/
│   ├── init.sql        # skema tabel awal
│   └── seed.sql         # dummy data demo
└── storage/
    └── seed/
        └── templates/    # wadah asset template (belum berisi asset asli)
```

## Menjalankan Infrastruktur

Jalankan seluruh perintah berikut dari root folder repo ini (folder yang
sama dengan `pubspec.yaml` dan `docker-compose.yml`).

1. Salin file environment contoh:

   ```bash
   cp .env.example .env
   ```

2. Jalankan container:

   ```bash
   docker compose up -d
   ```

3. Cek container yang berjalan:

   ```bash
   docker ps
   ```

   Pastikan `simkopdes_postgres` dan `simkopdes_minio` berstatus `Up`.

## Mengakses MinIO Console

Buka di browser:

```text
http://localhost:9001
```

Login dengan credential demo (dari `.env`):

```text
username: simkopdes
password: simkopdes123
```

## Mengakses PostgreSQL

Masuk ke database via `psql` di dalam container:

```bash
docker exec -it simkopdes_postgres psql -U simkopdes -d simkopdes_db
```

Query test untuk memastikan data seed sudah masuk:

```sql
SELECT * FROM koperasi_profile;
SELECT * FROM koperasi_variables;
SELECT * FROM design_templates;
```

## Menghentikan Container

```bash
docker compose down
```

Data tetap tersimpan karena PostgreSQL dan MinIO menggunakan Docker volume
(`postgres_data` dan `minio_data`).

Jika ingin **reset total** database dan MinIO (menghapus seluruh data dan
volume):

```bash
docker compose down -v
```

## Build APK Release (Ukuran Kecil)

`flutter build apk --release` tanpa flag tambahan menghasilkan **APK
universal** (~55MB) berisi 3 salinan Flutter engine + kode Dart sekaligus
(arm64-v8a, armeabi-v7a, x86_64) — padahal satu HP cuma pernah pakai satu
arsitektur. `android/app/build.gradle.kts` **tidak bisa** memaksa ini jadi
default (Flutter Gradle plugin selalu override `ndk.abiFilters` di sana),
jadi selalu pakai salah satu cara berikut:

**Untuk distribusi langsung (share APK, sideload) — 1 file, ~20MB:**

```bash
flutter build apk --release --target-platform android-arm64
```

Cocok untuk hampir semua HP Android asli (2019 ke atas). Hasilnya tetap
bernama `build/app/outputs/flutter-apk/app-release.apk`.

**Kalau perlu dukung HP 32-bit lawas juga — 3 file terpisah:**

```bash
flutter build apk --release --split-per-abi
```

**Untuk rilis ke Google Play Store** (Play Store otomatis kirim APK sesuai
arsitektur HP user, jadi tidak perlu pilih manual):

```bash
flutter build appbundle --release
```

## Tentang Aplikasi Flutter

Bagian di bawah ini adalah dokumentasi bawaan proyek Flutter.

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
