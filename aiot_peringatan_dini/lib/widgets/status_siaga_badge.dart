import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/pengaturan_cubit.dart';
import '../cubits/sensor_cubit.dart';
import '../models/ambang_batas.dart';
import '../models/pembacaan_sensor.dart';

class StatusSiagaBadge extends StatelessWidget {
  const StatusSiagaBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SensorCubit, List<PembacaanSensor>>(
      builder: (context, daftar) {
        return BlocBuilder<PengaturanCubit, Map<String, AmbangBatas>>(
          builder: (context, ambang) {
            if (daftar.isEmpty) {
              return _badge('Belum ada data', Colors.blueGrey);
            }

            // Daftar dari SensorCubit sudah diurutkan terbaru dahulu.
            final terbaru = daftar.first;
            final batas = ambang[terbaru.jenisSensor];

            if (batas == null) {
              return _badge('Ambang belum diatur', Colors.blueGrey);
            }

            if (terbaru.nilai >= batas.siaga) {
              return _badge('SIAGA', Colors.red);
            }

            if (terbaru.nilai >= batas.waspada) {
              return _badge('WASPADA', Colors.orange.shade800);
            }

            return _badge('AMAN', Colors.green.shade700);
          },
        );
      },
    );
  }

  Widget _badge(String teks, Color warna) {
    return Chip(
      visualDensity: VisualDensity.compact,
      backgroundColor: warna.withOpacity(0.15),
      side: BorderSide(color: warna.withOpacity(0.35)),
      label: Text(
        teks,
        style: TextStyle(
          color: warna,
          fontWeight: FontWeight.bold,
          fontSize: 11,
        ),
      ),
    );
  }
}
