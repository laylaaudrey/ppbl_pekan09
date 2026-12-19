import 'dart:async';
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/offline_service.dart';
import '../theme/app_theme.dart';
import 'dashboard_page.dart';
import 'features/news_list_page.dart';
import 'features/mitigation_page.dart';
import 'features/safe_locations_page.dart';
import 'profile_page.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();

  // Static method to change tab from child pages
  static void changeTab(BuildContext context, int index) {
    final state = context.findAncestorStateOfType<_MainNavigationState>();
    if (state != null) {
      state.changeTabIndex(index);
    }
  }
}

class _MainNavigationState extends State<MainNavigation> with WidgetsBindingObserver {
  int _currentIndex = 0;
  StreamSubscription<List<ConnectivityResult>>? _connectivity;
  Timer? _retryTimer;

  void _syncSos() {
    if (!mounted || WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) return;
    final userId = context.read<AuthProvider>().user?.id;
    if (userId != null) unawaited(OfflineService.syncSosQueue(userId));
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _connectivity = Connectivity().onConnectivityChanged.listen((_) => _syncSos());
    _retryTimer = Timer.periodic(const Duration(seconds: 30), (_) => _syncSos());
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncSos());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _syncSos();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _connectivity?.cancel();
    _retryTimer?.cancel();
    super.dispose();
  }

  // Remount halaman berita setiap kali tab dibuka supaya hasil Publish terbaru
  // dari Laravel langsung dimuat, tanpa perlu menutup aplikasi.
  int _newsVersion = 0;

  void changeTabIndex(int index) {
    if (index >= 0 && index < 5) {
      setState(() {
        _currentIndex = index;
        if (index == 1) _newsVersion++;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          const DashboardPage(),
          NewsListPage(key: ValueKey('news-$_newsVersion')),
          const MitigationPage(),
          const SafeLocationsPage(),
          const ProfilePage(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
            if (index == 1) _newsVersion++;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textMuted,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.article),
            label: 'Lapor Bencana',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.school),
            label: 'Mitigasi',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.location_on),
            label: 'Lokasi Aman',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

