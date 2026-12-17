import 'dart:io';

import 'package:flutter/material.dart';

import '../core/app_colors.dart';

// Menampilkan gambar resep dari internet (API) atau dari galeri HP.
class MealImage extends StatelessWidget {
  final String path;
  final BoxFit fit;
  final double iconSize;

  const MealImage({
    super.key,
    required this.path,
    this.fit = BoxFit.cover,
    this.iconSize = 42,
  });

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      color: AppColors.lightBrown,
      alignment: Alignment.center,
      child: Icon(
        Icons.cake_outlined,
        color: AppColors.maroon,
        size: iconSize,
      ),
    );

    if (path.isEmpty) return fallback;

    if (path.startsWith('http')) {
      return Image.network(
        path,
        fit: fit,
        errorBuilder: (_, _, _) => fallback,
      );
    }

    return Image.file(
      File(path),
      fit: fit,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}