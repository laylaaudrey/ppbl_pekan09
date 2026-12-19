
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // =====================================================
  // SERVER CONFIGURATION
  // =====================================================

  static const String _baseUrlKey = 'server_base_url';

  static String get _defaultBaseUrl {
    if (kIsWeb) {
      return 'http://127.0.0.1:8000';
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      // Android Emulator
      return 'http://10.0.2.2:8000';
    }

    return 'http://127.0.0.1:8000';
  }

  static String baseUrl = _defaultBaseUrl;

  static String? _token;

  // =====================================================
  // INITIALIZE
  // =====================================================

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();

    _token = prefs.getString('auth_token');

    baseUrl = prefs.getString(_baseUrlKey) ?? _defaultBaseUrl;

    baseUrl = _cleanBaseUrl(baseUrl);
  }

  static String _cleanBaseUrl(String url) {
    String clean = url.trim();

    while (clean.endsWith('/')) {
      clean = clean.substring(0, clean.length - 1);
    }

    return clean;
  }

  // =====================================================
  // CHANGE SERVER URL
  // =====================================================

  static Future<void> setBaseUrl(String url) async {
    final clean = _cleanBaseUrl(url);

    baseUrl = clean.isEmpty ? _defaultBaseUrl : clean;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_baseUrlKey, baseUrl);
  }

  // =====================================================
  // IMAGE URL RESOLVER
  // =====================================================

  static String? resolveImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.trim().isEmpty) {
      return null;
    }

    final value = imagePath.trim();

    try {
      final serverUri = Uri.parse(baseUrl);

      Uri imageUri;

      if (value.startsWith('http://') ||
          value.startsWith('https://')) {
        imageUri = Uri.parse(value);
      } else {
        String path = value;

        if (path.startsWith('/')) {
          // Contoh: /storage/news/foto.jpg
        } else if (path.startsWith('storage/')) {
          path = '/$path';
        } else {
          // Contoh: news/foto.jpg
          path = '/storage/$path';
        }

        imageUri = serverUri.resolve(path);
      }

      // Laravel mungkin mengirim URL localhost atau 127.0.0.1.
      // Ganti host tersebut sesuai alamat API Flutter.
      if (imageUri.host == '127.0.0.1' ||
          imageUri.host == 'localhost') {
        imageUri = imageUri.replace(
          scheme: serverUri.scheme,
          host: serverUri.host,
          port: serverUri.port,
        );
      }

      return imageUri.toString();
    } catch (e) {
      debugPrint('Image URL error: $e');
      return null;
    }
  }

  // =====================================================
  // TOKEN MANAGEMENT
  // =====================================================

  static Future<void> setToken(String? token) async {
    _token = token;

    final prefs = await SharedPreferences.getInstance();

    if (token != null) {
      await prefs.setString('auth_token', token);
    } else {
      await prefs.remove('auth_token');
    }
  }

  static String? getToken() => _token;

  static Future<void> clearToken() async {
    _token = null;

    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('auth_token');
  }

  // =====================================================
  // HEADERS
  // =====================================================

  static Map<String, String> _buildHeaders({
    bool includeAuth = true,
  }) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (includeAuth && _token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }

    return headers;
  }

  // =====================================================
  // RESPONSE HANDLER
  // =====================================================

  static dynamic _handleResponse(http.Response response) {
    final statusCode = response.statusCode;
    final body = response.body;

    try {
      final jsonData = jsonDecode(body);

      if (statusCode >= 200 && statusCode < 300) {
        return jsonData;
      }

      String errorMessage = 'Terjadi kesalahan pada server';

      if (jsonData is Map) {
        if (jsonData['message'] != null) {
          errorMessage = jsonData['message'].toString();
        } else if (jsonData['error'] != null) {
          errorMessage = jsonData['error'].toString();
        } else if (jsonData['errors'] is Map) {
          final errors =
              jsonData['errors'] as Map<String, dynamic>;

          if (errors.isNotEmpty) {
            final firstError = errors.values.first;

            if (firstError is List && firstError.isNotEmpty) {
              errorMessage = firstError.first.toString();
            } else {
              errorMessage = firstError.toString();
            }
          }
        }
      }

      throw ApiException(errorMessage, statusCode);
    } on ApiException {
      rethrow;
    } catch (_) {
      if (body.isNotEmpty) {
        throw ApiException(
          'Server error: $body',
          statusCode,
        );
      }

      throw ApiException(
        'Gagal memproses respons server. Status: $statusCode',
        statusCode,
      );
    }
  }

  // =====================================================
  // POST REQUEST
  // =====================================================

  static Future<dynamic> post(
    String endpoint,
    Map<String, dynamic> data, {
    bool includeAuth = true,
  }) async {
    final apiEndpoint = endpoint.startsWith('/api/')
        ? endpoint
        : '/api$endpoint';

    final url = Uri.parse('$baseUrl$apiEndpoint');

    try {
      final response = await http
          .post(
            url,
            headers: _buildHeaders(
              includeAuth: includeAuth,
            ),
            body: jsonEncode(data),
          )
          .timeout(const Duration(seconds: 60));

      return _handleResponse(response);
    } on ApiException {
      rethrow;
    } on http.ClientException catch (e) {
      throw ApiException(
        'Gagal terhubung ke server: ${e.message}',
        0,
      );
    } catch (e) {
      throw ApiException(
        'Gagal terhubung ke server $baseUrl: $e',
        0,
      );
    }
  }

  // =====================================================
  // GET REQUEST
  // =====================================================

  static Future<dynamic> get(
    String endpoint, {
    bool includeAuth = true,
  }) async {
    try {
      if (includeAuth) {
        if (_token == null || _token!.isEmpty) {
          await init();
        }

        if (_token == null || _token!.isEmpty) {
          throw ApiException(
            'Unauthenticated. Silakan login kembali.',
            401,
          );
        }
      }

      final apiEndpoint = endpoint.startsWith('/api/')
          ? endpoint
          : '/api$endpoint';

      final url = Uri.parse('$baseUrl$apiEndpoint');

      final response = await http
          .get(
            url,
            headers: _buildHeaders(
              includeAuth: includeAuth,
            ),
          )
          .timeout(const Duration(seconds: 15));

      return _handleResponse(response);
    } on ApiException {
      rethrow;
    } on http.ClientException catch (e) {
      throw ApiException(
        'Gagal terhubung ke server: ${e.message}',
        0,
      );
    } catch (e) {
      throw ApiException(
        'Gagal terhubung ke server: $e',
        0,
      );
    }
  }

  // =====================================================
  // MULTIPART UPLOAD
  // =====================================================

  static Future<dynamic> postMultipart(
    String endpoint,
    Map<String, dynamic> data,
    String fileField,
    List<int> fileBytes,
    String fileName, {
    bool includeAuth = true,
  }) async {
    try {
      final apiEndpoint = endpoint.startsWith('/api/')
          ? endpoint
          : '/api$endpoint';

      final url = Uri.parse('$baseUrl$apiEndpoint');

      final request = http.MultipartRequest('POST', url);

      final headers = _buildHeaders(
        includeAuth: includeAuth,
      );

      // Jangan menetapkan Content-Type secara manual.
      // MultipartRequest akan membuat boundary sendiri.
      headers.remove('Content-Type');

      request.headers.addAll(headers);

      data.forEach((key, value) {
        if (value != null) {
          request.fields[key] = value.toString();
        }
      });

      request.files.add(
        http.MultipartFile.fromBytes(
          fileField,
          fileBytes,
          filename: fileName,
        ),
      );

      final streamedResponse = await request
          .send()
          .timeout(const Duration(seconds: 60));

      final response = await http.Response.fromStream(
        streamedResponse,
      );

      return _handleResponse(response);
    } on ApiException {
      rethrow;
    } on http.ClientException catch (e) {
      throw ApiException(
        'Gagal mengunggah file: ${e.message}',
        0,
      );
    } catch (e) {
      throw ApiException(
        'Gagal mengunggah file: $e',
        0,
      );
    }
  }
}

// =====================================================
// API EXCEPTION
// =====================================================

class ApiException implements Exception {
  final String message;
  final int statusCode;

  ApiException(this.message, this.statusCode);

  @override
  String toString() => message;
}
