# GercepIn!

Aplikasi Flutter untuk berbagi dan mencari informasi kampus seperti jadwal kuliah, tugas, materi dosen, pengumuman libur, dan info kampus dalam satu tempat. Backend menggunakan Supabase (Auth, Postgres, dan Storage) dengan arsitektur BLoC.

## Fitur dan Tampilan

### 1. Autentikasi (Masuk & Daftar)

Pengguna dapat masuk dengan akun yang sudah ada atau mendaftar akun baru langsung dari aplikasi. Form didesain responsif agar tetap nyaman saat keyboard muncul.

| Sign In | Sign Up |
| :---: | :---: |
| <img src="docs/screenshots/login.png" width="240" alt="Halaman Sign In" /> | <img src="docs/screenshots/signup.png" width="240" alt="Halaman Sign Up" /> |

### 2. Feed Info, Pencarian, Filter Topik, Bookmark & Mode Offline

Halaman utama menampilkan kartu info dalam grid 2 kolom (atau 3 sampai 4 kolom di layar lebar) lengkap dengan:
- Pencarian langsung berdasarkan judul, isi, atau nama penulis
- Filter topik (`Liburan`, `Tugas`, `Jadwal`, `Materi Dosen`, `Info Kampus`) dan tab **Tersimpan** untuk bookmark lokal
- Penanda deadline otomatis (`Hari ini`, `Besok`, `H-n`) di kartu feed
- Cache offline lokal lewat `shared_preferences` agar feed terakhir tetap terbaca saat jaringan terputus
- Pull-to-refresh, tombol ganti tema terang/gelap, dan keluar akun

| Feed (Mode Terang) | Feed (Mode Gelap) | Info Tersimpan (Bookmark) |
| :---: | :---: | :---: |
| <img src="docs/screenshots/feed_light.png" width="240" alt="Feed Mode Terang" /> | <img src="docs/screenshots/feed_dark.png" width="240" alt="Feed Mode Gelap" /> | <img src="docs/screenshots/bookmarks.png" width="240" alt="Filter Info Tersimpan" /> |

### 3. Detail Info, Bagikan, Edit/Hapus & Buat Info Baru

Halaman detail menampilkan badge topik, judul, penulis, waktu unggah, estimasi waktu baca, tanggal deadline, lampiran (opsional), tombol unduh lampiran, tombol **Bagikan** (salin teks siap kirim ke WhatsApp atau grup), bookmark, serta menu **Edit** dan **Hapus** khusus pemilik info.

| Detail, Bagikan & Aksi Pemilik | Buat Info Baru | Edit Info |
| :---: | :---: | :---: |
| <img src="docs/screenshots/viewer.png" width="240" alt="Halaman Detail Info" /> | <img src="docs/screenshots/add_post.png" width="240" alt="Halaman Tambah Info" /> | <img src="docs/screenshots/edit_post.png" width="240" alt="Halaman Edit Info" /> |

## Tech Stack

- **Flutter** & **Dart** (`^3.6.0`)
- **State Management:** `flutter_bloc`
- **Dependency Injection:** `get_it`
- **Functional Error Handling:** `fpdart`
- **Backend:** `supabase_flutter` (Auth, Postgres Database, Storage)
- **Local Storage & Utilities:** `shared_preferences`, `file_picker`, `dotted_border`, `http`, `path`, `path_provider`, `intl`, `uuid`

## Cara Menjalankan

1. Install dependensi:

```bash
flutter pub get
```

2. Siapkan project Supabase dengan tabel `profiles`, `blogs` (termasuk kolom opsional `deadline` bertipe `timestamptz`), dan storage bucket `blog_fileorImage`.

3. Jalankan aplikasi dengan menyertakan URL dan anon/publishable key Supabase melalui `--dart-define`:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://your-project.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-anon-key
```

## Pengujian

Jalankan analisis statis dan unit/widget test:

```bash
flutter analyze
flutter test
```
