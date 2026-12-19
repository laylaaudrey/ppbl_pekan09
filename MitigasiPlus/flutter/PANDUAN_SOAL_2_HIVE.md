# Soal 2 PPBL — Penyimpanan Lokal MitigasiPlus

## 1. Rancangan
Aplikasi MitigasiPlus menyediakan edukasi mitigasi berupa artikel dan video,
berita, pelaporan masyarakat, notifikasi, lokasi aman, dan fitur lain.

Data yang dipilih adalah **artikel edukasi favorit**. Saat petugas/warga membuka
artikel dari menu Mitigasi dan menekan ikon bookmark, aplikasi menyimpan salinan
teksnya beserta identitas dan tanggal ke Hive. Salinan tidak memerlukan server
Laravel saat dibaca. Foto dan video tidak diunduh; fitur ini untuk teks edukasi,
bukan sistem peringatan real-time.

Preferensi yang dipilih adalah **ukuran teks artikel** (normal 100% / besar 125%).
Nilai Boolean disimpan menggunakan SharedPreferences. Ukuran teks diterapkan pada
artikel edukasi yang sedang dibaca, baik dari API maupun dari Hive. Tema dan
preferensi lain aplikasi lama tidak diubah.

### Skema box
Nama: `artikelFavoritBox`
Tipe: `Box<ArtikelFavorit>`
Key: `idArtikel` bertipe String (dari id artikel pada API Laravel).
TypeAdapter ID: 21 (unik dalam proyek dasar ini).

| HiveField | Nama field | Tipe | Keterangan |
|---|---|---|---|
| 0 | idArtikel | String | ID artikel dari API, sebagai key |
| 1 | judul | String | Judul artikel |
| 2 | kategori | String | Kategori edukasi |
| 3 | isiArtikel | String | Salinan isi lengkap untuk dibaca offline |
| 4 | tanggalArtikel | DateTime | Tanggal artikel diterbitkan |
| 5 | disimpanPada | DateTime | Waktu artikel disimpan di perangkat |

SharedPreferences: key `mitigasi_teks_artikel_besar`, tipe bool, default false.
Penyimpanan adalah per perangkat, bukan per akun: hanya artikel edukasi publik yang
disalin, bukan token, laporan pribadi, notifikasi, lokasi pengguna, maupun data
akun. Jika alamat server diubah ke database lain, hapus favorit lama sesuai kebutuhan
karena ID artikel mengacu pada database server yang digunakan.

## 2. Cara menjalankan versi lengkap
1. Ekstrak ZIP. Folder `flutter` berisi project Flutter lama yang sudah dilengkapi.
2. Sesuai ketentuan dosen, folder tersebut boleh dinamai
   `tubes_mitigasiplus_NIM` (ganti NIM dengan NIM sendiri). Nama package internal
   dalam pubspec tetap `mitigasi` agar import lama tidak rusak.
3. Buka folder tersebut di VS Code (root berisi pubspec.yaml).
   Tidak perlu menjalankan flutter create.
4. Jalankan perintah berikut pada terminal satu per satu:

```powershell
flutter --version
flutter pub get
flutter analyze
flutter test
flutter devices
flutter run
```

Proyek lama menetapkan SDK Dart ^3.9.2. Pilih Flutter dengan Dart yang kompatibel.
Jika paket tidak terpasang, lihat hasil lengkap flutter pub get terlebih dahulu.
Paket hive dan hive_flutter sudah dicantumkan di pubspec.yaml, dan shared_preferences
sudah ada sejak modul lama. Jika menggunakan proyek lama sendiri, penambahan
dependency dilakukan dengan `flutter pub add hive hive_flutter`, sedangkan
`flutter pub add shared_preferences` hanya jika belum terpasang.

Adapter `artikel_favorit_adapter.dart` telah ditulis lengkap secara manual.
Model tetap menggunakan @HiveType dan @HiveField. **Tidak perlu build_runner**,
tidak perlu membuat file .g.dart, dan jangan mengganti deklarasi part. Pilihan ini
menghindari error package build_runner yang terjadi pada praktikum sebelumnya.

