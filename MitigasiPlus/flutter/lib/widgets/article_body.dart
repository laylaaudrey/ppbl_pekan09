import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Menampilkan teks panjang (artikel/laporan) dengan struktur ringan:
/// baris bernomor jadi langkah, baris berawalan "-" jadi poin,
/// baris berakhiran ":" jadi subjudul, sisanya paragraf.
class ArticleBody extends StatelessWidget {
  final String text;
  final double fontScale;

  const ArticleBody({super.key, required this.text, this.fontScale = 1.0});

  static final RegExp _numbered = RegExp(r'^(\d+)[.)]\s+(.*)$');
  static final RegExp _bullet = RegExp(r'^[-•*]\s+(.*)$');

  @override
  Widget build(BuildContext context) {
    final lines = text
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    final children = <Widget>[];

    for (final line in lines) {
      final numbered = _numbered.firstMatch(line);
      final bullet = _bullet.firstMatch(line);

      if (numbered != null) {
        children.add(_step(numbered.group(1)!, numbered.group(2)!));
      } else if (bullet != null) {
        children.add(_bulletRow(bullet.group(1)!));
      } else if (line.endsWith(':') && line.length < 80) {
        children.add(Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 10),
          child: Text(
            line.substring(0, line.length - 1),
            style: TextStyle(
              fontSize: 17 * fontScale,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
        ));
      } else {
        children.add(Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            line,
            style: TextStyle(
              fontSize: 16 * fontScale,
              height: 1.7,
              color: AppColors.textMuted,
            ),
          ),
        ));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }

  Widget _step(String number, String content) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              number,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(
                content,
                style: TextStyle(
                  fontSize: 15 * fontScale,
                  height: 1.55,
                  color: AppColors.text,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bulletRow(String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 9),
            child: Icon(Icons.circle, size: 6, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              content,
              style: TextStyle(
                fontSize: 16 * fontScale,
                height: 1.6,
                color: AppColors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
