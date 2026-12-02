# Contributing to GercepIn!

Terima kasih sudah tertarik ikut mengembangkan GercepIn!.

## Alur Kontribusi

1. Fork repository ini dan buat branch baru dari `main`.
2. Usahakan setiap Pull Request fokus pada satu perbaikan atau fitur agar mudah direview.
3. Jelaskan perubahan yang dibuat dan alasan di baliknya pada deskripsi Pull Request.

## Setup Lokal

1. Ambil dependensi:

```bash
flutter pub get
```

2. Jalankan aplikasi dengan kredensial Supabase Anda melalui `--dart-define`:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://your-project.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-anon-key
```

3. Jangan pernah melakukan commit file `.env`, key API asli, atau data pribadi ke repository.

## Checklist Sebelum Mengirim Pull Request

- Jalankan `flutter analyze` dan pastikan tidak ada error maupun warning baru.
- Jalankan `flutter test` dan pastikan seluruh test lulus.
- Tambahkan atau perbarui test jika Anda menambah logika baru atau memperbaiki bug.
- Sertakan screenshot jika perubahan menyentuh tampilan UI.
