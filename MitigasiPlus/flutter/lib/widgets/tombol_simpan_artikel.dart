import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../helpers/hive_helper.dart';
import '../models/artikel_favorit.dart';
import '../models/mitigation_model.dart';
import '../theme/app_theme.dart';

class TombolSimpanArtikel extends StatefulWidget {
  final MitigationModel artikel;

  const TombolSimpanArtikel({super.key, required this.artikel});

  @override
  State<TombolSimpanArtikel> createState() => _TombolSimpanArtikelState();
}

class _TombolSimpanArtikelState extends State<TombolSimpanArtikel> {
  bool _sibuk = false;

  Future<void> _ubah(bool sudahDisimpan) async {
    if (_sibuk) return;
    setState(() => _sibuk = true);
    final helper = HiveHelper.instance;
    try {
      if (sudahDisimpan) {
        await helper.hapusArtikel(widget.artikel.id.toString());
      } else {
        await helper.simpanArtikel(widget.artikel);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(sudahDisimpan
              ? 'Artikel dihapus dari favorit.'
              : 'Teks artikel tersimpan untuk dibaca offline.'),
        ));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menyimpan perubahan.')),
        );
      }
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final box = HiveHelper.instance.box;
    final id = widget.artikel.id.toString();
    final lengkap = widget.artikel.id > 0 &&
        widget.artikel.isArticle &&
        (widget.artikel.content?.trim().isNotEmpty ?? false);
    return ValueListenableBuilder<Box<ArtikelFavorit>>(
      valueListenable: box.listenable(keys: [id]),
      builder: (context, box, _) {
        final tersimpan = box.containsKey(id);
        return IconButton(
          tooltip: tersimpan
              ? 'Hapus dari artikel favorit'
              : lengkap
                  ? 'Simpan artikel untuk baca offline'
                  : 'Isi artikel belum tersedia untuk disimpan',
          onPressed: _sibuk || (!lengkap && !tersimpan)
              ? null
              : () => _ubah(tersimpan),
          icon: Icon(
            tersimpan ? Icons.bookmark : Icons.bookmark_border,
            color: tersimpan ? AppColors.primary : null,
          ),
        );
      },
    );
  }
}
