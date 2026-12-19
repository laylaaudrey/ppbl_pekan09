import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../helpers/hive_helper.dart';
import '../models/produk.dart';
import '../models/produk_favorit.dart';

class TombolFavoritProduk extends StatelessWidget {
  final Produk produk;

  const TombolFavoritProduk({
    super.key,
    required this.produk,
  });

  @override
  Widget build(BuildContext context) {
    final box = HiveHelper.instance.favoritBox;
    final id = produk.id.toString();

    return ValueListenableBuilder<Box<ProdukFavorit>>(
      valueListenable: box.listenable(),
      builder: (context, box, _) {
        final sudahFavorit = box.containsKey(id);

        return IconButton(
          tooltip: sudahFavorit ? 'Hapus dari favorit' : 'Tambah ke favorit',
          icon: Icon(
            sudahFavorit ? Icons.favorite : Icons.favorite_border,
            color: sudahFavorit ? Colors.red : null,
          ),
          onPressed: () async {
            try {
              if (sudahFavorit) {
                await HiveHelper.instance.hapusFavorit(id);
              } else {
                await HiveHelper.instance.simpanFavorit(produk);
              }

              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    sudahFavorit
                        ? '${produk.nama} dihapus dari favorit.'
                        : '${produk.nama} ditambahkan ke favorit.',
                  ),
                  duration: const Duration(seconds: 2),
                ),
              );
            } catch (e) {
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Gagal memproses favorit: $e')),
              );
            }
          },
        );
      },
    );
  }
}
