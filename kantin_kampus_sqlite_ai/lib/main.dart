import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'cubits/pengaturan_cubit.dart';
import 'cubits/produk_cubit.dart';
import 'database/database_helper.dart';
import 'helpers/hive_helper.dart';
import 'helpers/pengaturan_helper.dart';
import 'pages/home_page.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Inisialisasi SQLite.
  await DatabaseHelper.instance.database;

  // 2. Inisialisasi Hive dan membuka favoritBox.
  await HiveHelper.instance.init();

  // 3. Inisialisasi SharedPreferences.
  await PengaturanHelper.instance.init();

  // 4. Jalankan aplikasi dengan seluruh Cubit yang diperlukan.
  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<ProdukCubit>(
          create: (_) => ProdukCubit(DatabaseHelper.instance)..loadProduk(),
        ),
        BlocProvider<PengaturanCubit>(
          create: (_) => PengaturanCubit(PengaturanHelper.instance),
        ),
      ],
      child: const KantinKampusApp(),
    ),
  );
}

class KantinKampusApp extends StatelessWidget {
  const KantinKampusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PengaturanCubit, PengaturanState>(
      builder: (context, pengaturan) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Kantin Kampus',
          theme: AppTheme.terang,
          darkTheme: AppTheme.gelap,
          themeMode: pengaturan.temaGelap
              ? ThemeMode.dark
              : ThemeMode.light,
          home: const HomePage(),
        );
      },
    );
  }
}
