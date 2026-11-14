import 'package:cloud_firestore/cloud_firestore.dart';

enum Availability {
  inStock,
  lowStock,
  outOfStock;

  static Availability fromString(String value) =>
      Availability.values.firstWhere(
        (e) => e.name == value,
        orElse: () => Availability.outOfStock,
      );

  String get label {
    switch (this) {
      case Availability.inStock:
        return 'In Stock';
      case Availability.lowStock:
        return 'Low Stock';
      case Availability.outOfStock:
        return 'Out of Stock';
    }
  }
}

class Variant {
  final String variantId;
  final String packLabel;
  final int packetsPerCarton;
  final double mrp;
  final String sku;
  final double price;

  const Variant({
    required this.variantId,
    required this.packLabel,
    required this.packetsPerCarton,
    required this.mrp,
    required this.sku,
    required this.price,
  });

  double get cartonPrice => price * packetsPerCarton;

  Variant copyWith({
    String? variantId,
    String? packLabel,
    int? packetsPerCarton,
    double? mrp,
    String? sku,
    double? price,
  }) {
    return Variant(
      variantId: variantId ?? this.variantId,
      packLabel: packLabel ?? this.packLabel,
      packetsPerCarton: packetsPerCarton ?? this.packetsPerCarton,
      mrp: mrp ?? this.mrp,
      sku: sku ?? this.sku,
      price: price ?? this.price,
    );
  }

  factory Variant.fromJson(Map<String, dynamic> json) {
    return Variant(
      variantId: json['variantId'] as String,
      packLabel: json['packLabel'] as String,
      packetsPerCarton: json['packetsPerCarton'] as int,
      mrp: (json['mrp'] as num).toDouble(),
      sku: json['sku'] as String,
      price: (json['price'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'variantId': variantId,
      'packLabel': packLabel,
      'packetsPerCarton': packetsPerCarton,
      'mrp': mrp,
      'sku': sku,
      'price': price,
    };
  }
}

class Product {
  final String id;
  final String name;
  final String categoryId;
  final String hsn;
  final double gstRate;
  final String? imageUrl;
  final bool active;
  final Availability availability;
  final List<Variant> variants;

  const Product({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.hsn,
    required this.gstRate,
    this.imageUrl,
    this.active = true,
    this.availability = Availability.inStock,
    this.variants = const [],
  });

  Product copyWith({
    String? id,
    String? name,
    String? categoryId,
    String? hsn,
    double? gstRate,
    String? imageUrl,
    bool? active,
    Availability? availability,
    List<Variant>? variants,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      hsn: hsn ?? this.hsn,
      gstRate: gstRate ?? this.gstRate,
      imageUrl: imageUrl ?? this.imageUrl,
      active: active ?? this.active,
      availability: availability ?? this.availability,
      variants: variants ?? this.variants,
    );
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      name: json['name'] as String,
      categoryId: json['categoryId'] as String,
      hsn: json['hsn'] as String,
      gstRate: (json['gstRate'] as num).toDouble(),
      imageUrl: json['imageUrl'] as String?,
      active: json['active'] as bool? ?? true,
      availability: Availability.fromString(
        json['availability'] as String? ?? 'inStock',
      ),
      variants: (json['variants'] as List<dynamic>?)
              ?.map((v) => Variant.fromJson(v as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'categoryId': categoryId,
      'hsn': hsn,
      'gstRate': gstRate,
      if (imageUrl != null) 'imageUrl': imageUrl,
      'active': active,
      'availability': availability.name,
      'variants': variants.map((v) => v.toJson()).toList(),
    };
  }

  factory Product.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Product.fromJson({'id': doc.id, ...data});
  }

  Map<String, dynamic> toFirestore() => toJson()..remove('id');
}
