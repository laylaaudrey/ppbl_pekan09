import 'package:shared_preferences/shared_preferences.dart';

class PengaturanHelper {
  PengaturanHelper._();
  static final PengaturanHelper instance = PengaturanHelper._();

  static const String keyTemaGelap = 'temaGelap';
  static const String keyNamaPelanggan = 'namaPelanggan';

  late SharedPreferences _prefs;
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    _prefs = await SharedPreferences.getInstance();
    _initialized = true;
  }

  bool get temaGelap => _prefs.getBool(keyTemaGelap) ?? false;
  String get namaPelanggan =>
      _prefs.getString(keyNamaPelanggan) ?? '';

  Future<void> simpanTema(bool nilai) async {
    await _prefs.setBool(keyTemaGelap, nilai);
  }

  Future<void> simpanNamaPelanggan(String nama) async {
    await _prefs.setString(keyNamaPelanggan, nama.trim());
  }

  Future<void> resetSemua() async {
    await _prefs.remove(keyTemaGelap);
    await _prefs.remove(keyNamaPelanggan);
  }
}
