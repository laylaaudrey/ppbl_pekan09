import 'dart:async';
import 'package:flutter/material.dart';
import '../widgets/brand_title.dart';
import '../theme/app_theme.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../services/cache_service.dart';
import '../models/news_model.dart';
import '../models/weather_model.dart';
import 'auth/login_page.dart';
import 'features/safe_locations_page.dart';
import 'features/news_detail_page.dart';
import 'features/notifications_page.dart';
import 'features/my_reports_page.dart';
import 'main_navigation.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  List<NewsModel> _newsList = [];
  bool _isLoadingNews = true;
  String? _newsError;
  
  WeatherModel? _weather;
  bool _isLoadingWeather = true;
  String? _weatherError;

  int _unreadNotifications = 0;
  Timer? _notificationTimer;

  @override
  void initState() {
    super.initState();
    _loadNews();
    _loadWeather();
    _loadUnreadNotifications();
    _reportLocation();
    // Cek notifikasi baru secara berkala selama dashboard terbuka
    _notificationTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _loadUnreadNotifications(),
    );
  }

  @override
  void dispose() {
    _notificationTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadUnreadNotifications() async {
    try {
      final response = await ApiService.get('/notifications');
      if (!mounted) return;
      setState(() {
        _unreadNotifications = (response['unread'] as int?) ?? 0;
      });
    } catch (_) {
      // offline / belum login: biarkan badge apa adanya
    }
  }

  // Kirim lokasi terakhir ke server agar bisa menerima notifikasi lokasi aman baru di sekitar
  Future<void> _reportLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return;
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return;
      }
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low,
      );
      await ApiService.post('/location', {
        'latitude': position.latitude,
        'longitude': position.longitude,
      });
    } catch (_) {
      // lokasi bersifat opsional
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Refresh news when returning to dashboard
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadNews();
    });
  }

  Future<void> _loadNews() async {
    if (!mounted) return;
    setState(() {
      _isLoadingNews = true;
      _newsError = null;
    });

    try {
      final result = await CacheService.get('/berita', includeAuth: false);
      final response = result.data;
      if (!mounted) return;
      
      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> newsData = response['data'] as List<dynamic>;
        setState(() {
          _newsList = newsData
              .map((json) => NewsModel.fromJson(json as Map<String, dynamic>))
              .where((news) => news.status == 'published')
              .toList();
          _isLoadingNews = false;
        });
      } else {
        setState(() {
          _newsError = CacheService.offlineMessage;
          _isLoadingNews = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _newsError = CacheService.errorText(e);
        _isLoadingNews = false;
      });
    }
  }

  Future<void> _loadWeather() async {
    if (!mounted) return;
    setState(() {
      _isLoadingWeather = true;
      _weatherError = null;
    });

    try {
      final response = await ApiService.get('/weather');
      if (!mounted) return;
      
      if (response['success'] == true && response['data'] != null) {
        setState(() {
          _weather = WeatherModel.fromJson(response['data'] as Map<String, dynamic>);
          _isLoadingWeather = false;
        });
      } else {
        setState(() {
          _weatherError = response['message'] ?? 'Gagal memuat data cuaca';
          _isLoadingWeather = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _weatherError = 'Gagal memuat data cuaca: ${e.toString().replaceAll('ApiException: ', '')}';
        _isLoadingWeather = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final userName = authProvider.user?.fullName ?? 
                     authProvider.user?.name ?? 
                     'Pengguna';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const BrandTitle(),
        actions: [
          IconButton(
            tooltip: 'Notifikasi',
            icon: Badge(
              isLabelVisible: _unreadNotifications > 0,
              label: Text('$_unreadNotifications'),
              child: const Icon(Icons.notifications_outlined),
            ),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const NotificationsPage()),
              );
              _loadUnreadNotifications();
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: IconButton(
              tooltip: 'Profil ${authProvider.user?.roleLabel ?? ''}',
              icon: CircleAvatar(
                radius: 15,
                backgroundColor: AppColors.primaryTint,
                backgroundImage: ApiService.resolveImageUrl(
                          authProvider.user?.profilePhotoUrl) !=
                      null
                    ? NetworkImage(ApiService.resolveImageUrl(
                        authProvider.user?.profilePhotoUrl)!)
                    : null,
                child: ApiService.resolveImageUrl(
                          authProvider.user?.profilePhotoUrl) ==
                      null
                    ? const Icon(Icons.person, size: 18, color: AppColors.primary)
                    : null,
              ),
              onPressed: () => MainNavigation.changeTab(context, 4),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authProvider.logout();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginPage()),
                  (route) => false,
                );
              }
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Salam (singkat, tanpa panel terpisah)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Halo, $userName',
                      style: const TextStyle(
                        fontSize: 24,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.4,
                        color: AppColors.text,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Apa yang ingin Anda lakukan hari ini?',
                      style: TextStyle(fontSize: 14, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
            ),

            // Content
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  await Future.wait([
                    _loadNews(),
                    _loadWeather(),
                  ]);
                },
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Akses cepat: SOS paling atas
                      _buildQuickAccessSection(context),
                      const SizedBox(height: 28),

                      // Informasi terkini
                      _buildNewsSection(context),
                      const SizedBox(height: 28),

                      // Cuaca (ringkas)
                      _buildWeatherSection(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildQuickAccessSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // SOS: satu-satunya elemen berwarna merah di halaman
        Material(
          color: AppColors.danger,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SafeLocationsPage()),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.emergency, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SOS / Darurat',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Kirim lokasi Anda ke BPBD Kota Palu',
                          style: TextStyle(color: Colors.white, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.white),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildQuickAccessButton(
                icon: Icons.edit_note,
                label: 'Lapor Bencana',
                onTap: () => MainNavigation.changeTab(context, 1),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildQuickAccessButton(
                icon: Icons.menu_book_outlined,
                label: 'Mitigasi',
                onTap: () => MainNavigation.changeTab(context, 2),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildQuickAccessButton(
                icon: Icons.location_on_outlined,
                label: 'Lokasi Aman',
                onTap: () => MainNavigation.changeTab(context, 3),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Material(
          borderRadius: BorderRadius.circular(14),
          color: AppColors.primarySoft,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const MyReportsPage())),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              child: Row(children: [
                Icon(Icons.fact_check_outlined, color: AppColors.primary),
                SizedBox(width: 10),
                Expanded(child: Text('Laporan Saya • Status, penolakan, dan revisi',
                  style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 12))),
                Icon(Icons.chevron_right_rounded, color: AppColors.primary),
              ]),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickAccessButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppColors.primary, size: 24),
              ),
              const SizedBox(height: 10),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNewsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: Row(
              children: [
                Icon(Icons.newspaper, color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                const Flexible(child: Text(
                  'Informasi Kebencanaan Terkini',
                  maxLines: 2,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                )),
              ],
            )),
            if (_newsList.isNotEmpty)
              TextButton(
                onPressed: () {
                  // Change to Lapor Bencana tab (index 1) in MainNavigation
                  MainNavigation.changeTab(context, 1);
                },
                child: Text(
                  'Lihat Semua →',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 14,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (_isLoadingNews)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(20.0),
              child: CircularProgressIndicator(),
            ),
          )
        else if (_newsError != null)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.red.shade200),
            ),
            child: Row(
              children: [
                Icon(Icons.error_outline, color: AppColors.danger),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _newsError!,
                    style: TextStyle(color: AppColors.danger),
                  ),
                ),
                TextButton(
                  onPressed: _loadNews,
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          )
        else if (_newsList.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Center(
              child: Column(
                children: [
                  Icon(Icons.newspaper_outlined, size: 48, color: AppColors.textSubtle),
                  const SizedBox(height: 12),
                  Text(
                    'Tidak ada informasi kebencanaan saat ini',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          ..._newsList.take(3).map((news) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildNewsCard(news: news),
              )),
      ],
    );
  }

  // Kartu berita ringkas, selaras dengan daftar berita (foto kiri, informasi kanan).
  Widget _buildNewsCard({required NewsModel news}) {
    return InkWell(
      onTap: () => Navigator.push(context,
        MaterialPageRoute(builder: (_) => NewsDetailPage(news: news))),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 105,
              height: 103,
              child: news.photoPath != null
                  ? Image.network(news.photoPath!, fit: BoxFit.cover,
                      webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                      errorBuilder: (_, __, ___) => _noNewsPhoto())
                  : _noNewsPhoto(),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: SizedBox(
            height: 103,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(news.category.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(news.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.text)),
              const SizedBox(height: 5),
              Text(news.content, maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
              const Spacer(),
              Text('${news.formattedDate} · ${news.author.role}', maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10, color: AppColors.textSubtle)),
            ]),
          )),
        ]),
      ),
    );
  }

  Widget _noNewsPhoto() => Container(
      color: AppColors.primarySoft,
      alignment: Alignment.center,
      child: const Icon(Icons.newspaper_outlined, color: AppColors.primary, size: 32));

  Widget _buildWeatherSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Icons.wb_cloudy, color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                const Text(
                  'Cuaca di Kota Palu',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
              ],
            ),
            if (_weather != null)
              IconButton(
                icon: const Icon(Icons.refresh, size: 20),
                onPressed: _loadWeather,
                tooltip: 'Refresh cuaca',
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (_isLoadingWeather)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.primaryBorder),
            ),
            child: const Center(
              child: CircularProgressIndicator(),
            ),
          )
        else if (_weatherError != null)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.red.shade200),
            ),
            child: Row(
              children: [
                Icon(Icons.error_outline, color: AppColors.danger),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _weatherError!,
                    style: TextStyle(color: AppColors.danger, fontSize: 14),
                  ),
                ),
                TextButton(
                  onPressed: _loadWeather,
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          )
        else if (_weather != null)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(
                      _weather!.conditionIcon,
                      size: 36,
                      color: Colors.orange.shade700,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${_formatTemperature(_weather!.current.temperature)}°C',
                            style: const TextStyle(
                              fontSize: 26,
                              height: 1.1,
                              fontWeight: FontWeight.w700,
                              color: AppColors.text,
                            ),
                          ),
                          Text(
                            _weather!.conditionText,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Divider(height: 1),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _buildWeatherInfo(
                        icon: Icons.thermostat,
                        label: 'Maks / Min',
                        value:
                            '${_formatTemperature(_weather!.daily.maxTemp)}° / ${_formatTemperature(_weather!.daily.minTemp)}°',
                      ),
                    ),
                    Expanded(
                      child: _buildWeatherInfo(
                        icon: Icons.water_drop_outlined,
                        label: 'Lembab',
                        value: '${_weather!.current.humidity}%',
                      ),
                    ),
                    Expanded(
                      child: _buildWeatherInfo(
                        icon: Icons.air,
                        label: 'Angin',
                        value: '${_weather!.current.windSpeed} m/s',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Center(
              child: Text(
                'Data cuaca tidak tersedia',
                style: TextStyle(color: AppColors.textMuted),
              ),
            ),
          ),
      ],
    );
  }

  // Format temperature: show decimal if exists, otherwise show as integer
  String _formatTemperature(double temp) {
    // Check if temperature has decimal part
    if (temp == temp.roundToDouble()) {
      // No decimal, show as integer
      return temp.toInt().toString();
    } else {
      // Has decimal, show with 1 decimal place
      return temp.toStringAsFixed(1);
    }
  }

  Widget _buildWeatherInfo({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textMuted),
        const SizedBox(width: 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: AppColors.textMuted,
              ),
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

