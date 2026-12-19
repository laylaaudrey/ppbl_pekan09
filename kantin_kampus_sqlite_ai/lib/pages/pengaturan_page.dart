import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/pengaturan_cubit.dart';

class PengaturanPage extends StatefulWidget {
  const PengaturanPage({super.key});

  @override
  State<PengaturanPage> createState() => _PengaturanPageState();
}

class _PengaturanPageState extends State<PengaturanPage> {
  late final TextEditingController _namaController;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(
      text: context.read<PengaturanCubit>().state.namaPelanggan,
    );
  }

  @override
  void dispose() {
    _namaController.dispose();
    super.dispose();
  }

  Future<void> _simpanNama() async {
    await context
        .read<PengaturanCubit>()
        .simpanNamaPelanggan(_namaController.text);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Nama pelanggan berhasil disimpan.')),
    );
  }

  Future<void> _resetPengaturan() async {
    final setuju = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset Pengaturan'),
        content: const Text(
          'Tema dan nama pelanggan akan dikembalikan ke pengaturan awal. '
          'Data produk SQLite dan favorit Hive tidak akan dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (setuju != true || !mounted) return;

    await context.read<PengaturanCubit>().resetSemua();
    _namaController.clear();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pengaturan berhasil direset.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PengaturanCubit, PengaturanState>(
      builder: (context, state) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: SwitchListTile(
                secondary: Icon(
                  state.temaGelap ? Icons.dark_mode : Icons.light_mode,
                ),
                title: const Text('Tema Gelap'),
                subtitle: Text(
                  state.temaGelap ? 'Mode gelap aktif' : 'Mode terang aktif',
                ),
                value: state.temaGelap,
                onChanged: (nilai) {
                  context.read<PengaturanCubit>().ubahTema(nilai);
                },
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Nama Pelanggan',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _namaController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Masukkan nama pelanggan',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _simpanNama,
                        icon: const Icon(Icons.save),
                        label: const Text('Simpan Nama'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: _resetPengaturan,
              icon: const Icon(Icons.restart_alt),
              label: const Text('Reset Pengaturan'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
              ),
            ),
          ],
        );
      },
    );
  }
}
