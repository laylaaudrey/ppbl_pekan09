import 'package:hive_flutter/hive_flutter.dart';

import '../models/pembacaan_sensor.dart';

class HiveHelper {
  HiveHelper._();

  static final HiveHelper instance = HiveHelper._();

  static const String boxName = 'pembacaanSensorBox';

  late Box<PembacaanSensor> pembacaanSensorBox;
  bool _initialized = false;

  Box<PembacaanSensor> get box => pembacaanSensorBox;

  Future<void> init() async {
    if (_initialized) return;

    await Hive.initFlutter();

    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(PembacaanSensorAdapter());
    }

    if (Hive.isBoxOpen(boxName)) {
      pembacaanSensorBox = Hive.box<PembacaanSensor>(boxName);
    } else {
      pembacaanSensorBox =
          await Hive.openBox<PembacaanSensor>(boxName);
    }

    _initialized = true;
  }

  Future<void> simpanPembacaan(PembacaanSensor pembacaan) async {
    await pembacaanSensorBox.put(pembacaan.id, pembacaan);
  }

  Future<void> koreksiNilai(String id, double nilaiBaru) async {
    final pembacaan = pembacaanSensorBox.get(id);
    if (pembacaan == null) return;

    pembacaan.nilai = nilaiBaru;
    await pembacaan.save();
  }

  Future<void> hapusPembacaan(String id) async {
    final pembacaan = pembacaanSensorBox.get(id);
    if (pembacaan == null) return;

    await pembacaan.delete();
  }

  List<PembacaanSensor> ambilSemua() {
    final daftar = pembacaanSensorBox.values.toList();
    daftar.sort((a, b) => b.waktu.compareTo(a.waktu));
    return daftar;
  }
}
