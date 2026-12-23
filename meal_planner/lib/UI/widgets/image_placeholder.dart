import 'package:flutter/material.dart';

import '../app_theme.dart';

class ImagePlaceholder extends StatelessWidget {
  final double height;

  const ImagePlaceholder({super.key, this.height = 120});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppTheme.selected,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(Icons.restaurant, size: 40, color: AppTheme.accent),
    );
  }
}
