import 'package:hive_flutter/hive_flutter.dart';

import '../models/artikel_favorit.dart';
import '../models/mitigation_model.dart';

class HiveHelper {
  HiveHelper._();

  static final HiveHelper instance = HiveHelper._();
  static const String boxName = 'artikelFavoritBox';

  Box<ArtikelFavorit> get box => Hive.box<ArtikelFavorit>(boxName);

  // direktoriUji hanya digunakan oleh pengujian lokal tanpa plugin perangkat.
  Future<void> init({String? direktoriUji}) async {
    if (Hive.isBoxOpen(boxName)) return;
    if (direktoriUji == null) {
      await Hive.initFlutter();
    } else {
      Hive.init(direktoriUji);
    }
    final adapter = ArtikelFavoritAdapter();
    if (!Hive.isAdapterRegistered(adapter.typeId)) {
      Hive.registerAdapter(adapter);
    }
    await Hive.openBox<ArtikelFavorit>(boxName);
  }

  // CREATE (dan UPDATE salinan jika key yang sama disimpan lagi).
  Future<void> simpanArtikel(MitigationModel artikel) async {
    final favorit = ArtikelFavorit.dariMitigasi(artikel);
    await box.put(favorit.idArtikel, favorit);
  }

  // READ.
  bool isFavorit(int id) => box.containsKey(id.toString());

  ArtikelFavorit? ambilArtikel(String id) => box.get(id);

  List<ArtikelFavorit> ambilSemua() {
    return box.values.toList()
      ..sort((a, b) => b.disimpanPada.compareTo(a.disimpanPada));
  }

  // DELETE satu data saja.
  Future<void> hapusArtikel(String id) async {
    final artikel = box.get(id);
    if (artikel != null) await artikel.delete();
  }
}
