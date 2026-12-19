import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'cubits/pengaturan_cubit.dart';
import 'cubits/sensor_cubit.dart';
import 'helpers/hive_helper.dart';
import 'helpers/pengaturan_helper.dart';
import 'pages/home_page.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi penyimpanan lokal sebelum aplikasi dijalankan.
  await HiveHelper.instance.init();
  await PengaturanHelper.instance.init();

  final ambangAwal =
      await PengaturanHelper.instance.ambilSemuaAmbang();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<SensorCubit>(
          create: (_) => SensorCubit(HiveHelper.instance),
        ),
        BlocProvider<PengaturanCubit>(
          create: (_) => PengaturanCubit(
            PengaturanHelper.instance,
            ambangAwal,
          ),
        ),
      ],
      child: const AiotPeringatanDiniApp(),
    ),
  );
}

class AiotPeringatanDiniApp extends StatelessWidget {
  const AiotPeringatanDiniApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Peringatan Dini AIoT',
      theme: AppTheme.light,
      home: const HomePage(),
    );
  }
}
