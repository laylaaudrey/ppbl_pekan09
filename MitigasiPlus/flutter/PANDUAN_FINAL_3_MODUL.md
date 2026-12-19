# Mitigasi+ — Integrasi 3 Modul (kandidat final)

## Dasar sumber dan batasan
- Laravel: project MitigasiPlus_Laravel_Final.zip + controller/model/migration/Blade SOS dan lokasi aman dari laravel.zip terbaru.
- Flutter: project MitigasiPlus_Flutter_Final.zip. Arsip flutter.zip terbaru terpotong di folder build, tanpa central directory dan tanpa record lib/. Kode Dart terbaru teman kedua tidak dapat dibaca. Integrasi Flutter adalah rekonstruksi berdasarkan source final sebelumnya, kontrak backend terbaru, dan spesifikasi alur dari analisis sebelumnya, bukan salinan terverifikasi kode teman kedua.
- Alur pelaporan, revisi, berita, profil, role akun, edukasi, dan navigasi sebelumnya dipertahankan. Tidak ada perubahan pada arsip asli.
- PHP lint lulus pada 79 file PHP non-Blade; pemeriksaan statis route/controller, named route Blade, import relatif Dart tidak menemukan referensi hilang; sintaks script sirene lulus node --check setelah mengganti ekspresi Blade dengan URL contoh.
- Belum menjalankan Composer/Laravel, MySQL, Flutter SDK, emulator, pengujian runtime, atau pemeriksaan visual. Jangan gunakan untuk layanan darurat sungguhan sebelum uji penerimaan, keamanan, dan operasional. Kontak darurat di source lama belum diverifikasi.

## Instalasi Laravel (Windows / VS Code)
1. Ekstrak ZIP. Buka folder laravel yang berisi artisan.
2. Jalankan `composer install`. Pastikan PHP versi yang sesuai composer.json, PDO MySQL dan GD tersedia.
3. Untuk database lama, backup SQL dan storage/app/public, lalu salin .env lama (pertahankan APP_KEY). Untuk instalasi baru: `Copy-Item .env.example .env`, buat database MySQL, atur DB_DATABASE, DB_USERNAME, DB_PASSWORD, kemudian `php artisan key:generate` hanya untuk instalasi baru.
4. `php artisan optimize:clear`
5. `php artisan migrate:status`
6. `php artisan migrate` (jangan menggunakan migrate:fresh pada data yang masih dipakai).
7. `php artisan storage:link`
8. `php artisan route:list`
9. `php artisan serve --host=0.0.0.0 --port=8000`
10. Buka http://127.0.0.1:8000. Gunakan akun admin yang sah; periksa AdminSeeder dan role akun, jangan memakai kredensial default pada deployment.
11. Jika diperlukan oleh halaman yang menggunakan Vite, `npm install` dan `npm run build`.
12. Font Laravel mengikuti Plus Jakarta Sans via Google Fonts (fallback system). Tailwind, Leaflet, dan tile peta membutuhkan akses jaringan.

## Instalasi Flutter
1. Ekstrak ZIP dan buka folder flutter yang berisi pubspec.yaml.
2. Atur backend di lib/services/api_service.dart sesuai perangkat (web/desktop 127.0.0.1:8000; Android emulator 10.0.2.2:8000; perangkat fisik IP LAN komputer). Pertahankan konfigurasi platform sebelumnya dan gunakan HTTPS untuk deployment.
3. `flutter clean`, `flutter pub get`, `flutter analyze`, `flutter run`.
4. Izinkan GPS di perangkat. Untuk Flutter Web, geolokasi membutuhkan secure context (localhost/HTTPS). Tile peta membutuhkan koneksi internet; cache daftar bukan cache seluruh peta.
5. Kode sinkronisasi antrean berjalan ketika MainNavigation aktif dan aplikasi foreground, termasuk saat koneksi berubah, resume, dan interval 30 detik. Tidak mengirim saat aplikasi ditutup. Data antrean disimpan lokal dengan SharedPreferences, belum terenkripsi; jangan gunakan untuk produksi tanpa perlindungan data dan kebijakan retensi. Antrean legacy tanpa ID akun tidak dikirim otomatis untuk menghindari salah identitas. Cooldown tetap 60 detik di Flutter; belum ada throttling khusus backend. UUID membantu mencegah pengiriman ganda saat retry, tetapi bukan jaminan pertolongan.
6. GPS laporan bersifat opsional; koordinat lama pada revisi dipertahankan jika teks lokasi sama. Jika teks lokasi berubah tanpa koordinat baru, koordinat lama dikosongkan. GPS SOS wajib dan diambil kembali sebelum pengiriman. Mode dummy posisi Palu dinonaktifkan agar jarak/navigasi memakai lokasi aktual. Peta tetap berpusat pada Palu sesuai alur semula.

## Checklist uji penerimaan (gunakan database dan akun uji)
- Login/register, role admin/masyarakat, profil/foto, blokir akun, logout, akses ditolak pada endpoint admin.
- Laporan tanpa GPS, dengan GPS dan foto, verifikasi setujui menjadi satu draft, tolak dengan alasan, revisi dengan ID sama, notifikasi, publish/unpublish, filter tingkat keparahan.
- Materi edukasi draft/publish, kategori, galeri, video, dan tampilan offline.
- SOS online dengan jenis kejadian dan deskripsi; data muncul di admin, alarm setelah suara diaktifkan di halaman SOS, perubahan status dan hasil verifikasi tersimpan; radius 5 km sesuai data uji.
- SOS offline: pesan harus menyebut belum terkonfirmasi; sambungkan internet saat aplikasi aktif, verifikasi satu record server untuk UUID sama. Uji logout/login akun lain agar antrean tidak salah kirim.
- Uji izin lokasi ditolak, GPS mati, server mati, token kedaluwarsa, dan koneksi putus setelah POST. Tidak ada klaim pertolongan sebelum konfirmasi.
- Lokasi aman: tambah, edit, hapus, koordinat, daftar/peta, filter indoor/outdoor, urut jarak aktual, navigasi.
- Cek UI seluruh halaman di desktop dan HP. Tema dasar dan navigasi tetap; tidak dilakukan redesign total atau pengujian visual.
- Pencocokan radius asli hanya berdasarkan jarak (bukan bukti kebenaran kejadian); sirene bergantung pada browser aktif/izin audio. Polling mengambil halaman SOS setiap 5 detik dan belum dioptimalkan.
- Data SQL, .env, dependency, cache, hasil build, dan foto upload tidak dibundel; salin data lama secara terpisah dan aman.

