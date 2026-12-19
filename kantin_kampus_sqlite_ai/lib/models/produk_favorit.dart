import 'package:hive/hive.dart';

part 'produk_favorit.g.dart';

@HiveType(typeId: 1)
class ProdukFavorit extends HiveObject {
  @HiveField(0)
  String idProduk;

  @HiveField(1)
  String nama;

  @HiveField(2)
  int harga;

  @HiveField(3)
  String catatan;

  ProdukFavorit({
    required this.idProduk,
    required this.nama,
    required this.harga,
    this.catatan = '',
  });
}
