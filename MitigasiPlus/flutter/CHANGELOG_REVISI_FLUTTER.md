# Changelog Flutter — Mitigasi+

| Area | Perubahan |
|---|---|
| User model | Menambah role, status akun, URL avatar, dan label role |
| Auth provider | Menambah upload avatar dan membersihkan sesi untuk respons 401/403 |
| API service | Menggunakan fungsi multipart yang sudah tersedia untuk endpoint avatar |
| Profile page | Avatar jaringan, pemilih foto galeri, indikator upload, label role |
| Dashboard | Ikon profil menggunakan avatar pengguna |
| Register | Domain `@mitigasi.plus` tidak dapat dipakai registrasi masyarakat; email personal lain diizinkan |
| Login | Menghapus whitelist domain email di sisi Flutter; validasi akun tetap di backend |
| Mitigation model | Membaca foto/video relasi dan menormalkan URL foto |
| Mitigation detail | Galeri swipe untuk artikel multi-foto; tautan video tambahan |

## Batas implementasi

- Fitur upload banyak foto materi edukasi berada pada sisi pengelolaan materi di web Laravel. Aplikasi Flutter yang dikirim tidak memiliki halaman admin untuk membuat/mengedit materi mitigasi; Flutter hanya membaca dan menampilkan koleksi media published dari API.
- Deteksi duplikasi foto dijalankan di backend saat materi diunggah. Flutter menampilkan galeri dan pesan API; tidak meniru algoritma deteksi visual di perangkat.
- Halaman profil Flutter mengunggah satu foto avatar, sesuai endpoint avatar backend.
- Tidak ada role Super Admin.
