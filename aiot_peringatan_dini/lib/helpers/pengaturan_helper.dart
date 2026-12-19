import 'package:shared_preferences/shared_preferences.dart';

import '../constants/sensor_types.dart';
import '../models/ambang_batas.dart';

class PengaturanHelper {
  PengaturanHelper._();

  static final PengaturanHelper instance = PengaturanHelper._();

  late SharedPreferences _prefs;
  bool _initialized = false;

  static const Map<String, AmbangBatas> ambangAwal = {
    // Nilai berikut hanya contoh praktikum, bukan standar resmi BPBD.
    SensorTypes.ketinggianAir:
        AmbangBatas(waspada: 100, siaga: 150),
    SensorTypes.pergeseranTanah:
        AmbangBatas(waspada: 5, siaga: 10),
    SensorTypes.curahHujan:
        AmbangBatas(waspada: 50, siaga: 100),
  };

  Future<void> init() async {
    if (_initialized) return;
    _prefs = await SharedPreferences.getInstance();
    _initialized = true;
  }

  String _slug(String jenisSensor) {
    return jenisSensor.toLowerCase().replaceAll(' ', '_');
  }

  String _keyWaspada(String jenisSensor) =>
      'ambang_${_slug(jenisSensor)}_waspada';

  String _keySiaga(String jenisSensor) =>
      'ambang_${_slug(jenisSensor)}_siaga';

  Future<AmbangBatas> ambilAmbang(String jenisSensor) async {
    final nilaiAwal = ambangAwal[jenisSensor] ??
        const AmbangBatas(waspada: 0, siaga: 1);

    return AmbangBatas(
      waspada: _prefs.getDouble(_keyWaspada(jenisSensor)) ??
          nilaiAwal.waspada,
      siaga: _prefs.getDouble(_keySiaga(jenisSensor)) ??
          nilaiAwal.siaga,
    );
  }

  Future<Map<String, AmbangBatas>> ambilSemuaAmbang() async {
    final hasil = <String, AmbangBatas>{};

    for (final jenis in SensorTypes.semua) {
      hasil[jenis] = await ambilAmbang(jenis);
    }

    return hasil;
  }

  Future<void> simpanAmbang({
    required String jenisSensor,
    required double waspada,
    required double siaga,
  }) async {
    if (waspada >= siaga) {
      throw ArgumentError(
        'Nilai Waspada harus lebih kecil daripada nilai Siaga.',
      );
    }

    await _prefs.setDouble(_keyWaspada(jenisSensor), waspada);
    await _prefs.setDouble(_keySiaga(jenisSensor), siaga);
  }
}
