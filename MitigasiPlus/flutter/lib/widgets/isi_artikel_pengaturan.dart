import 'package:flutter/material.dart';

import '../helpers/pengaturan_helper.dart';
import 'article_body.dart';

class IsiArtikelPengaturan extends StatelessWidget {
  final String text;
  const IsiArtikelPengaturan({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: PengaturanHelper.instance.teksBesar,
      builder: (context, besar, _) => ArticleBody(
        text: text,
        fontScale: besar ? 1.25 : 1.0,
      ),
    );
  }
}
