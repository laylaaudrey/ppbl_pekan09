import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../constants/sensor_types.dart';
import '../cubits/pengaturan_cubit.dart';
import '../models/ambang_batas.dart';
import '../widgets/status_siaga_badge.dart';

class PengaturanPage extends StatefulWidget {
  const PengaturanPage({super.key});

  @override
  State<PengaturanPage> createState() => _PengaturanPageState();
}

class _PengaturanPageState extends State<PengaturanPage> {
  final Map<String, TextEditingController> _waspada = {};
  final Map<String, TextEditingController> _siaga = {};
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();

    final nilai = context.read<PengaturanCubit>().state;
    for (final jenis in SensorTypes.semua) {
      final ambang = nilai[jenis] ??
          const AmbangBatas(waspada: 0, siaga: 1);
      _waspada[jenis] =
          TextEditingController(text: ambang.waspada.toString());
      _siaga[jenis] =
          TextEditingController(text: ambang.siaga.toString());
    }
  }

  @override
  void dispose() {
    for (final controller in _waspada.values) {
      controller.dispose();
    }
    for (final controller in _siaga.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _simpanSemua() async {
    final nilaiBaru = <String, AmbangBatas>{};

    for (final jenis in SensorTypes.semua) {
      final waspada = double.tryParse(
        _waspada[jenis]!.text.trim().replaceAll(',', '.'),
      );
      final siaga = double.tryParse(
        _siaga[jenis]!.text.trim().replaceAll(',', '.'),
      );

      if (waspada == null || siaga == null ||
          waspada < 0 || siaga < 0 || waspada >= siaga) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Periksa ambang $jenis: Waspada harus angka nonnegatif '
              'dan lebih kecil daripada Siaga.',
            ),
          ),
        );
        return;
      }

      nilaiBaru[jenis] = AmbangBatas(
        waspada: waspada,
        siaga: siaga,
      );
    }

    setState(() => _menyimpan = true);

    try {
      final cubit = context.read<PengaturanCubit>();
      for (final jenis in SensorTypes.semua) {
        final ambang = nilaiBaru[jenis]!;
        await cubit.simpanAmbang(
          jenisSensor: jenis,
          waspada: ambang.waspada,
          siaga: ambang.siaga,
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ambang batas berhasil disimpan.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan pengaturan: $e')),
      );
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan Ambang'),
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
          const Card(
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Text(
                'Atur nilai batas untuk setiap jenis sensor. '
                'Status Waspada aktif saat nilai mencapai ambang Waspada, '
                'sedangkan status Siaga aktif saat nilai mencapai ambang Siaga. '
                'Pastikan angka mengikuti SOP dan kajian teknis setempat.',
              ),
            ),
          ),
          const SizedBox(height: 12),
          for (final jenis in SensorTypes.semua) ...[
            _kartuAmbang(jenis),
            const SizedBox(height: 12),
          ],
          FilledButton.icon(
            onPressed: _menyimpan ? null : _simpanSemua,
            icon: const Icon(Icons.save),
            label: Text(_menyimpan ? 'Menyimpan...' : 'Simpan Semua Ambang'),
          ),
        ],
      ),
    );
  }

  Widget _kartuAmbang(String jenis) {
    final satuan = SensorTypes.satuan(jenis);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              jenis,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _waspada[jenis],
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Ambang Waspada',
                suffixText: satuan,
                prefixIcon: const Icon(Icons.warning_amber),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _siaga[jenis],
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Ambang Siaga',
                suffixText: satuan,
                prefixIcon: const Icon(Icons.warning),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
