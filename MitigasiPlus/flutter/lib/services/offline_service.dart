import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'api_service.dart';

class OfflineService {
  static bool _busy = false;
  static String _key(int userId) =>
      'sos_queue_v2_${ApiService.baseUrl}_$userId';

  static Future<bool> hasInternetConnection() async {
    try {
      final result = await Connectivity().checkConnectivity();
      return !result.contains(ConnectivityResult.none);
    } catch (_) {
      return false;
    }
  }

  static String _requestId() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }

  static List<Map<String, dynamic>> _read(SharedPreferences prefs, int userId) {
    final raw = prefs.getString(_key(userId));
    if (raw == null) return [];
    return (jsonDecode(raw) as List)
        .map((item) => Map<String, dynamic>.from(item as Map)).toList();
  }

  static Future<void> _save(int userId, Map<String, dynamic> item) async {
    final prefs = await SharedPreferences.getInstance();
    final queue = _read(prefs, userId);
    queue.add(item);
    if (!await prefs.setString(_key(userId), jsonEncode(queue))) {
      throw StateError('Gagal menyimpan SOS di perangkat.');
    }
  }

  static Future<void> _remove(int userId, String requestId) async {
    final prefs = await SharedPreferences.getInstance();
    final queue = _read(prefs, userId);
    queue.removeWhere((item) => item['client_request_id'] == requestId);
    await prefs.setString(_key(userId), jsonEncode(queue));
  }

  static bool _sessionMatches(String token) => ApiService.getToken() == token;

  static Future<void> syncSosQueue(int userId) async {
    final token = ApiService.getToken();
    if (_busy || userId <= 0 || token == null || token.isEmpty) return;
    _busy = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_read(prefs, userId).isEmpty) return;
      if (!await hasInternetConnection() || !_sessionMatches(token)) return;
      final profile = await ApiService.get('/profile');
      if (profile is! Map || '${profile['user']?['id']}' != '$userId' ||
          !_sessionMatches(token)) return;
      for (final item in _read(prefs, userId)) {
        if (!_sessionMatches(token)) break;
        try {
          final result = await ApiService.post('/sos', item);
          if (result is Map && result['success'] == true) {
            await _remove(userId, item['client_request_id'] as String);
          } else {
            break;
          }
        } catch (_) {
          break; // Retain the queue for retry while same account is active.
        }
      }
    } catch (_) {
      // No verified connection: retain the queue; never claim delivery.
    } finally {
      _busy = false;
    }
  }

  static Future<Map<String, dynamic>> sendSos({
    required int userId,
    required double lat,
    required double lng,
    String? address,
    required String disasterType,
    String? description,
  }) async {
    final token = ApiService.getToken();
    if (userId <= 0 || token == null || token.isEmpty) {
      return {'success': false, 'message': 'Silakan masuk kembali.', 'offline': false};
    }
    final item = <String, dynamic>{
      'lat': lat, 'lng': lng, 'address': address,
      'disaster_type': disasterType, 'description': description,
      'client_request_id': _requestId(),
    };
    if (await hasInternetConnection() && _sessionMatches(token)) {
      try {
        final response = await ApiService.post('/sos', item);
        if (response is Map && response['success'] == true) {
          return {'success': true, 'message': 'Permintaan diterima server; belum berarti bantuan sedang menuju lokasi.', 'offline': false};
        }
        return {'success': false, 'message': 'Server belum mengonfirmasi SOS.', 'offline': false};
      } on ApiException catch (e) {
        if (e.statusCode != 0 && e.statusCode < 500) {
          return {'success': false, 'message': e.message, 'offline': false};
        }
      }
    }
    // A lost response may still mean the server received it. The same UUID
    // prevents duplicate rows when retrying. Never describe this as delivered.
    await _save(userId, item);
    return {
      'success': true, 'offline': true,
      'message': 'SOS belum terkonfirmasi diterima admin. Tersimpan di perangkat dan akan dicoba kembali saat aplikasi aktif, akun sama, dan koneksi tersedia. Jika memungkinkan, hubungi layanan darurat langsung.',
    };
  }
}
