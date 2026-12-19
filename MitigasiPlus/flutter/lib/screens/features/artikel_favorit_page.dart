import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../helpers/hive_helper.dart';
import '../../models/artikel_favorit.dart';
import '../../theme/app_theme.dart';
import '../../widgets/isi_artikel_pengaturan.dart';
import 'pengaturan_bacaan_page.dart';

class ArtikelFavoritPage extends StatelessWidget {
  const ArtikelFavoritPage({super.key});

  Future<void> _hapus(BuildContext context, ArtikelFavorit artikel) async {
    final setuju = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus artikel favorit?'),
        content: Text('"${artikel.judul}" akan dihapus dari perangkat ini. Artikel asli di server tidak berubah.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (setuju != true || !context.mounted) return;
    try {
      await HiveHelper.instance.hapusArtikel(artikel.idArtikel);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Artikel dihapus dari favorit.')),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menghapus artikel.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final helper = HiveHelper.instance;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Artikel Favorit'),
        actions: [
          IconButton(
            tooltip: 'Pengaturan bacaan',
            icon: const Icon(Icons.text_fields),
            onPressed: () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => const PengaturanBacaanPage(),
            )),
          ),
        ],
      ),
      body: ValueListenableBuilder<Box<ArtikelFavorit>>(
        valueListenable: helper.box.listenable(),
        builder: (context, box, _) {
          final daftar = helper.ambilSemua();
          if (daftar.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.bookmark_border, size: 48, color: AppColors.textSubtle),
                    SizedBox(height: 12),
                    Text('Belum ada artikel favorit', style: TextStyle(fontWeight: FontWeight.w700)),
                    SizedBox(height: 8),
                    Text('Buka artikel pada menu Mitigasi, lalu tekan ikon simpan.', textAlign: TextAlign.center),
                  ],
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: daftar.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              if (index == 0) {
                return Row(
                  children: [
                    const Icon(Icons.offline_pin, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Expanded(child: Text('${daftar.length} artikel tersimpan · Tersedia offline')),
                  ],
                );
              }
              final artikel = daftar[index - 1];
              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.primarySoft,
                    child: Icon(Icons.book_outlined, color: AppColors.primary),
                  ),
                  title: Text(artikel.judul, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('${artikel.kategori}\n${artikel.isiArtikel}', maxLines: 3, overflow: TextOverflow.ellipsis),
                  trailing: IconButton(
                    tooltip: 'Hapus artikel',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _hapus(context, artikel),
                  ),
                  onTap: () => Navigator.push(context, MaterialPageRoute(
                    builder: (_) => _DetailArtikelOffline(artikel: artikel),
                  )),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _DetailArtikelOffline extends StatelessWidget {
  final ArtikelFavorit artikel;
  const _DetailArtikelOffline({required this.artikel});

  String _tanggal(DateTime value) {
    final t = value.toLocal();
    return '${t.day.toString().padLeft(2, '0')}/${t.month.toString().padLeft(2, '0')}/${t.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Baca Offline'),
        actions: [
          IconButton(
            tooltip: 'Pengaturan bacaan',
            icon: const Icon(Icons.text_fields),
            onPressed: () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => const PengaturanBacaanPage(),
            )),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              const Icon(Icons.offline_pin, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Flexible(child: Text('Salinan lokal · Disimpan ${_tanggal(artikel.disimpanPada)}')),
            ],
          ),
          const SizedBox(height: 20),
          Text(artikel.kategori, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(artikel.judul, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text('Tanggal artikel: ${_tanggal(artikel.tanggalArtikel)}'),
          const SizedBox(height: 12),
          const Text('Salinan teks edukasi, bukan informasi peringatan bencana terkini.'),
          const Padding(padding: EdgeInsets.symmetric(vertical: 16), child: Divider()),
          IsiArtikelPengaturan(text: artikel.isiArtikel),
        ],
      ),
    );
  }
}
