import 'package:hive_flutter/hive_flutter.dart';

import '../models/produk.dart';
import '../models/produk_favorit.dart';

class HiveHelper {
  HiveHelper._();
  static final HiveHelper instance = HiveHelper._();

  static const String boxName = 'favoritBox';
  late Box<ProdukFavorit> favoritBox;
  bool _initialized = false;

  Box<ProdukFavorit> get box => favoritBox;

  Future<void> init() async {
    if (_initialized) return;
    await Hive.initFlutter();

    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(ProdukFavoritAdapter());
    }

    if (Hive.isBoxOpen(boxName)) {
      favoritBox = Hive.box<ProdukFavorit>(boxName);
    } else {
      favoritBox = await Hive.openBox<ProdukFavorit>(boxName);
    }
    _initialized = true;
  }

  Future<void> simpanFavorit(Produk produk) async {
    if (produk.id == null) {
      throw ArgumentError('Produk harus sudah tersimpan di SQLite.');
    }

    final id = produk.id.toString();
    final favorit = ProdukFavorit(
      idProduk: id,
      nama: produk.nama,
      harga: produk.harga,
    );
    await favoritBox.put(id, favorit);
  }

  bool isFavorit(dynamic idProduk) =>
      favoritBox.containsKey(idProduk.toString());

  ProdukFavorit? ambilFavorit(dynamic idProduk) =>
      favoritBox.get(idProduk.toString());

  List<ProdukFavorit> ambilSemuaFavorit() =>
      favoritBox.values.toList();

  Future<void> ubahCatatan(String idProduk, String catatanBaru) async {
    final favorit = favoritBox.get(idProduk);
    if (favorit == null) {
      throw Exception('Produk favorit tidak ditemukan.');
    }
    favorit.catatan = catatanBaru;
    await favorit.save();
  }

  Future<void> hapusFavorit(dynamic idProduk) async {
    final favorit = favoritBox.get(idProduk.toString());
    if (favorit != null) await favorit.delete();
  }
}
