# My Book

Aplikasi katalog buku berbasis Flutter yang mengambil data dari [Open Library API](https://openlibrary.org/developers/api). Dibuat untuk tugas UAS Pemrograman Mobile.

## Fitur

### Beranda
- Daftar buku dalam bentuk grid (sampul, judul, penulis)
- Pencarian judul, penulis, atau topik (otomatis setelah berhenti mengetik)
- 12 kategori buku
- Pengurutan: rating tertinggi, terbaru, terlama, edisi terbanyak
- Tombol "Muat lebih banyak" dan tarik untuk menyegarkan
- Tampilan loading, gagal memuat, dan hasil kosong

### Detail Buku
- Sampul, judul, penulis, tahun terbit, jumlah halaman, jumlah edisi
- Subjek dan deskripsi
- Tombol favorit (ikon hati)
- Tombol **Baca Buku** untuk buku berstatus publik (dibuka di Internet Archive)
- Penanda "Sedang dibaca" dan "Selesai dibaca"

### Favorit
- Daftar buku favorit yang tersimpan di perangkat
- Tekan lama untuk memilih beberapa buku, lalu hapus dengan dialog konfirmasi

### Riwayat
- 20 buku terakhir yang dibuka, dengan gambar sampul kecil
- Tekan lama untuk memilih beberapa buku, lalu hapus dengan dialog konfirmasi

### Profil
- Avatar, nama pengguna, email (opsional), bio, dan tombol Edit Profil
- Statistik membaca: total buku, selesai dibaca, buku favorit, sedang dibaca
- Mode gelap

Semua data pengguna (favorit, riwayat, status baca, profil, tema) disimpan lokal dengan `shared_preferences`.

## Teknologi

- Flutter (Dart SDK `>=3.0.0 <4.0.0`)
- `http` untuk memanggil API
- `shared_preferences` untuk penyimpanan lokal
- `url_launcher` untuk membuka halaman baca buku

## Struktur Proyek

```
lib/
├── main.dart
├── models/
│   └── book.dart
├── pages/
│   ├── main_page.dart        # navigasi bawah
│   ├── home_page.dart
│   ├── detail_page.dart
│   ├── favorite_page.dart
│   ├── history_page.dart
│   └── profile_page.dart
├── services/
│   ├── book_service.dart     # panggilan Open Library API
│   ├── favorite_service.dart
│   ├── history_service.dart
│   ├── reading_service.dart
│   └── theme_service.dart
└── widgets/
    ├── book_card.dart
    └── selection_bar.dart
test/
└── widget_test.dart
```

## Cara Menjalankan

1. Pasang [Flutter SDK](https://docs.flutter.dev/get-started/install) dan Android Studio.
2. Ambil dependensi:
   ```bash
   flutter pub get
   ```
3. Jalankan di emulator atau HP yang tersambung:
   ```bash
   flutter run
   ```
4. Jalankan tes:
   ```bash
   flutter test
   ```

Aplikasi membutuhkan koneksi internet.

## API yang Digunakan

| Kegunaan | Endpoint |
|---|---|
| Pencarian dan daftar buku | `https://openlibrary.org/search.json` |
| Deskripsi buku | `https://openlibrary.org{key}.json` |
| Sampul buku | `https://covers.openlibrary.org/b/id/{id}-{M/L}.jpg` |
| Membaca buku | `https://archive.org/details/{id}` |

Tombol **Baca Buku** hanya tampil untuk buku dengan `ebook_access` bernilai `public`. Banyak buku tidak tersedia untuk dibaca gratis.

## Batasan

- Tidak ada login; data tersimpan hanya di perangkat dan hilang jika aplikasi dihapus.
- Avatar berupa emoji; foto dari galeri belum didukung.
- Status "sedang dibaca" dan "selesai" ditandai manual, bukan dari halaman yang dibaca.
- Membaca buku membuka browser, bukan pembaca di dalam aplikasi.

## Pengembangan Selanjutnya

- Foto profil dari galeri
- Pembaca buku di dalam aplikasi
- Sinkronisasi data ke akun pengguna