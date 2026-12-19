import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';
import '../services/api_service.dart' show ApiException, ApiService;

class AuthProvider with ChangeNotifier {
  UserModel? _user;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _user != null;

  // false selama aplikasi masih memeriksa sesi tersimpan saat dibuka
  bool _initialized = false;

  bool get initialized => _initialized;

  bool get isProfileCompleted => _user?.profileCompleted ?? false;

  static const String _cachedUserKey = 'cached_user';

  // ============================================================
  // INITIALIZE
  // ============================================================

  Future<void> initialize() async {
    await ApiService.init();

    final token = ApiService.getToken();

    if (token != null) {
      try {
        await getProfile();
      } catch (e) {
        await logout();
      }
    }

    _initialized = true;
    notifyListeners();
  }

  // ============================================================
  // REGISTER
  // ============================================================

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,

    // Nomor telepon pertama
    String? phone,

    // Nomor telepon kedua - opsional
    String? phoneSecondary,

    // Alamat
    required String address,
  }) async {
    _isLoading = true;
    _errorMessage = null;

    notifyListeners();

    try {
      final response = await ApiService.post(
        '/register',
        {
          'name': name,
          'email': email,
          'password': password,
          'password_confirmation': passwordConfirmation,

          if (phone != null && phone.isNotEmpty)
            'phone': phone,

          if (phoneSecondary != null &&
              phoneSecondary.isNotEmpty)
            'phone_secondary': phoneSecondary,

          'address': address,
        },
        includeAuth: false,
      );

      // Backend API return format:
      // {
      //   success: true,
      //   token: "...",
      //   user: {...}
      // }

      if (response['success'] == true &&
          response['token'] != null) {
        await ApiService.setToken(response['token']);
      }

      // Simpan data user
      if (response['user'] != null) {
        _user = UserModel.fromJson(
          response['user'],
        );

        final prefs =
            await SharedPreferences.getInstance();

        await prefs.setString(
          _cachedUserKey,
          jsonEncode(_user!.toJson()),
        );
      }

      _isLoading = false;
      notifyListeners();

      return response['success'] == true;
    } catch (e) {
      _isLoading = false;

      if (e is ApiException) {
        _errorMessage = e.message;
      } else {
        _errorMessage =
            e.toString().replaceAll(
                  'ApiException: ',
                  '',
                );
      }

      notifyListeners();

      return false;
    }
  }

  // ============================================================
  // LOGIN
  // ============================================================

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;

    notifyListeners();

    try {
      final response = await ApiService.post(
        '/login',
        {
          'email': email,
          'password': password,
        },
        includeAuth: false,
      );

      if (response['success'] == true &&
          response['token'] != null) {
        await ApiService.setToken(response['token']);
      }

      if (response['user'] != null) {
        _user = UserModel.fromJson(
          response['user'],
        );

        final prefs =
            await SharedPreferences.getInstance();

        await prefs.setString(
          _cachedUserKey,
          jsonEncode(_user!.toJson()),
        );
      }

      _isLoading = false;
      notifyListeners();

      return response['success'] == true;
    } catch (e) {
      _isLoading = false;

      if (e is ApiException) {
        _errorMessage = e.message;
      } else {
        _errorMessage =
            e.toString().replaceAll(
                  'ApiException: ',
                  '',
                );
      }

      notifyListeners();

      return false;
    }
  }

  // ============================================================
  // PROFILE SETUP
  // ============================================================

  Future<bool> setupProfile({
    required String fullName,
    required String phone,
    required String address,
    required String location,
  }) async {
    _isLoading = true;
    _errorMessage = null;

    notifyListeners();

    try {
      final response = await ApiService.post(
        '/profile/setup',
        {
          'full_name': fullName,
          'phone': phone,
          'address': address,
          'location': location,
        },
      );

      await getProfile();

      _isLoading = false;
      notifyListeners();

      return response['success'] == true;
    } catch (e) {
      _isLoading = false;

      if (e is ApiException) {
        _errorMessage = e.message;
      } else {
        _errorMessage =
            e.toString().replaceAll(
                  'ApiException: ',
                  '',
                );
      }

      notifyListeners();

      return false;
    }
  }

  // ============================================================
  // UPDATE PROFILE
  // ============================================================

  Future<bool> updateProfile({
    required String fullName,
    required String phone,
    required String address,
    required String location,
  }) async {
    _isLoading = true;
    _errorMessage = null;

    notifyListeners();

    try {
      final response = await ApiService.post(
        '/profile/update',
        {
          'full_name': fullName,
          'phone': phone,
          'address': address,
          'location': location,
        },
      );

      await getProfile();

      _isLoading = false;
      notifyListeners();

      return response['success'] == true;
    } catch (e) {
      _isLoading = false;

      if (e is ApiException) {
        _errorMessage = e.message;
      } else {
        _errorMessage =
            e.toString().replaceAll(
                  'ApiException: ',
                  '',
                );
      }

      notifyListeners();

      return false;
    }
  }


  // ============================================================
  // UPLOAD PROFILE PHOTO
  // ============================================================

  Future<bool> uploadProfilePhoto({
    required List<int> fileBytes,
    required String fileName,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await ApiService.postMultipart(
        '/profile/photo',
        const {},
        'profile_photo',
        fileBytes,
        fileName,
      );

      final userJson = response['user'];
      if (userJson is Map<String, dynamic>) {
        _user = UserModel.fromJson(userJson);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_cachedUserKey, jsonEncode(_user!.toJson()));
      } else {
        await getProfile();
      }

      _isLoading = false;
      notifyListeners();
      return response['success'] == true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e is ApiException
          ? e.message
          : e.toString().replaceAll('ApiException: ', '');
      notifyListeners();
      return false;
    }
  }

  // ============================================================
  // GET PROFILE
  // ============================================================

  Future<void> getProfile() async {
    try {
      final response =
          await ApiService.get('/profile');

      if (response['success'] == true &&
          response['user'] != null) {
        _user = UserModel.fromJson(
          response['user'],
        );

        final prefs =
            await SharedPreferences.getInstance();

        await prefs.setString(
          _cachedUserKey,
          jsonEncode(_user!.toJson()),
        );
      }

      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      if (e is ApiException) {
        if (e.statusCode == 0) {
          // Server tidak dapat dihubungi.
          // Gunakan data profil yang tersimpan.

          final prefs =
              await SharedPreferences.getInstance();

          final cached =
              prefs.getString(_cachedUserKey);

          if (cached != null) {
            try {
              _user = UserModel.fromJson(
                jsonDecode(cached)
                    as Map<String, dynamic>,
              );
            } catch (_) {}
          }
        } else if (e.statusCode == 401 || e.statusCode == 403) {
          // Token tidak valid.

          _user = null;

          await ApiService.clearToken();

          final prefs =
              await SharedPreferences.getInstance();

          await prefs.remove(_cachedUserKey);
        }
      }

      _errorMessage =
          e.toString().replaceAll(
                'ApiException: ',
                '',
              );

      notifyListeners();
    }
  }

  // ============================================================
  // LOGOUT
  // ============================================================

  Future<void> logout() async {
    _user = null;
    _errorMessage = null;

    await ApiService.clearToken();

    final prefs =
        await SharedPreferences.getInstance();

    await prefs.remove(_cachedUserKey);

    notifyListeners();
  }

  // ============================================================
  // UPDATE PASSWORD
  // ============================================================

  Future<bool> updatePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    _isLoading = true;
    _errorMessage = null;

    notifyListeners();

    try {
      final response = await ApiService.post(
        '/profile/password',
        {
          'current_password': currentPassword,
          'password': newPassword,
          'password_confirmation':
              newPasswordConfirmation,
        },
      );

      _isLoading = false;
      notifyListeners();

      return response['success'] == true;
    } catch (e) {
      _isLoading = false;

      if (e is ApiException) {
        _errorMessage = e.message;
      } else {
        _errorMessage =
            e.toString().replaceAll(
                  'ApiException: ',
                  '',
                );
      }

      notifyListeners();

      return false;
    }
  }

  // ============================================================
  // CLEAR ERROR
  // ============================================================

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}