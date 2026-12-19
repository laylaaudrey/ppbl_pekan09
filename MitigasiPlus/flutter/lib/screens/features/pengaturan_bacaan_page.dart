import 'package:flutter/material.dart';

import '../../helpers/pengaturan_helper.dart';
import '../../widgets/isi_artikel_pengaturan.dart';

class PengaturanBacaanPage extends StatefulWidget {
  const PengaturanBacaanPage({super.key});

  @override
  State<PengaturanBacaanPage> createState() => _PengaturanBacaanPageState();
}

class _PengaturanBacaanPageState extends State<PengaturanBacaanPage> {
  bool _sibuk = false;

  Future<void> _simpan(bool nilai) async {
    setState(() => _sibuk = true);
    try {
      await PengaturanHelper.instance.simpanTeksBesar(nilai);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pengaturan gagal disimpan.')),
        );
      }
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan Bacaan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ValueListenableBuilder<bool>(
              valueListenable: PengaturanHelper.instance.teksBesar,
              builder: (context, besar, _) => SwitchListTile(
                secondary: const Icon(Icons.text_fields),
                title: const Text('Teks artikel besar'),
                subtitle: Text(besar ? 'Aktif — 125%' : 'Normal — 100%'),
                value: besar,
                onChanged: _sibuk ? null : _simpan,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text('Pratinjau bacaan', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: IsiArtikelPengaturan(
                text: 'Edukasi Mitigasi:\nArtikel tersimpan dapat dibaca kembali tanpa koneksi internet. Ukuran teks mengikuti pilihan Anda.',
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text('Pengaturan disimpan otomatis di perangkat ini.'),
        ],
      ),
    );
  }
}
