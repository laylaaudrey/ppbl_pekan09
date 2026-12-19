# MITIGASI+ — Integrasi final

Dua paket ini berasal dari empat ZIP source asli. Laravel dan Flutter versi revisi teman menjadi basis; modul pelaporan/berita pengguna digabungkan tanpa menambah alur bisnis baru (tidak ada GPS baru, tracking baru, FCM, atau rekomendasi edukasi). File asli tidak diubah.

## Instalasi Laravel (Windows / VS Code)

1. Ekstrak ZIP Laravel ke folder baru. Buka terminal pada folder `laravel` yang berisi `artisan`.
2. Pasang PHP sesuai composer.json (PHP >= 8.2), Composer, MySQL dan ekstensi PHP yang diperlukan. Aktifkan GD untuk deteksi foto mirip edukasi.
3. Jalankan `composer install`.
4. Untuk proyek/database lama, **cadangkan** database dan salin `.env` lokal lama (termasuk APP_KEY) serta isi `storage/app/public` dari proyek lama. Jika kedua proyek memakai database berbeda, pilih satu database salinan sebagai basis; paket ini tidak menggabungkan isi dua database. Periksa akun lama @mitigasi.plus sebelum migration role. Jangan salin `.env` ke repositori publik.
5. Untuk database baru: buat database MySQL kosong, salin `.env.example` menjadi `.env` (`Copy-Item .env.example .env` di PowerShell), isi DB_DATABASE, DB_USERNAME, DB_PASSWORD. Jalankan `php artisan key:generate` hanya untuk instalasi baru. Set APP_URL sesuai host akses.
6. Jalankan:

```bash
php artisan optimize:clear
php artisan migrate:status
php artisan migrate
php artisan storage:link
php artisan route:list
php artisan serve --host=0.0.0.0 --port=8000
```

Jika storage link sudah ada dan benar, langkah storage:link tidak perlu diulang. Blade memakai Tailwind dan Font Awesome CDN sebagaimana source semula (memerlukan akses internet untuk styling). Jika memerlukan aset Vite, jalankan `npm install` lalu `npm run build`.

Admin baru: isi `MITIGASI_ADMIN_EMAIL` dengan email admin berdomain @mitigasi.plus dan `MITIGASI_ADMIN_PASSWORD` dengan password kuat pada `.env` lokal, lalu `php artisan db:seed --class=AdminSeeder`. Jangan menjalankan seeder akun admin sembarangan pada database produksi. Jangan jalankan `migrate:fresh` pada data lama. Migration enum berita memakai MySQL. Jika pernah menjalankan migration secara manual, cocokkan schema dan migration history sebelum melanjutkan.

Data berita legacy `pending`, `approved`, dan `rejected` tidak dihapus atau dipublikasikan otomatis. Daftar aktif berita memakai `draft`/`published`; berita legacy perlu ditinjau admin dan dipindahkan ke draft secara terkontrol pada salinan database jika ingin diterbitkan kembali. Migration edukasi bawaan teman menjadikan materi lama draft; periksa materi sebelum publish kembali. Backup data terlebih dahulu.

## Instalasi Flutter

Ekstrak ZIP Flutter terpisah, buka folder `flutter` yang berisi `pubspec.yaml`. Gunakan Flutter dengan Dart SDK >= 3.9.2 < 4.0.0. Jalankan:

```bash
flutter clean
flutter pub get
flutter analyze
flutter run
```

Base URL backend dapat diatur di aplikasi (konfigurasi API service teman tetap dipakai):
- Web/desktop di komputer server: http://127.0.0.1:8000
- Android emulator: http://10.0.2.2:8000
- HP fisik: http://IP-KOMPUTER:8000 (satu jaringan, firewall mengizinkan port 8000).

Jangan tambahkan `/api` di akhir base URL. Gunakan kedua paket final bersama-sama. Jika pernah menggunakan aplikasi lama, bersihkan data aplikasi/test profile bila cache atau URL server lama mengganggu pengujian.

## Alur dipertahankan

- User: login/registrasi, profil dan foto profil, laporan (judul, kronologi, lokasi, foto), riwayat, notifikasi, revisi laporan ditolak, berita published, edukasi published, lokasi aman, SOS.
- Admin: role/akun aktif, kelola akun, verifikasi klasifikasi laporan, setujui -> satu draft berita, tolak -> alasan dan notifikasi, edit draft -> publish/unpublish, kelola edukasi/kategori/foto/video. Tidak mengaktifkan kembali edit isi laporan oleh admin.
- UI: tema biru dan font proyek teman tetap dipakai; halaman berita dan pelaporan memakai tata letak asli pengguna; avatar profil, menu Laporan Saya, dan dashboard admin digabung. Navbar web responsif; warna Flutter pada beberapa halaman memakai AppColors bersama.

## Uji manual sebelum demo

1. Registrasi masyarakat, login, ubah profil dan unggah foto; login admin dengan akun sah.
2. Kirim laporan dengan dan tanpa foto; admin melihat pending.
3. Tolak laporan dengan alasan; user menerima notifikasi, revisi; status kembali pending dan revision_count naik.
4. Setujui laporan, isi kategori/korban/keparahan; satu draft dibuat, notifikasi masuk. Setujui ulang tidak membuat draft ganda.
5. Draft tidak tampil di Flutter. Edit draft, publish; buka ulang tab berita dan cek filter severity; unpublish, refresh online, berita hilang.
6. Buat berita mandiri; cek severity dari database berita. Periksa komentar website pada berita published.
7. Buat kategori, draft materi edukasi dengan foto/video, publish dan cek Flutter; tarik publikasi dan refresh.
8. Blokir akun masyarakat; API terproteksi menolak akses. Pastikan riwayat laporan akun lain tidak terlihat.
9. Cek layout web pada HP dan desktop, tampilan avatar, form dan tab Flutter.
10. Uji cuaca, lokasi aman, SOS sesuai fungsi sumber. API cuaca dan penyimpanan lokasi pada sumber masih berupa stub; integrasi ini tidak mengembangkan layanan eksternal baru.

## Catatan kompatibilitas

Route lama POST /api/berita tetap tersedia, tetapi masyarakat diarahkan ke pembuatan laporan dan admin diberi pesan untuk membuat berita di web. Kedua Flutter sumber memakai POST /api/reports untuk alur aktif final. Endpoint lama tidak boleh menghasilkan berita berstatus tidak terlihat atau melewati verifikasi. Cache publik tetap tersedia, data privat tidak disimpan dalam cache bersama. Notifikasi memakai mekanisme polling asli, bukan push notification.

Paket source tidak menyertakan .env, data database, file upload pribadi, vendor, node_modules, atau cache/build. Install dependency secara lokal. File petunjuk dan daftar perubahan ada dalam kedua paket.

## Hasil verifikasi

Pemeriksaan statis pada paket final:
- PHP lint: 74 file PHP di app, routes, database, config, bootstrap, tests; tanpa kesalahan sintaks.
- 83 referensi route ke method controller ditemukan; semua method tersedia.
- 135 pemanggilan route bernama literal di Blade: semua nama tersedia.
- 112 import/export relatif Dart: semua file target tersedia.
- Aset yang dideklarasikan aktif dalam pubspec tersedia.
- Endpoint inti profil, berita, edukasi, laporan, revisi, dan notifikasi ditemukan.
Batasan: tidak ada Composer/Flutter SDK/PDO MySQL di lingkungan pemeriksaan; aplikasi belum dijalankan, migration dan pengujian end-to-end belum dilakukan. Pemeriksaan statis bukan jaminan bebas bug. UI belum dirender pada perangkat.
