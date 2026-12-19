import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/pengaturan_cubit.dart';
import 'favorit_page.dart';
import 'pengaturan_page.dart';
import 'produk_form_page.dart';
import 'produk_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  static const List<String> _judul = [
    'Kantin Kampus',
    'Produk Favorit',
    'Pengaturan',
  ];

  Future<void> _bukaTambahProduk() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProdukFormPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    const halaman = [
      ProdukPage(),
      FavoritPage(),
      PengaturanPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_judul[_index]),
        actions: [
          if (_index == 0)
            BlocBuilder<PengaturanCubit, PengaturanState>(
              builder: (context, state) {
                if (state.namaPelanggan.isEmpty) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(right: 14),
                  child: Center(
                    child: Text(
                      state.namaPelanggan,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
      body: IndexedStack(
        index: _index,
        children: halaman,
      ),
      floatingActionButton: _index == 0
          ? FloatingActionButton(
              onPressed: _bukaTambahProduk,
              tooltip: 'Tambah produk',
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) {
          setState(() => _index = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: 'Produk',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favorit',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Pengaturan',
          ),
        ],
      ),
    );
  }
}
