import 'package:flutter/material.dart';

enum Availability { inStock, lowStock, outOfStock }

class AvailabilityBadge extends StatelessWidget {
  const AvailabilityBadge({super.key, required this.availability});

  final Availability availability;

  @override
  Widget build(BuildContext context) {
    final (label, color, icon) = switch (availability) {
      Availability.inStock => ('In Stock', Colors.green, Icons.check_circle),
      Availability.lowStock => ('Low Stock', Colors.orange, Icons.warning),
      Availability.outOfStock => (
        'Out of Stock',
        Colors.red,
        Icons.remove_circle,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  static Availability fromString(String value) {
    return switch (value) {
      'inStock' => Availability.inStock,
      'lowStock' => Availability.lowStock,
      'outOfStock' => Availability.outOfStock,
      _ => Availability.outOfStock,
    };
  }
}
