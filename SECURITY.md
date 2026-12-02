# Security Policy

## Versi yang Didukung

Pembaruan keamanan diterapkan pada branch utama:

| Branch | Status |
| --- | --- |
| `main` | Didukung |

## Melaporkan Celah Keamanan

Jika Anda menemukan celah keamanan pada GercepIn!, mohon **jangan** mempublikasikannya di public Issues.

Laporkan secara privat melalui GitHub Security Advisories:

https://github.com/HadHanns/Gercep.in/security/advisories/new

Sertakan langkah reproduksi, bagian kode atau endpoint yang terdampak, serta dampak yang mungkin timbul agar laporan bisa segera diperiksa dan ditangani.

## Keamanan Konfigurasi

- Kredensial Supabase hanya diberikan saat build/run melalui `--dart-define=SUPABASE_URL=...` dan `--dart-define=SUPABASE_ANON_KEY=...`.
- Jangan pernah menyertakan `service_role` key atau secret backend di sisi klien maupun di dalam repository.
- Aktifkan Row Level Security (RLS) di setiap tabel Supabase (`profiles`, `blogs`) sehingga operasi ubah dan hapus hanya diizinkan bagi pemilik data.
