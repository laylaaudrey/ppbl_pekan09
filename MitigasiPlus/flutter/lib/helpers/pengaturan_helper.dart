import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PengaturanHelper {
  PengaturanHelper._();
  static final PengaturanHelper instance = PengaturanHelper._();

  static const String keyTeksBesar = 'mitigasi_teks_artikel_besar';
  late SharedPreferences _prefs;
  final ValueNotifier<bool> _teksBesar = ValueNotifier(false);

  ValueListenable<bool> get teksBesar => _teksBesar;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _teksBesar.value = _prefs.getBool(keyTeksBesar) ?? false;
  }

  Future<void> simpanTeksBesar(bool nilai) async {
    final berhasil = await _prefs.setBool(keyTeksBesar, nilai);
    if (!berhasil) throw StateError('Gagal menyimpan pengaturan bacaan.');
    _teksBesar.value = nilai;
  }

  Future<void> reset() async {
    final berhasil = await _prefs.remove(keyTeksBesar);
    if (!berhasil) throw StateError('Gagal mereset pengaturan bacaan.');
    _teksBesar.value = false;
  }
}
