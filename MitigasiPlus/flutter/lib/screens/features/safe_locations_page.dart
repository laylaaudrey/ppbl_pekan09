import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/brand_title.dart';
import '../../theme/app_theme.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import '../../services/api_service.dart';
import '../../services/cache_service.dart';
import '../../widgets/offline_banner.dart';
import '../../services/offline_service.dart';
import '../../models/safe_location_model.dart';
import 'safe_location_detail_page.dart';
import '../../utils/distance_helper.dart';

class SafeLocationsPage extends StatefulWidget {
  const SafeLocationsPage({super.key});

  @override
  State<SafeLocationsPage> createState() => _SafeLocationsPageState();
}

class _SafeLocationsPageState extends State<SafeLocationsPage>
    with SingleTickerProviderStateMixin {
  List<SafeLocationModel> _allLocations = [];
  List<SafeLocationModel> _filteredLocations = [];
  bool _isLoading = true;
  String? _errorMessage;
  bool _isOffline = false;
  late TabController _tabController;
  Position? _currentPosition;

  // Posisi untuk jarak/peta/navigasi (SOS tetap memakai _currentPosition asli)
  double? get _originLat => _currentPosition == null
      ? null
      : (DistanceHelper.useDummyLocation
            ? DistanceHelper.dummyLat
            : _currentPosition!.latitude);
  double? get _originLng => _currentPosition == null
      ? null
      : (DistanceHelper.useDummyLocation
            ? DistanceHelper.dummyLng
            : _currentPosition!.longitude);
  final MapController _mapController = MapController();

  // Search and Filter
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedType; // 'indoor', 'outdoor', or null for all
  bool _sortByDistance = true;

  // SOS
  bool _isSendingSos = false;
  static const int _cooldownSeconds = 60;
  DateTime? _lastSosTime;
  int _remainingCooldown = 0;
  Timer? _cooldownTimer;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      // Initialize map when switching to map tab
      if (_tabController.index == 1 && _filteredLocations.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _centerMapOnLocations();
          }
        });
      }
    });
    _initializePage();
    _loadLastSosTime();
    _startCooldownTimer();
  }

  void _centerMapOnLocations() {
    // SELALU ke Palu - SAMA PERSIS dengan web
    _mapController.move(
      const LatLng(-0.8917, 119.8707), // Koordinat Palu sama dengan web
      12.0, // Zoom 12 sama dengan web
    );
  }

  Future<void> _initializePage() async {
    // Ensure token is loaded first
    await ApiService.init();
    // Load locations first (sequential, not parallel to avoid race condition)
    await _loadLocations();
    // SELALU initialize map to Palu (sama seperti web) - TIDAK menggunakan lokasi user
    if (_tabController.index == 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _mapController.move(
            const LatLng(-0.8917, 119.8707), // Koordinat Palu sama dengan web
            12.0, // Zoom 12 sama dengan web
          );
        }
      });
    }
    // Get current location hanya untuk menghitung jarak, TIDAK untuk center map
    _getCurrentLocation();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _mapController.dispose();
    _searchController.dispose();
    _cooldownTimer?.cancel();
    super.dispose();
  }

  // SOS Functions
  Future<void> _loadLastSosTime() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final userId = context.read<AuthProvider>().user?.id;
    final lastSosTimestamp = prefs.getInt('last_sos_timestamp_${ApiService.baseUrl}_$userId');
    if (lastSosTimestamp != null) {
      setState(() {
        _lastSosTime = DateTime.fromMillisecondsSinceEpoch(lastSosTimestamp);
        _updateCooldown();
      });
    }
  }

  void _updateCooldown() {
    if (_lastSosTime == null) {
      _remainingCooldown = 0;
      return;
    }

    final now = DateTime.now();
    final difference = now.difference(_lastSosTime!);
    final remaining = _cooldownSeconds - difference.inSeconds;

    setState(() {
      _remainingCooldown = remaining > 0 ? remaining : 0;
    });
  }

  void _startCooldownTimer() {
    _cooldownTimer?.cancel();
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        _updateCooldown();
        if (_remainingCooldown <= 0) {
          timer.cancel();
        }
      }
    });
  }

  bool get _canSendSos {
    return _remainingCooldown <= 0;
  }

  // Pastikan GPS aktif, izin diberikan, dan posisi terbaru tersedia
  Future<bool> _ensureLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (!serviceEnabled ||
        permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return false;
    }
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 20),
      );
      if (!mounted) return false;
      setState(() => _currentPosition = position);
      _calculateDistances();
      _applyFilters();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _sendSos() async {
    if (!_canSendSos) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Tunggu $_remainingCooldown detik sebelum mengirim SOS lagi.',
          ),
          backgroundColor: Colors.orange,
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    if (!await _ensureLocation()) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Aktifkan location untuk fungsi SOS'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    if (!mounted) return;

    final userId = context.read<AuthProvider>().user?.id;
    if (userId == null || userId <= 0) return;
    // Detail SOS: jenis kejadian wajib; keterangan wajib hanya jika Lainnya.
    final sosDetails = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => const _SosDetailsDialog(),
    );
    if (!mounted || sosDetails == null ||
        context.read<AuthProvider>().user?.id != userId) return;

    setState(() {
      _isSendingSos = true;
    });

    try {
      final address =
          '${_currentPosition!.latitude.toStringAsFixed(6)}, ${_currentPosition!.longitude.toStringAsFixed(6)}';
      final result = await OfflineService.sendSos(
        userId: userId,
        lat: _currentPosition!.latitude,
        lng: _currentPosition!.longitude,
        address: address,
        disasterType: sosDetails['type']!,
        description: sosDetails['description'],
      );

      if (!mounted) return;

      setState(() {
        _isSendingSos = false;
      });

      if (result['success'] == true) {
        // Save last SOS time
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt(
          'last_sos_timestamp_${ApiService.baseUrl}_$userId',
          DateTime.now().millisecondsSinceEpoch,
        );
        if (!mounted) return;

        setState(() {
          _lastSosTime = DateTime.now();
          _updateCooldown();
        });
        _startCooldownTimer();

        // Show success message
        if (!mounted) return;
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Row(
              children: [
                Icon(result['offline'] == true ? Icons.wifi_off : Icons.check_circle,
                    color: result['offline'] == true ? Colors.orange.shade800 : Colors.green.shade700),
                const SizedBox(width: 8),
                Expanded(child: Text(result['offline'] == true ? 'SOS Belum Terkonfirmasi' : 'SOS Diterima Server')),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(result['message'] ?? 'SOS berhasil dikirim'),
                if (result['offline'] == true) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.orange.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Colors.orange.shade700,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Pengiriman ulang memerlukan aplikasi aktif, akun yang sama, dan koneksi. Jangan mengandalkan antrean ini sebagai jaminan pertolongan.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.orange.shade900,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Gagal mengirim SOS'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSendingSos = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Terjadi kesalahan: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _getCurrentLocation() async {
    // Skip if already have location
    if (_currentPosition != null) return;
    try {
      // Check permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return;
      }

      // Get current position
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _currentPosition = position;
      });

      // Calculate distances and sort
      _calculateDistances();
      _applyFilters();

      // TIDAK center map ke lokasi user - tetap di Palu
      // Lokasi user hanya digunakan untuk menghitung jarak
    } catch (e) {
      // Silently fail - location is optional
    }
  }

  void _calculateDistances() {
    if (_currentPosition == null) return;

    setState(() {
      _allLocations = _allLocations.map((location) {
        final distance = DistanceHelper.calculateDistance(
          _originLat!,
          _originLng!,
          location.lat,
          location.lng,
        );
        return SafeLocationModel(
          id: location.id,
          name: location.name,
          address: location.address,
          type: location.type,
          lat: location.lat,
          lng: location.lng,
          note: location.note,
          distance: distance,
        );
      }).toList();
    });
  }

  void _applyFilters() {
    setState(() {
      _filteredLocations = _allLocations.where((location) {
        // Search filter
        final matchesSearch =
            _searchQuery.isEmpty ||
            location.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            (location.address?.toLowerCase().contains(
                  _searchQuery.toLowerCase(),
                ) ??
                false);

        // Type filter
        final matchesType =
            _selectedType == null || location.type == _selectedType;

        return matchesSearch && matchesType;
      }).toList();

      // Sort by distance if enabled and user location is available
      if (_sortByDistance && _currentPosition != null) {
        _filteredLocations.sort((a, b) {
          final distA = a.distance ?? double.infinity;
          final distB = b.distance ?? double.infinity;
          return distA.compareTo(distB);
        });
      } else {
        // Sort by name
        _filteredLocations.sort((a, b) => a.name.compareTo(b.name));
      }
    });
  }

  Future<void> _loadLocations() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Token sudah di-load di _initializePage, langsung panggil API
      // ApiService.get() akan handle token check secara internal
      final result = await CacheService.get('/safe-locations', includeAuth: false);
      final response = result.data;
      _isOffline = result.fromCache;

      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> locationsData = response['data'] as List<dynamic>;
        setState(() {
          _allLocations = locationsData
              .map(
                (json) =>
                    SafeLocationModel.fromJson(json as Map<String, dynamic>),
              )
              .toList();
          _isLoading = false;
        });

        // Calculate distances if user location is available
        if (_currentPosition != null) {
          _calculateDistances();
        }

        _applyFilters();

        // SELALU center map ke Palu - SAMA PERSIS dengan web
        if (_tabController.index == 1) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              // SELALU ke Palu, tidak menggunakan lokasi user
              _mapController.move(
                const LatLng(
                  -0.8917,
                  119.8707,
                ), // Koordinat Palu sama dengan web
                12.0, // Zoom 12 sama dengan web
              );
            }
          });
        }
      } else {
        setState(() {
          _errorMessage = 'Gagal memuat lokasi aman';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = CacheService.errorText(e);
        _isLoading = false;
      });
    }
  }

  Future<void> _openInMaps(
    SafeLocationModel location, {
    bool navigate = false,
  }) async {
    final String url;
    if (navigate && _currentPosition != null) {
      // Navigate from current location to destination
      url =
          'https://www.google.com/maps/dir/?api=1&origin=$_originLat,$_originLng&destination=${location.lat},${location.lng}';
    } else {
      // Just show location
      url =
          'https://www.google.com/maps/search/?api=1&query=${location.lat},${location.lng}';
    }

    final uri = Uri.parse(url);

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Tidak dapat membuka aplikasi Maps')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal membuka Maps: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const BrandTitle(),
        actions: [
          // SOS Button
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ElevatedButton.icon(
              onPressed: (_isSendingSos || !_canSendSos) ? null : _sendSos,
              icon: _isSendingSos
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Icon(_canSendSos ? Icons.emergency : Icons.timer_outlined),
              label: Text(_canSendSos ? 'SOS' : '$_remainingCooldown'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _canSendSos
                    ? AppColors.danger
                    : AppColors.textMuted,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Daftar'),
            Tab(text: 'Peta'),
          ],
        ),
      ),
      body: Column(
        children: [
          if (_isOffline) const OfflineBanner(),
          // Search and Filter Bar
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.white,
            child: Column(
              children: [
                // Search Bar
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Cari lokasi...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                              });
                              _applyFilters();
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: AppColors.surfaceMuted,
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                    _applyFilters();
                  },
                ),
                const SizedBox(height: 8),
                // Filter Row
                Row(
                  children: [
                    // Type Filter
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            FilterChip(
                              label: const Text('Semua'),
                              selected: _selectedType == null,
                              onSelected: (selected) {
                                if (selected) {
                                  setState(() {
                                    _selectedType = null;
                                  });
                                  _applyFilters();
                                }
                              },
                            ),
                            const SizedBox(width: 8),
                            FilterChip(
                              label: const Text('Dalam Ruangan'),
                              selected: _selectedType == 'indoor',
                              onSelected: (selected) {
                                setState(() {
                                  _selectedType = selected ? 'indoor' : null;
                                });
                                _applyFilters();
                              },
                            ),
                            const SizedBox(width: 8),
                            FilterChip(
                              label: const Text('Luar Ruangan'),
                              selected: _selectedType == 'outdoor',
                              onSelected: (selected) {
                                setState(() {
                                  _selectedType = selected ? 'outdoor' : null;
                                });
                                _applyFilters();
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Sort Toggle
                    if (_currentPosition != null)
                      IconButton(
                        icon: Icon(
                          _sortByDistance ? Icons.sort_by_alpha : Icons.near_me,
                          color: _sortByDistance
                              ? AppColors.primary
                              : Colors.grey,
                        ),
                        onPressed: () {
                          setState(() {
                            _sortByDistance = !_sortByDistance;
                          });
                          _applyFilters();
                        },
                        tooltip: _sortByDistance
                            ? 'Urutkan berdasarkan nama'
                            : 'Urutkan berdasarkan jarak',
                      ),
                  ],
                ),
              ],
            ),
          ),
          // Content
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                await _loadLocations();
                await _getCurrentLocation();
              },
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _errorMessage != null
                  ? _buildErrorState()
                  : TabBarView(
                      controller: _tabController,
                      children: [_buildLocationsList(), _buildMapView()],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              style: TextStyle(color: AppColors.textMuted),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                _loadLocations();
                _getCurrentLocation();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationsList() {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Use 2-column layout for wider screens (tablet), single column for mobile
        final isWideScreen = constraints.maxWidth > 600;

        if (isWideScreen) {
          // 2-column layout: Daftar Lokasi Aman
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Daftar Lokasi Aman (full width)
              Expanded(
                child: _filteredLocations.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(16),
                        child: _buildEmptyStateForList(),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _filteredLocations.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: _buildLocationCard(
                              _filteredLocations[index],
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        } else {
          // Single column layout for mobile
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Locations List
              if (_filteredLocations.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: _buildEmptyStateForList(),
                )
              else
                ..._filteredLocations.map(
                  (location) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _buildLocationCard(location),
                  ),
                ),
            ],
          );
        }
      },
    );
  }

  Widget _buildEmptyStateForList() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.location_off, size: 64, color: AppColors.textSubtle),
            const SizedBox(height: 16),
            Text(
              _searchQuery.isNotEmpty || _selectedType != null
                  ? 'Tidak ada lokasi yang sesuai'
                  : 'Tidak ada informasi kebencanaan saat ini',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 8),
            if (_searchQuery.isEmpty && _selectedType == null)
              Text(
                'Lokasi evakuasi dan titik kumpul akan muncul di sini',
                style: TextStyle(color: AppColors.textSubtle),
                textAlign: TextAlign.center,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationCard(SafeLocationModel location) {
    final locationIndex = _filteredLocations.indexOf(location);
    final isNearest =
        _currentPosition != null &&
        _sortByDistance &&
        location.distance != null &&
        locationIndex == 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isNearest
            ? BorderSide(color: Colors.green.shade400, width: 1.5)
            : const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SafeLocationDetailPage(
                location: location,
                userLat: _originLat,
                userLng: _originLng,
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: location.type == 'indoor'
                          ? AppColors.primaryTint
                          : Colors.green.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      location.type == 'indoor' ? Icons.home : Icons.park,
                      color: location.type == 'indoor'
                          ? AppColors.primary
                          : Colors.green.shade700,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                location.name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.text,
                                ),
                              ),
                            ),
                            if (isNearest)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.near_me,
                                      size: 14,
                                      color: Colors.green.shade700,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Terdekat',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.green.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              location.typeLabel,
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColors.textMuted,
                              ),
                            ),
                            if (location.distance != null) ...[
                              const SizedBox(width: 8),
                              Icon(
                                Icons.straighten,
                                size: 14,
                                color: AppColors.textMuted,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                location.formattedDistance,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (location.address != null) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(
                      Icons.location_on,
                      size: 16,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        location.address!,
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              // Coordinates row
              Row(
                children: [
                  Icon(Icons.map, size: 16, color: AppColors.textMuted),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      '${location.lat.toStringAsFixed(6)}, ${location.lng.toStringAsFixed(6)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Action buttons row
              Row(
                children: [
                  if (_currentPosition != null)
                    Expanded(
                      child: TextButton.icon(
                        onPressed: () => _openInMaps(location, navigate: true),
                        icon: const Icon(Icons.directions, size: 18),
                        label: const Text('Navigasi'),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.green.shade700,
                        ),
                      ),
                    ),
                  if (_currentPosition != null) const SizedBox(width: 8),
                  Expanded(
                    child: TextButton.icon(
                      onPressed: () => _openInMaps(location),
                      icon: const Icon(Icons.map, size: 18),
                      label: const Text('Lihat Maps'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              if (location.note != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 16,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          location.note!,
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMapView() {
    // SELALU default ke Palu seperti web: [-0.8917, 119.8707], zoom 12
    // Tidak menggunakan lokasi user, selalu ke Palu
    const LatLng center = LatLng(-0.8917, 119.8707);
    const double initialZoom = 12.0;

    return SizedBox.expand(
      child: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: center,
              initialZoom: initialZoom,
              minZoom: 10.0,
              maxZoom: 19.0,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.mitigasiplus.app',
                maxZoom: 19,
                retinaMode: true,
              ),
              MarkerLayer(
                markers: [
                  // User location marker
                  if (_currentPosition != null)
                    Marker(
                      point: LatLng(_originLat!, _originLng!),
                      width: 40,
                      height: 40,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                        child: const Icon(
                          Icons.person,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  // Safe location markers
                  ..._filteredLocations.asMap().entries.map((entry) {
                    final index = entry.key;
                    final location = entry.value;
                    final isNearest =
                        _currentPosition != null &&
                        _sortByDistance &&
                        location.distance != null &&
                        index == 0;

                    return Marker(
                      point: LatLng(location.lat, location.lng),
                      width: isNearest ? 60 : 50,
                      height: isNearest ? 60 : 50,
                      child: GestureDetector(
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Row(
                                children: [
                                  Expanded(child: Text(location.name)),
                                  if (isNearest)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.green.shade100,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        'Terdekat',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Colors.green.shade700,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Tipe: ${location.typeLabel}'),
                                  if (location.address != null)
                                    Text('Alamat: ${location.address}'),
                                  if (location.distance != null)
                                    Text(
                                      'Jarak: ${location.formattedDistance}',
                                    ),
                                  const SizedBox(height: 12),
                                  if (_currentPosition != null)
                                    ElevatedButton.icon(
                                      onPressed: () {
                                        Navigator.pop(context);
                                        _openInMaps(location, navigate: true);
                                      },
                                      icon: const Icon(Icons.directions),
                                      label: const Text('Navigasi ke Lokasi'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green.shade700,
                                        foregroundColor: Colors.white,
                                      ),
                                    ),
                                  const SizedBox(height: 8),
                                  ElevatedButton.icon(
                                    onPressed: () {
                                      Navigator.pop(context);
                                      _openInMaps(location);
                                    },
                                    icon: const Icon(Icons.map),
                                    label: const Text('Lihat di Maps'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      foregroundColor: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Tutup'),
                                ),
                              ],
                            ),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: isNearest
                                ? Colors.green.shade700
                                : (location.type == 'indoor'
                                      ? AppColors.primary
                                      : Colors.green.shade700),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isNearest ? Colors.yellow : Colors.white,
                              width: isNearest ? 4 : 3,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.12),
                                blurRadius: 6,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                          child: Icon(
                            location.type == 'indoor' ? Icons.home : Icons.park,
                            color: Colors.white,
                            size: isNearest ? 28 : 24,
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ],
          ),
          // Attribution untuk OpenStreetMap
          RichAttributionWidget(
            alignment: AttributionAlignment.bottomRight,
            attributions: [
              TextSourceAttribution(
                'OpenStreetMap contributors',
                onTap: () => _launchUrl('https://openstreetmap.org/copyright'),
              ),
            ],
          ),
          // Zoom controls overlay
          Positioned(
            right: 16,
            top: 16,
            child: Column(
              children: [
                FloatingActionButton.small(
                  heroTag: 'zoom_in',
                  backgroundColor: AppColors.background,
                  onPressed: () {
                    final currentZoom = _mapController.camera.zoom;
                    _mapController.move(
                      _mapController.camera.center,
                      currentZoom + 1,
                    );
                  },
                  child: const Icon(Icons.add, color: AppColors.text),
                ),
                const SizedBox(height: 8),
                FloatingActionButton.small(
                  heroTag: 'zoom_out',
                  backgroundColor: AppColors.background,
                  onPressed: () {
                    final currentZoom = _mapController.camera.zoom;
                    _mapController.move(
                      _mapController.camera.center,
                      currentZoom - 1,
                    );
                  },
                  child: const Icon(Icons.remove, color: AppColors.text),
                ),
                const SizedBox(height: 8),
                if (_currentPosition != null)
                  FloatingActionButton.small(
                    heroTag: 'my_location',
                    backgroundColor: AppColors.primary,
                    onPressed: () {
                      _mapController.move(
                        LatLng(_originLat!, _originLng!),
                        15.0,
                      );
                    },
                    child: const Icon(Icons.my_location, color: Colors.white),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _launchUrl(String urlString) async {
    final uri = Uri.parse(urlString);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}


class _SosDetailsDialog extends StatefulWidget {
  const _SosDetailsDialog();

  @override
  State<_SosDetailsDialog> createState() => _SosDetailsDialogState();
}

class _SosDetailsDialogState extends State<_SosDetailsDialog> {
  static const types = [
    'Banjir', 'Gempa bumi', 'Tanah longsor', 'Kebakaran',
    'Angin kencang / puting beliung', 'Kecelakaan',
    'Kondisi medis darurat', 'Lainnya',
  ];
  final _form = GlobalKey<FormState>();
  final _description = TextEditingController();
  String? _type;

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Row(children: [
      Icon(Icons.warning_amber_rounded, color: AppColors.danger),
      SizedBox(width: 8),
      Expanded(child: Text('Detail Keadaan Darurat')),
    ]),
    content: SingleChildScrollView(child: Form(
      key: _form,
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text('Gunakan SOS hanya saat darurat. Koordinat GPS akan ikut dikirim.'),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          value: _type,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Jenis kejadian'),
          items: types.map((type) => DropdownMenuItem(value: type, child: Text(type, overflow: TextOverflow.ellipsis))).toList(),
          onChanged: (value) => setState(() => _type = value),
          validator: (value) => value == null ? 'Pilih jenis kejadian' : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _description,
          decoration: InputDecoration(labelText: _type == 'Lainnya' ? 'Jelaskan keadaan darurat' : 'Keterangan tambahan (opsional)'),
          maxLines: 3,
          maxLength: 500,
          validator: (value) => _type == 'Lainnya' && (value ?? '').trim().isEmpty ? 'Keterangan wajib diisi' : null,
        ),
      ]),
    )),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
      ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger, foregroundColor: Colors.white),
        onPressed: () {
          if (_form.currentState!.validate()) {
            Navigator.pop(context, {'type': _type!, 'description': _description.text.trim()});
          }
        },
        child: const Text('Kirim SOS'),
      ),
    ],
  );
}
