import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';

class CachedResponse {
  final dynamic data;
  final bool fromCache;

  CachedResponse(this.data, {this.fromCache = false});
}

/// GET ke API dan simpan hasilnya. Kalau tidak ada koneksi, pakai data terakhir.
class CacheService {
  static const String offlineMessage = 'Gagal memuat data, periksa koneksi Anda';

  static String _key(String endpoint, bool includeAuth) =>
      'cache_${ApiService.baseUrl}_${includeAuth ? 'auth' : 'public'}_$endpoint';

  static Future<CachedResponse> get(String endpoint, {bool includeAuth = true}) async {
    // Data pribadi selalu diminta dengan token aktif, tidak dibaca dari cache lintas akun.
    if (includeAuth) {
      return CachedResponse(await ApiService.get(endpoint, includeAuth: true));
    }
    final prefs = await SharedPreferences.getInstance();
    try {
      final response = await ApiService.get(endpoint, includeAuth: includeAuth);
      await prefs.setString(_key(endpoint, includeAuth), jsonEncode(response));
      return CachedResponse(response);
    } on ApiException catch (e) {
      // statusCode 0 = gagal terhubung (offline / server tidak terjangkau)
      if (e.statusCode != 0) rethrow;

      final cached = prefs.getString(_key(endpoint, includeAuth));
      if (cached == null) throw ApiException(offlineMessage, 0);

      return CachedResponse(jsonDecode(cached), fromCache: true);
    }
  }

  static String errorText(Object e) {
    if (e is ApiException) {
      return e.statusCode == 0 ? offlineMessage : e.message;
    }
    return offlineMessage;
  }
}
