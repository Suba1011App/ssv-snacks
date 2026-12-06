import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/models/product_model.dart';

class CartItem {
  final String productId;
  final String variantId;
  final String productName;
  final String packLabel;
  final double unitPrice;
  final double mrp;
  final int packetsPerCarton;
  final int cartons;
  final int packets;

  const CartItem({
    required this.productId,
    required this.variantId,
    required this.productName,
    required this.packLabel,
    required this.unitPrice,
    required this.mrp,
    required this.packetsPerCarton,
    required this.cartons,
    required this.packets,
  });

  String get key => '${productId}_$variantId';
  int get totalPackets => cartons * packetsPerCarton + packets;

  CartItem copyWith({int? cartons, int? packets}) {
    return CartItem(
      productId: productId,
      variantId: variantId,
      productName: productName,
      packLabel: packLabel,
      unitPrice: unitPrice,
      mrp: mrp,
      packetsPerCarton: packetsPerCarton,
      cartons: cartons ?? this.cartons,
      packets: packets ?? this.packets,
    );
  }
}

class CartNotifier extends StateNotifier<Map<String, CartItem>> {
  CartNotifier() : super({});

  void addItem({
    required Product product,
    required Variant variant,
    required int cartons,
    required int packets,
  }) {
    final key = '${product.id}_${variant.variantId}';
    final existing = state[key];

    if (existing != null) {
      var newPackets = existing.packets + packets;
      var newCartons = existing.cartons + cartons;
      if (newPackets >= variant.packetsPerCarton) {
        newCartons += newPackets ~/ variant.packetsPerCarton;
        newPackets = newPackets % variant.packetsPerCarton;
      }
      state = {
        ...state,
        key: existing.copyWith(cartons: newCartons, packets: newPackets),
      };
    } else {
      state = {
        ...state,
        key: CartItem(
          productId: product.id,
          variantId: variant.variantId,
          productName: product.name,
          packLabel: variant.packLabel,
          unitPrice: variant.price,
          mrp: variant.mrp,
          packetsPerCarton: variant.packetsPerCarton,
          cartons: cartons,
          packets: packets,
        ),
      };
    }
  }

  void updateQuantity(String key, {required int cartons, required int packets}) {
    final existing = state[key];
    if (existing == null) return;
    state = {...state, key: existing.copyWith(cartons: cartons, packets: packets)};
  }

  void removeItem(String key) {
    state = Map.from(state)..remove(key);
  }

  void clear() {
    state = {};
  }
}

final cartProvider =
    StateNotifierProvider<CartNotifier, Map<String, CartItem>>((ref) {
  return CartNotifier();
});

final cartItemCountProvider = Provider<int>((ref) {
  return ref.watch(cartProvider).length;
});

final cartGstBreakupProvider = Provider<Map<String, double>>((ref) {
  final items = ref.watch(cartProvider).values.toList();
  double subtotal = 0;

  for (final item in items) {
    subtotal += item.totalPackets * item.unitPrice;
  }

  final grandTotal = subtotal.roundToDouble();
  final roundOff = grandTotal - subtotal;

  return {
    'subtotal': subtotal,
    'roundOff': roundOff,
    'grandTotal': grandTotal,
  };
});
