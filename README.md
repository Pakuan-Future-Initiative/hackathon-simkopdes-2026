<div align="center">

<img width="100%" src="https://raw.githubusercontent.com/Pakuan-Future-Initiative/.github/main/assets/Banner.jpg"/>
</div>

<br>

# Karya by Simkopdes

Aplikasi Flutter untuk koperasi desa membuat aset desain siap pakai (poster,
label produk, sertifikat, dsb.) dari template resmi Kemenkop — isi data
koperasi/anggota/produk otomatis ter-lookup, lalu export jadi PNG/JPG/PDF
langsung dari HP.

- **Demo aplikasi**: <https://karya-by-simkopdes.my.canva.site/>
- **Download APK**: <https://drive.google.com/drive/folders/1KAxahSTMcrbD2YJoZNZMWkMkayyhjzod?usp=sharing>

## Fitur Utama

- **Template siap pakai** (Poster, dsb.) berbasis SVG/JSON — isi form,
  preview inline di kanvas, export PNG/JPG/PDF.
- **Database Tag terpusat** (`assets/data/databasetag.json`): satu sumber
  data koperasi/anggota/produk yang dipakai untuk lookup profil pengguna
  *dan* auto-fill form. Kotak isian yang kode_tag-nya cocok otomatis
  terisi/jadi dropdown (kalau datanya banyak pilihan, mis. daftar anggota)
  atau ikut berubah otomatis (field turunan, mis. Harga Produk mengikuti
  Produk yang dipilih); kode_tag yang tidak dikenal tetap jadi isian bebas.
- **Custom Template Builder**: susun sendiri kanvas (teks, gambar, shape),
  petakan tiap kotak ke kode_tag Database Tag di atas, simpan jadi template
  baru yang muncul di katalog.
- **Blasting (bulk export)**: untuk field dropdown (mis. Produk/Anggota),
  centang beberapa value sekaligus lalu generate banyak file dalam satu kali
  proses — satu file per value yang dicentang.
- **Export & share lokal**: semua file hasil generate tersimpan di
  penyimpanan HP dan bisa langsung dibagikan lewat share sheet OS.

## Arsitektur Saat Ini

Aplikasi ini **berjalan 100% lokal di perangkat**, tanpa backend/server:

```text
Flutter App (UI + logika form)
    ↓
assets/data/databasetag.json   ← sumber data koperasi/anggota/produk (dibundel di app)
    ↓
SQLite lokal (sqflite)         ← desain hasil Custom Template Builder tersimpan di HP
    ↓
File system HP                 ← hasil export (PNG/JPG/PDF) + share via OS
```

- **`assets/data/databasetag.json`** — registry tag terpusat: `schema`
  (definisi tiap kode_tag: label, tipe input, dari mana asalnya) + `data`
  (nilainya) + `selected_values` (default dropdown). Dibaca oleh
  `DatabaseTagRepository`
  (`lib/features/studio_simkopdes/databasetag/`) dan dipakai lintas fitur:
  halaman Profil, form generate template, dan pemetaan metadata di Custom
  Template Builder.
- **`sqflite`** — menyimpan desain hasil Custom Template Builder (tabel
  `designs`) langsung di database lokal perangkat, tidak perlu koneksi
  internet.
- **Export lokal** — kanvas di-capture jadi gambar, dikonversi ke
  PNG/JPG/PDF (`image`, `pdf`, `printing`), disimpan ke folder aplikasi di
  HP, lalu dibagikan lewat `share_plus`.

## Rencana ke Depan: PostgreSQL + MinIO

Repo ini **sudah menyiapkan pondasi** `docker-compose.yml` + `database/`
untuk PostgreSQL dan MinIO, tapi **belum dipakai oleh aplikasi saat ini** —
`assets/data/databasetag.json` masih berupa file statis yang dibundel
langsung ke APK.

Rencananya, setelah ada backend API:

