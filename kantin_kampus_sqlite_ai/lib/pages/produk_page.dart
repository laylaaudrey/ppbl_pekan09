import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/produk_cubit.dart';
import '../models/produk.dart';
import '../widgets/tombol_favorit_produk.dart';
import 'produk_form_page.dart';

class ProdukPage extends StatelessWidget {
  const ProdukPage({super.key});

  Future<void> _konfirmasiHapus(
    BuildContext context,
    Produk produk,
  ) async {
    final setuju = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Produk?'),
        content: Text('Produk "${produk.nama}" akan dihapus dari SQLite.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (setuju == true && produk.id != null && context.mounted) {
      try {
        await context.read<ProdukCubit>().hapusProduk(produk.id!);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Produk berhasil dihapus.')),
        );
      } catch (e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menghapus produk: $e')),
        );
      }
    }
  }

  void _bukaForm(BuildContext context, {Produk? produk}) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProdukFormPage(produk: produk)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProdukCubit, ProdukState>(
      builder: (context, state) {
        if (state.status == ProdukStatus.loading &&
            state.daftarProduk.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.status == ProdukStatus.failure &&
            state.daftarProduk.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 8),
                  Text(state.pesanError ?? 'Terjadi kesalahan.'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => context.read<ProdukCubit>().loadProduk(),
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          );
        }

        if (state.daftarProduk.isEmpty) {
          return const Center(child: Text('Belum ada produk.'));
        }

        return RefreshIndicator(
          onRefresh: () => context.read<ProdukCubit>().loadProduk(),
          child: ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: state.daftarProduk.length,
            separatorBuilder: (_, __) => const SizedBox(height: 9),
            itemBuilder: (context, index) {
              final produk = state.daftarProduk[index];

              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.fromLTRB(14, 8, 4, 8),
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                    child: const Icon(Icons.fastfood),
                  ),
                  title: Text(
                    produk.nama,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    'Rp ${produk.harga}\n${produk.deskripsi}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  isThreeLine: true,
                  trailing: SizedBox(
                    width: 152,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TombolFavoritProduk(produk: produk),
                        IconButton(
                          tooltip: 'Edit produk',
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => _bukaForm(context, produk: produk),
                        ),
                        PopupMenuButton<String>(
                          tooltip: 'Menu produk',
                          onSelected: (value) {
                            if (value == 'hapus') {
                              _konfirmasiHapus(context, produk);
                            }
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: 'hapus',
                              child: Row(
                                children: [
                                  Icon(Icons.delete_outline, color: Colors.red),
                                  SizedBox(width: 8),
                                  Text('Hapus'),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
