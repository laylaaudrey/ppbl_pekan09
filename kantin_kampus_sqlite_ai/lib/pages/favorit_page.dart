import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../helpers/hive_helper.dart';
import '../models/produk_favorit.dart';

class FavoritPage extends StatelessWidget {
  const FavoritPage({super.key});

  Future<void> _editCatatan(
    BuildContext context,
    ProdukFavorit favorit,
  ) async {
    final controller = TextEditingController(text: favorit.catatan);

    final hasil = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Ubah Catatan Favorit'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Catatan',
            hintText: 'Contoh: tidak pedas',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    controller.dispose();

    if (hasil != null) {
      try {
        await HiveHelper.instance.ubahCatatan(favorit.idProduk, hasil);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Catatan berhasil diperbarui.')),
        );
      } catch (e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengubah catatan: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final box = HiveHelper.instance.favoritBox;

    return ValueListenableBuilder<Box<ProdukFavorit>>(
      valueListenable: box.listenable(),
      builder: (context, box, _) {
        final daftarFavorit = box.values.toList();

        if (daftarFavorit.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.favorite_border, size: 60, color: Colors.grey),
                  SizedBox(height: 12),
                  Text('Belum ada produk favorit.'),
                  SizedBox(height: 5),
                  Text(
                    'Tekan ikon hati pada daftar produk untuk menambahkan favorit.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(12),
          itemCount: daftarFavorit.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final favorit = daftarFavorit[index];

            return Dismissible(
              key: ValueKey(favorit.idProduk),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.delete_outline,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              onDismissed: (_) async {
                await favorit.delete();

                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${favorit.nama} dihapus dari favorit.'),
                  ),
                );
              },
              child: Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
                  leading: const CircleAvatar(
                    child: Icon(Icons.favorite, color: Colors.red),
                  ),
                  title: Text(
                    favorit.nama,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    'ID: ${favorit.idProduk}\n'
                    'Harga: Rp ${favorit.harga}\n'
                    'Catatan: ${favorit.catatan.isEmpty ? "-" : favorit.catatan}',
                  ),
                  isThreeLine: true,
                  trailing: IconButton(
                    tooltip: 'Ubah catatan',
                    icon: const Icon(Icons.edit_note),
                    onPressed: () => _editCatatan(context, favorit),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