- **PostgreSQL** (atau database tabular lain) — menggantikan `data`/`schema`
  di `databasetag.json` sebagai sumber data koperasi/anggota/produk yang
  sesungguhnya (bisa diperbarui admin, bukan hardcoded di aset app).
- **MinIO** (object storage) — menyimpan file SVG/thumbnail template desain
  (saat ini di `assets/templates/`), supaya template baru bisa ditambahkan
  dari server tanpa perlu rilis ulang APK.
- `DatabaseTagRepository` dan `TemplateAssetLoader` di sisi Flutter dirancang
  supaya penggantian sumber data ini nanti tidak mengubah kode pemanggilnya
  (lihat komentar di kedua file tersebut) — jadi migrasinya cukup mengganti
  isi service, bukan menulis ulang fitur.

Kalau mau coba pondasi infrastrukturnya (opsional, tidak diperlukan untuk
menjalankan aplikasi Flutter-nya):

```bash
cp .env.example .env
docker compose up -d
docker ps   # pastikan simkopdes_postgres & simkopdes_minio "Up"
```

MinIO console: <http://localhost:9001> (login dari `.env`). PostgreSQL:
`docker exec -it simkopdes_postgres psql -U simkopdes -d simkopdes_db`.
Hentikan dengan `docker compose down` (`-v` untuk reset total datanya).

## Panduan Instalasi & Menjalankan Aplikasi

**Prasyarat**: [Flutter SDK](https://docs.flutter.dev/get-started/install)
(channel stable, lihat `environment.sdk` di `pubspec.yaml` untuk versi Dart
minimum), Android Studio/Xcode untuk emulator, atau HP fisik dengan USB
debugging aktif.

1. **Ambil dependency:**

   ```bash
   flutter pub get
   ```

2. **Jalankan di device/emulator yang terhubung:**

   ```bash
   flutter run
   ```

   Tidak perlu `.env`, Docker, atau koneksi internet — semua data sudah
   dibundel di `assets/`.

3. **Jalankan test:**

   ```bash
   flutter test
   ```

4. **Cek kualitas kode:**

   ```bash
   flutter analyze
   ```

## Build APK Release (Ukuran Kecil)

`flutter build apk --release` tanpa flag tambahan menghasilkan **APK
universal** berisi 3 salinan Flutter engine + kode Dart sekaligus
(arm64-v8a, armeabi-v7a, x86_64) — padahal satu HP cuma pernah pakai satu
arsitektur. `android/app/build.gradle.kts` sudah mengaktifkan R8
(`isMinifyEnabled`/`isShrinkResources`) supaya kode & resource yang tidak
terpakai otomatis dibuang, tapi untuk APK sekecil mungkin pilih salah satu:

**Untuk distribusi langsung (share APK, sideload) — 1 file, jauh lebih kecil:**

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

## Struktur Kode Penting

```text
lib/features/
├── home/                        # Beranda
├── profile/                     # Halaman Profil (baca dari Database Tag)
└── studio_simkopdes/
    ├── databasetag/              # Model + repository Database Tag terpusat
    ├── widgets/tag_aware_form_*  # Widget form yang sadar kode_tag (auto-fill/dropdown/derived)
    ├── widgets/blast_*           # Alur "Blasting" (bulk export per-value dropdown)
    ├── pages/template_*          # Katalog & preview template SVG bawaan
    ├── pages/*_template_builder* # Custom Template Builder (kanvas bebas)
    └── services/local_*          # Export/share file lokal ke HP

assets/
├── data/databasetag.json        # Sumber data terpusat (lihat bagian Arsitektur)
├── templates/                   # Template SVG/JSON bawaan + thumbnail
└── shapes/                      # Shape yang bisa dipakai di Custom Template Builder
```

---

Dokumentasi bawaan proyek Flutter: [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter) ·
[Write your first Flutter app](https://docs.flutter.dev/get-started/codelab) ·
[Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)
