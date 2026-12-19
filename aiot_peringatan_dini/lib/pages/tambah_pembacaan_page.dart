import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../constants/sensor_types.dart';
import '../cubits/sensor_cubit.dart';
import '../models/pembacaan_sensor.dart';

class TambahPembacaanPage extends StatefulWidget {
  const TambahPembacaanPage({super.key});

  @override
  State<TambahPembacaanPage> createState() =>
      _TambahPembacaanPageState();
}

class _TambahPembacaanPageState extends State<TambahPembacaanPage> {
  final _formKey = GlobalKey<FormState>();
  final _nilaiController = TextEditingController();
  final _lokasiController = TextEditingController();

  String _jenisSensor = SensorTypes.ketinggianAir;
  bool _menyimpan = false;

  @override
  void dispose() {
    _nilaiController.dispose();
    _lokasiController.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;

    final nilai = double.tryParse(
      _nilaiController.text.trim().replaceAll(',', '.'),
    );

    if (nilai == null) return;

    setState(() => _menyimpan = true);

    final pembacaan = PembacaanSensor(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      jenisSensor: _jenisSensor,
      nilai: nilai,
      lokasiPos: _lokasiController.text.trim(),
      waktu: DateTime.now(),
    );

    try {
      await context.read<SensorCubit>().tambahPembacaan(pembacaan);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pembacaan berhasil disimpan.')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan pembacaan: $e')),
      );
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final satuan = SensorTypes.satuan(_jenisSensor);

    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Pembacaan Sensor')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<String>(
              value: _jenisSensor,
              decoration: const InputDecoration(
                labelText: 'Jenis Sensor',
                prefixIcon: Icon(Icons.sensors),
              ),
              items: SensorTypes.semua
                  .map(
                    (jenis) => DropdownMenuItem(
                      value: jenis,
                      child: Text(jenis),
                    ),
                  )
                  .toList(),
              onChanged: (nilai) {
                if (nilai != null) {
                  setState(() => _jenisSensor = nilai);
                }
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _nilaiController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Nilai Pembacaan',
                suffixText: satuan,
                prefixIcon: const Icon(Icons.show_chart),
              ),
              validator: (teks) {
                final nilai = double.tryParse(
                  (teks ?? '').trim().replaceAll(',', '.'),
                );
                if (nilai == null) return 'Masukkan nilai angka yang valid.';
                if (nilai < 0) return 'Nilai tidak boleh negatif.';
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _lokasiController,
              decoration: const InputDecoration(
                labelText: 'Lokasi Pos Pemantauan',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
              validator: (teks) {
                if (teks == null || teks.trim().isEmpty) {
                  return 'Lokasi pos wajib diisi.';
                }
                return null;
              },
            ),
            const SizedBox(height: 18),
            Card(
              child: const Padding(
                padding: EdgeInsets.all(14),
                child: Row(
                  children: [
                    Icon(Icons.info_outline),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Waktu pembacaan akan dicatat otomatis saat data disimpan.',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _menyimpan ? null : _simpan,
              icon: const Icon(Icons.save),
              label: Text(_menyimpan ? 'Menyimpan...' : 'Simpan Pembacaan'),
            ),
          ],
        ),
      ),
    );
  }
}