Pada versi lengkap, konfigurasi API dan Laravel lama tidak diubah. Jalankan backend
Laravel yang sudah dimiliki dan hubungkan aplikasi melalui tombol Atur Server di
halaman login. Untuk emulator Android biasanya alamat host laptop adalah
http://10.0.2.2:8000 jika Laravel berjalan pada port 8000. HP fisik menggunakan
IP LAN laptop yang sebenarnya. Jangan gunakan alamat contoh jika server berbeda.

## 3. File inti
File baru:
- lib/models/artikel_favorit.dart
- lib/models/artikel_favorit_adapter.dart
- lib/helpers/hive_helper.dart
- lib/helpers/pengaturan_helper.dart
- lib/widgets/tombol_simpan_artikel.dart
- lib/widgets/isi_artikel_pengaturan.dart
- lib/screens/features/artikel_favorit_page.dart
- lib/screens/features/pengaturan_bacaan_page.dart

File yang disesuaikan:
- pubspec.yaml (dependency Hive)
- lib/main.dart (inisialisasi Hive dan preferensi sebelum runApp)
- lib/screens/features/mitigation_page.dart (akses favorit dan pengaturan bacaan)
- lib/screens/features/mitigation_detail_page.dart (bookmark dan ukuran teks)
- lib/screens/auth/login_page.dart (akses baca artikel lokal publik tanpa login)
- lib/widgets/article_body.dart (fontScale opsional, default lama 1.0)
- test/widget_test.dart (mengganti tes counter bawaan dengan tes penyimpanan lokal)

Provider auth, API, navigasi utama, laporan, berita, notifikasi, database lama,
lokasi aman, dan modul lain dipertahankan dari sumber Flutter Final 3 Modul.
Service favorite_service.dart lama tidak diubah; pada versi dasar tidak ada
pemanggilnya. Fitur artikel favorit baru menggunakan Hive, bukan daftar ID
SharedPreferences lama.

## 4. Cara pengujian dan screenshot
1. Buka aplikasi saat backend tersedia, login seperti biasa, pilih tab Mitigasi.
   Ambil screenshot daftar artikel.
2. Buka detail artikel dengan isi lengkap. Tekan ikon bookmark kosong; ikon
   terisi dan pemberitahuan simpan muncul. Ambil screenshot.
3. Kembali ke halaman Mitigasi, buka ikon Artikel favorit. Ambil screenshot daftar.
4. Buka artikel tersimpan. Ambil screenshot isi artikel dari Hive.
5. Buka Pengaturan Bacaan (ikon ukuran teks), aktifkan Teks artikel besar.
   Ambil screenshot switch aktif dan preview.
6. Tutup aplikasi sepenuhnya (stop dari recent apps atau force stop, bukan clear
   data). Matikan Wi-Fi dan data seluler. Buka aplikasi kembali pada perangkat
   dan instalasi yang sama. Masuk ke Artikel Favorit dari menu Mitigasi atau
   tombol Baca Artikel Tersimpan di login. Pastikan isi artikel masih tampil.
   Ambil screenshot favorit dan switch yang masih aktif.
7. Tekan ikon sampah dan konfirmasi hapus salah satu artikel. Pastikan artikel
   lain tetap ada dan data dari server tidak ikut dihapus. Buka ulang aplikasi dan
   verifikasi hasil hapus tetap tersimpan.
8. Nonaktifkan teks besar. Pastikan ukuran teks kembali normal dan tersimpan.

Create = simpan artikel, Read = lihat daftar dan baca isi offline,
Update = simpan kembali dengan key sama (salinan diperbarui, tidak menggandakan),
Delete = hapus satu artikel favorit. Tampilan daftar otomatis berubah dengan
ValueListenableBuilder dan box.listenable().

Tes di test/widget_test.dart memeriksa buka ulang box Hive pada file sementara,
pembaruan, penghapusan, serta penyimpanan preferensi dengan mock. Pengujian
perangkat (termasuk persisten native sesungguhnya) tetap harus dilakukan.
