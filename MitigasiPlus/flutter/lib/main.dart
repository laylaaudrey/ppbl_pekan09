import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'services/api_service.dart';
import 'screens/auth/login_page.dart';
import 'screens/auth/profile_setup_page.dart';
import 'screens/main_navigation.dart';
import 'theme/app_theme.dart';
import 'helpers/hive_helper.dart';
import 'helpers/pengaturan_helper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize API Service (load token from SharedPreferences)
  await ApiService.init();
  await HiveHelper.instance.init();
  await PengaturanHelper.instance.init();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) {
        final authProvider = AuthProvider();
        // Initialize auth provider (check token and load user)
        authProvider.initialize();
        return authProvider;
      },
      child: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          // Determine initial route based on auth status
          Widget initialRoute;
          
          if (!authProvider.initialized) {
            // Sesi tersimpan masih diperiksa
            initialRoute = const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          } else if (authProvider.isAuthenticated && !authProvider.isProfileCompleted) {
            // Pengguna baru: lengkapi profil dulu
            initialRoute = const ProfileSetupPage();
          } else if (authProvider.isAuthenticated) {
            // User is logged in - go to Main Navigation (with bottom nav)
            initialRoute = const MainNavigation();
          } else {
            // User is not logged in
            initialRoute = const LoginPage();
          }
          
    return MaterialApp(
            title: 'Mitigasi+',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
            home: initialRoute,
          );
        },
      ),
    );
  }
}
