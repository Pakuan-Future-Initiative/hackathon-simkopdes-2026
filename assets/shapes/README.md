# Folder Shape Custom

Taruh file `.svg` di folder ini untuk menambah pilihan shape baru di menu
**Shape** pada Custom Template Builder.

## Cara pakai

1. Copy file `.svg` (nama bebas, contoh: `bintang.svg`, `logo-koperasi.svg`)
   ke folder ini.
2. Jalankan ulang aplikasi (**full restart**, bukan hot reload — Flutter perlu
   membaca ulang daftar asset saat build).
3. Buka **Custom Template Builder** → tombol **Shape** → shape baru otomatis
   muncul di grid, memakai nama file sebagai label.
4. Tap shape untuk menambahkannya ke kanvas, lalu geser/drag & resize seperti
   shape bawaan lainnya.

## Catatan

- Hanya file berekstensi `.svg` yang terbaca.
- Nama file dipakai sebagai nama tampilan (underscore/dash otomatis diubah
  jadi spasi), jadi gunakan nama yang deskriptif, contoh: `icon_kopi.svg` →
  "Icon kopi".
- Ukuran awal shape di kanvas mengikuti rasio `viewBox`/`width`+`height` pada
  file SVG-nya kalau ada; kalau tidak ada, dianggap persegi.
- SVG akan ikut ter-export ke hasil akhir (bukan cuma placeholder), jadi
  pastikan filenya bersih (tanpa referensi file eksternal seperti font/gambar
  di luar SVG itu sendiri).
