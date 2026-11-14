import 'package:flutter/material.dart';

abstract final class AppConstants {
  static const String appName = 'Snacks Wholesale';
  static const String defaultState = 'Tamil Nadu';
  static const double gstSplitRatio = 0.5;

  static const Map<String, String> orderStatusLabels = {
    'placed': 'Placed',
    'confirmed': 'Confirmed',
    'packed': 'Packed',
    'dispatched': 'Dispatched',
    'delivered': 'Delivered',
    'cancelled': 'Cancelled',
  };

  static const Map<String, Color> orderStatusColors = {
    'placed': Colors.blue,
    'confirmed': Colors.orange,
    'packed': Colors.purple,
    'dispatched': Colors.indigo,
    'delivered': Colors.green,
    'cancelled': Colors.red,
  };

  static const Map<String, IconData> orderStatusIcons = {
    'placed': Icons.receipt_long,
    'confirmed': Icons.check_circle_outline,
    'packed': Icons.inventory_2,
    'dispatched': Icons.local_shipping,
    'delivered': Icons.done_all,
    'cancelled': Icons.cancel,
  };

  static const List<String> orderStatusSequence = [
    'placed',
    'confirmed',
    'packed',
    'dispatched',
    'delivered',
  ];

  static const Map<String, String> availabilityLabels = {
    'inStock': 'In Stock',
    'lowStock': 'Low Stock',
    'outOfStock': 'Out of Stock',
  };

  static const double minTouchTarget = 44.0;
  static const double minFontSize = 12.0;
}
