import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Kepala halaman autentikasi: penanda merek + judul + keterangan singkat.
/// Rata kiri agar terbaca cepat; satu warna aksen saja.
class BrandHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  /// false bila halaman sudah menampilkan penanda merek di AppBar
  final bool showBrand;

  const BrandHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.showBrand = true,
  });

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showBrand) ...[
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.shield_outlined, color: Colors.white, size: 26),
            ),
            const SizedBox(width: 12),
            const Text(
              'Mitigasi+',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        ],
        Text(
          title,
          style: const TextStyle(
            fontSize: 30,
            height: 1.15,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.6,
            color: Color(0xFF111827),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 15,
            height: 1.45,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}
