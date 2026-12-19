import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Judul AppBar seragam: penanda merek + "Mitigasi+".
class BrandTitle extends StatelessWidget {
  const BrandTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(9),
          ),
          child: const Icon(Icons.shield_outlined, color: Colors.white, size: 18),
        ),
        const SizedBox(width: 10),
        const Text('Mitigasi+'),
      ],
    );
  }
}
