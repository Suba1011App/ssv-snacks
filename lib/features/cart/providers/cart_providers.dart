import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../shared/models/product_model.dart';
import '../../../shared/utils/gst_calculator.dart';

class CartItem {
  final String productId;
  final String variantId;
  final String productName;
  final String packLabel;
  final String hsn;
  final double unitPrice;
  final double gstRate;
  final double mrp;
  final int packetsPerCarton;
  final int cartons;
  final int packets;

  const CartItem({
    required this.productId,
    required this.variantId,
    required this.productName,
    required this.packLabel,
    required this.hsn,
    required this.unitPrice,
    required this.gstRate,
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
      hsn: hsn,
      unitPrice: unitPrice,
      gstRate: gstRate,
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
          hsn: product.hsn,
          unitPrice: variant.price,
          gstRate: product.gstRate,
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

  void reorderFromItems(List<dynamic> items) {
    final newState = <String, CartItem>{};
    for (final item in items) {
      final map = item as Map<String, dynamic>;
      final key = '${map['productId']}_${map['variantId']}';
      newState[key] = CartItem(
        productId: map['productId'] ?? '',
        variantId: map['variantId'] ?? '',
        productName: map['name'] ?? '',
        packLabel: '',
        hsn: map['hsn'] ?? '',
        unitPrice: (map['unitPrice'] ?? 0).toDouble(),
        gstRate: (map['gstRate'] ?? 0).toDouble(),
        mrp: 0,
        packetsPerCarton: 1,
        cartons: (map['cartons'] ?? 0) as int,
        packets: (map['packets'] ?? 0) as int,
      );
    }
    state = newState;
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
  double taxable = 0;
  double cgst = 0;
  double sgst = 0;

  for (final item in items) {
    final line = GstCalculator.calculateLineItem(
      qty: item.totalPackets,
      unitPrice: item.unitPrice,
      gstRate: item.gstRate,
    );
    taxable += line['taxable']!;
    cgst += line['cgst']!;
    sgst += line['sgst']!;
  }

  final subtotal = taxable + cgst + sgst;
  final roundOff = subtotal.roundToDouble() - subtotal;
  final grandTotal = subtotal + roundOff;

  return {
    'taxable': taxable,
    'cgst': cgst,
    'sgst': sgst,
    'roundOff': roundOff,
    'grandTotal': grandTotal,
  };
});

final minOrderValueProvider = StreamProvider<double>((ref) {
  return FirebaseFirestore.instance
      .collection('settings')
      .doc('business')
      .snapshots()
      .map((snap) => (snap.data()?['minOrderValue'] ?? 0).toDouble());
});

final placeOrderProvider = Provider<Future<String> Function()>((ref) {
  return () async {
    final cart = ref.read(cartProvider);
    final breakup = ref.read(cartGstBreakupProvider);
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('Not signed in');

    final userDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();
    final retailerId = userDoc.data()?['retailerId'] as String?;
    if (retailerId == null) throw Exception('Retailer not found');

    final retailerDoc = await FirebaseFirestore.instance
        .collection('retailers')
        .doc(retailerId)
        .get();
    final retailerData = retailerDoc.data() ?? {};

    final items = cart.values.map((item) {
      final line = GstCalculator.calculateLineItem(
        qty: item.totalPackets,
        unitPrice: item.unitPrice,
        gstRate: item.gstRate,
      );
      return {
        'productId': item.productId,
        'variantId': item.variantId,
        'name': '${item.productName} ${item.packLabel}'.trim(),
        'hsn': item.hsn,
        'cartons': item.cartons,
        'packets': item.packets,
        'qty': item.totalPackets,
        'unitPrice': item.unitPrice,
        'gstRate': item.gstRate,
        'taxable': line['taxable'],
        'cgst': line['cgst'],
        'sgst': line['sgst'],
        'igst': 0.0,
        'lineTotal': line['lineTotal'],
        'shortQty': 0,
      };
    }).toList();

    final orderRef = await FirebaseFirestore.instance.collection('orders').add({
      'retailerId': retailerId,
      'retailerSnapshot': {
        'shopName': retailerData['shopName'],
        'ownerName': retailerData['ownerName'],
        'phone': retailerData['phone'],
        'gstin': retailerData['gstin'],
        'address': retailerData['address'],
      },
      'bookedBy': user.uid,
      'status': 'placed',
      'statusHistory': [
        {
          'status': 'placed',
          'at': FieldValue.serverTimestamp(),
          'byUid': user.uid,
        }
      ],
      'items': items,
      'totals': {
        'taxable': breakup['taxable'],
        'cgst': breakup['cgst'],
        'sgst': breakup['sgst'],
        'igst': 0.0,
        'roundOff': breakup['roundOff'],
        'grandTotal': breakup['grandTotal'],
      },
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    ref.read(cartProvider.notifier).clear();
    return orderRef.id;
  };
});
