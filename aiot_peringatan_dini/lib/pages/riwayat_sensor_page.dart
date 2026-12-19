import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../constants/sensor_types.dart';
import '../cubits/sensor_cubit.dart';
import '../models/pembacaan_sensor.dart';
import '../widgets/status_siaga_badge.dart';

class RiwayatSensorPage extends StatelessWidget {
  const RiwayatSensorPage({super.key});

  Future<void> _dialogKoreksi(
    BuildContext context,
    PembacaanSensor pembacaan,
  ) async {
    final controller = TextEditingController(
      text: pembacaan.nilai.toString(),
    );

    final nilaiBaru = await showDialog<double>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Koreksi Nilai Sensor'),
          content: TextField(
            controller: controller,
            autofocus: true,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Nilai baru',
              suffixText: SensorTypes.satuan(pembacaan.jenisSensor),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                final nilai = double.tryParse(
                  controller.text.trim().replaceAll(',', '.'),
                );
                if (nilai != null && nilai >= 0) {
                  Navigator.pop(dialogContext, nilai);
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (nilaiBaru != null && context.mounted) {
      await context.read<SensorCubit>().koreksiNilai(
            pembacaan.id,
            nilaiBaru,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nilai pembacaan diperbarui.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Sensor'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 8),
            child: Center(child: StatusSiagaBadge()),
          ),
        ],
      ),
      body: BlocBuilder<SensorCubit, List<PembacaanSensor>>(
        builder: (context, daftar) {
          if (daftar.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.history, size: 54, color: Colors.grey),
                  SizedBox(height: 10),
                  Text('Belum ada riwayat pembacaan sensor.'),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: daftar.length,
            itemBuilder: (context, index) {
              final item = daftar[index];

              return Dismissible(
                key: ValueKey(item.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  alignment: Alignment.centerRight,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.delete_outline,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                onDismissed: (_) {
                  context.read<SensorCubit>().hapusPembacaan(item.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Riwayat ${item.jenisSensor} dihapus.',
                      ),
                    ),
                  );
                },
                child: Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    contentPadding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
                    leading: CircleAvatar(
                      backgroundColor:
                          Theme.of(context).colorScheme.primaryContainer,
                      child: const Icon(Icons.sensors),
                    ),
                    title: Text(
                      item.jenisSensor,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Text(
                        'Nilai: ${item.nilai} ${SensorTypes.satuan(item.jenisSensor)}\n'
                        'Lokasi: ${item.lokasiPos}\n'
                        'Waktu: ${_formatWaktu(item.waktu)}',
                      ),
                    ),
                    isThreeLine: true,
                    trailing: IconButton(
                      tooltip: 'Koreksi nilai',
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => _dialogKoreksi(context, item),
                    ),
                  ),
                ),
              );
            },
          );
        },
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
