import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/sensor_cubit.dart';
import '../models/pembacaan_sensor.dart';
import '../widgets/menu_aksi_card.dart';
import '../widgets/status_siaga_badge.dart';
import 'pengaturan_page.dart';
import 'riwayat_sensor_page.dart';
import 'tambah_pembacaan_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Peringatan Dini AIoT'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 8),
            child: Center(child: StatusSiagaBadge()),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(
                colors: [Color(0xFF176B55), Color(0xFF269477)],
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.sensors, color: Colors.white, size: 34),
                SizedBox(height: 12),
                Text(
                  'Pemantauan Sensor Bencana',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Catat dan telusuri pembacaan sensor dari pos pemantauan.',
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Pembacaan Terbaru',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          BlocBuilder<SensorCubit, List<PembacaanSensor>>(
            builder: (context, daftar) {
              if (daftar.isEmpty) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(18),
                    child: Text('Belum ada pembacaan sensor tersimpan.'),
                  ),
                );
              }

              final item = daftar.first;
              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.sensors),
                  ),
                  title: Text(item.jenisSensor),
                  subtitle: Text(
                    '${item.lokasiPos}\n${item.nilai} • ${_formatWaktu(item.waktu)}',
                  ),
                  isThreeLine: true,
                ),
              );
            },
          ),
          const SizedBox(height: 18),
          const Text(
            'Menu Aplikasi',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          MenuAksiCard(
            ikon: Icons.add_chart,
            judul: 'Tambah Pembacaan',
            deskripsi: 'Masukkan pembacaan sensor secara manual.',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const TambahPembacaanPage(),
              ),
            ),
          ),
          const SizedBox(height: 10),
          MenuAksiCard(
            ikon: Icons.history,
            judul: 'Riwayat Sensor',
            deskripsi: 'Lihat, koreksi, dan hapus riwayat pembacaan.',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const RiwayatSensorPage(),
              ),
            ),
          ),
          const SizedBox(height: 10),
          MenuAksiCard(
            ikon: Icons.tune,
            judul: 'Pengaturan Ambang Batas',
            deskripsi: 'Atur nilai Waspada dan Siaga setiap sensor.',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const PengaturanPage(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatWaktu(DateTime waktu) {
    String dua(int angka) => angka.toString().padLeft(2, '0');
    final t = waktu.toLocal();
    return '${dua(t.day)}/${dua(t.month)}/${t.year} '
        '${dua(t.hour)}:${dua(t.minute)}:${dua(t.second)}';
  }
}
