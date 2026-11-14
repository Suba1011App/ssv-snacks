import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/models/user_model.dart';
import '../../shared/models/order_model.dart';
import '../../shared/models/product_model.dart';
import '../../shared/models/category_model.dart';
import 'demo_data.dart';

final demoRoleProvider = StateProvider<UserRole>((ref) => UserRole.retailer);

final demoCurrentUserProvider = Provider<AppUser>((ref) {
  final role = ref.watch(demoRoleProvider);
  switch (role) {
    case UserRole.owner:
      return DemoData.ownerUser;
    case UserRole.rep:
      return DemoData.repUser;
    case UserRole.retailer:
      return DemoData.retailerUser;
  }
});

final demoOrdersProvider = Provider<List<Order>>((ref) => DemoData.orders);

final demoRetailerOrdersProvider = Provider<List<Order>>((ref) {
  final user = ref.watch(demoCurrentUserProvider);
  return DemoData.orders
      .where((o) => o.retailerId == user.retailerId)
      .toList();
});

final demoRepOrdersProvider = Provider<List<Order>>((ref) {
  final user = ref.watch(demoCurrentUserProvider);
  final assignedRetailerIds = DemoData.retailers
      .where((r) => r.repId == user.repId)
      .map((r) => r.id)
      .toSet();
  return DemoData.orders
      .where((o) => assignedRetailerIds.contains(o.retailerId))
      .toList();
});

final demoCategoriesProvider =
    Provider<List<Category>>((ref) => DemoData.categories);

final demoProductsProvider =
    Provider<List<Product>>((ref) => DemoData.products);

final demoSelectedCategoryProvider = StateProvider<String?>((ref) => null);

final demoSearchQueryProvider = StateProvider<String>((ref) => '');

final demoFilteredProductsProvider = Provider<List<Product>>((ref) {
  final products = ref.watch(demoProductsProvider);
  final category = ref.watch(demoSelectedCategoryProvider);
  final query = ref.watch(demoSearchQueryProvider).toLowerCase();

  var filtered = products.where((p) => p.active).toList();

  if (category != null) {
    filtered = filtered.where((p) => p.categoryId == category).toList();
  }

  if (query.isNotEmpty) {
    filtered =
        filtered.where((p) => p.name.toLowerCase().contains(query)).toList();
  }

  return filtered;
});
