import 'package:flutter/material.dart';

import '../models/product.dart';

IconData categoryIcon(ProductCategory category) {
  return switch (category) {
    ProductCategory.makanan => Icons.bakery_dining_outlined,
    ProductCategory.minuman => Icons.local_drink_outlined,
    ProductCategory.sembako => Icons.rice_bowl_outlined,
    ProductCategory.kebersihan => Icons.cleaning_services_outlined,
    ProductCategory.rumahTangga => Icons.home_outlined,
    ProductCategory.lainnya => Icons.inventory_2_outlined,
  };
}

class StockStatusBadge extends StatelessWidget {
  const StockStatusBadge({super.key, required this.status});

  final StockStatus status;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, icon) = switch (status) {
      StockStatus.aman => (
          const Color(0xFFE6F4EA),
          const Color(0xFF137333),
          Icons.check_circle_outline,
        ),
      StockStatus.menipis => (
          const Color(0xFFFEF7E0),
          const Color(0xFFB06000),
          Icons.warning_amber_rounded,
        ),
      StockStatus.habis => (
          const Color(0xFFFCE8E6),
          const Color(0xFFC5221F),
          Icons.error_outline,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 4),
          Text(
            status.label,
            style: TextStyle(
              color: fg,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
