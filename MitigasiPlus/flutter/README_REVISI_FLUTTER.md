# Mitigasi+ Flutter — Revisi

## Perubahan yang diterapkan

1. **Identitas akun dan role**
   - `UserModel` membaca `role`, `account_status`, dan `profile_photo_url` dari API.
   - Label role ditampilkan sebagai `Admin BPBD` atau `Masyarakat`.
   - Parsing ID dan boolean dibuat toleran terhadap respons API berbentuk integer/string/bool.

2. **Foto profil**
   - Pengguna dapat memilih foto dari galeri melalui tombol kamera pada avatar ketika mode Edit Profil aktif.
   - Foto dikirim ke `POST /api/profile/photo` dengan multipart field `profile_photo`.
   - Provider memperbarui cache dan data profil setelah upload berhasil.
   - Avatar ditampilkan pada halaman profil dan tombol profil di dashboard.
   - URL gambar yang memakai host `localhost`/`127.0.0.1` disesuaikan melalui `ApiService.resolveImageUrl`.

3. **Pemisahan role saat registrasi dan login**
   - Registrasi masyarakat menerima alamat email valid selain domain khusus `@mitigasi.plus`.
   - Registrasi dengan `@mitigasi.plus` diberi pesan bahwa domain tersebut khusus Admin BPBD.
   - Form login tidak lagi membatasi pengguna hanya ke Gmail; role/otorisasi tetap diputuskan oleh backend.
   - Jika API menolak token dengan status 401 atau 403, token lokal dan cache user dibersihkan.

4. **Materi edukasi dengan banyak foto**
   - Model mitigasi membaca koleksi `photos` dari API.
   - Detail artikel menampilkan galeri foto dengan swipe dan indikator posisi.
   - Thumbnail lama tetap menjadi fallback agar kompatibel dengan data materi sebelumnya.

5. **Materi video**
   - Model membaca koleksi `videos`.
   - Video pertama tetap menjadi video utama.
   - Video tambahan ditampilkan sebagai tautan yang dapat dibuka di aplikasi/browser eksternal.

## Kontrak API yang diharapkan

- Profil: `GET /api/profile`, respons `user` memuat `role`, `account_status`, dan `profile_photo_url`.
- Upload avatar: `POST /api/profile/photo`, multipart field `profile_photo`.
- Materi mitigasi: `GET /api/mitigations` atau `GET /api/mitigasi`, respons `data` memuat relasi:
  - `photos`: item dengan `url` atau `path`
  - `videos`: item dengan `youtube_url`
  - `thumbnail_url` dan `video_url` lama tetap dipakai sebagai fallback.

## Pemeriksaan

Flutter SDK dan Dart SDK tidak tersedia pada lingkungan kerja ini, sehingga `flutter pub get`, `dart format`, `flutter analyze`, dan build Android belum dapat dijalankan di sini. Source telah diperiksa secara statis untuk pasangan delimiter dan konsistensi perubahan, tetapi belum dapat dinyatakan lulus compile/runtime.

## Cara menguji di komputer pengembang

```bash
flutter pub get
dart format lib
flutter analyze
flutter test
flutter run
```

Setelah backend Laravel versi revisi dipasang:
1. Pastikan `php artisan storage:link` sudah dijalankan.
2. Atur alamat server di layar login Flutter.
3. Login masyarakat, buka Profil > Ubah, pilih avatar, lalu simpan.
4. Pastikan nama, avatar, dan label role muncul pada halaman profil.
5. Buka Mitigasi > pilih artikel yang memiliki beberapa foto; swipe galeri.
6. Buka materi video yang memiliki lebih dari satu URL; coba video utama dan tautan tambahan.
7. Coba login dengan akun yang dinonaktifkan; backend harus menolak dan Flutter menghapus sesi lokal.
