import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../shared/models/product_model.dart';
import '../../../shared/models/category_model.dart';

final categoriesProvider = StreamProvider<List<Category>>((ref) {
  return FirebaseFirestore.instance
      .collection('categories')
      .where('active', isEqualTo: true)
      .orderBy('sortOrder')
      .snapshots()
      .map((snap) => snap.docs.map((d) => Category.fromFirestore(d)).toList());
});

final selectedCategoryProvider = StateProvider<String?>((ref) => null);

final searchQueryProvider = StateProvider<String>((ref) => '');

final productsProvider = StreamProvider<List<Product>>((ref) {
  final category = ref.watch(selectedCategoryProvider);

  Query<Map<String, dynamic>> query = FirebaseFirestore.instance
      .collection('products')
      .where('active', isEqualTo: true);

  if (category != null) {
    query = query.where('categoryId', isEqualTo: category);
  }

  return query.snapshots().map(
    (snap) => snap.docs.map((d) => Product.fromFirestore(d)).toList(),
  );
});

final filteredProductsProvider = Provider<AsyncValue<List<Product>>>((ref) {
  final products = ref.watch(productsProvider);
  final search = ref.watch(searchQueryProvider).toLowerCase().trim();

  return products.whenData((list) {
    if (search.isEmpty) return list;
    return list.where((p) {
      return p.name.toLowerCase().contains(search) ||
          p.variants.any((v) => v.packLabel.toLowerCase().contains(search));
    }).toList();
  });
});
