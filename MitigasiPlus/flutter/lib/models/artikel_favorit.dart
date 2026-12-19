import 'package:hive/hive.dart';

import 'mitigation_model.dart';

part 'artikel_favorit_adapter.dart';

/// Salinan teks artikel publik untuk dibaca tanpa koneksi.
@HiveType(typeId: 21)
class ArtikelFavorit extends HiveObject {
  @HiveField(0)
  final String idArtikel;

  @HiveField(1)
  final String judul;

  @HiveField(2)
  final String kategori;

  @HiveField(3)
  final String isiArtikel;

  @HiveField(4)
  final DateTime tanggalArtikel;

  @HiveField(5)
  final DateTime disimpanPada;

  ArtikelFavorit({
    required this.idArtikel,
    required this.judul,
    required this.kategori,
    required this.isiArtikel,
    required this.tanggalArtikel,
    required this.disimpanPada,
  });

  factory ArtikelFavorit.dariMitigasi(MitigationModel artikel) {
    final isi = artikel.content;
    if (!artikel.isArticle || artikel.id <= 0 || isi == null || isi.trim().isEmpty) {
      throw ArgumentError('Hanya artikel dengan isi lengkap yang dapat disimpan.');
    }
    return ArtikelFavorit(
      idArtikel: artikel.id.toString(),
      judul: artikel.title,
      kategori: artikel.category ?? 'Umum',
      isiArtikel: isi,
      tanggalArtikel: artikel.createdAt,
      disimpanPada: DateTime.now(),
    );
  }
}
