import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/product.dart';

// Dummy sample products
final List<Product> _sampleProducts = [
  const Product(
    id: '1',
    name: 'Yellowfin',
    price: 320,
    unit: 'kg',
    imagePaths: [],
    isAvailable: true,
  ),
  const Product(
    id: '2',
    name: 'Yellowfin',
    price: 320,
    unit: 'kg',
    imagePaths: [],
    isAvailable: false,
  ),
  const Product(
    id: '3',
    name: 'Yellowfin',
    price: 320,
    unit: 'kg',
    imagePaths: [],
    isAvailable: true,
  ),
  const Product(
    id: '4',
    name: 'Yellowfin',
    price: 320,
    unit: 'kg',
    imagePaths: [],
    isAvailable: false,
  ),
  const Product(
    id: '5',
    name: 'Yellowfin',
    price: 320,
    unit: 'kg',
    imagePaths: [],
    isAvailable: false,
  ),
];

class ProductsNotifier extends StateNotifier<List<Product>> {
  ProductsNotifier() : super(_sampleProducts);

  void addProduct(Product product) {
    state = [...state, product];
  }

  void updateProduct(Product updatedProduct) {
    state = [
      for (final p in state)
        if (p.id == updatedProduct.id) updatedProduct else p
    ];
  }

  void toggleAvailability(String productId) {
    state = [
      for (final p in state)
        if (p.id == productId) p.copyWith(isAvailable: !p.isAvailable) else p
    ];
  }

  void deleteProduct(String productId) {
    state = state.where((p) => p.id != productId).toList();
  }

  List<Product> get availableProducts =>
      state.where((p) => p.isAvailable).toList();

  List<Product> get unavailableProducts =>
      state.where((p) => !p.isAvailable).toList();
}

final productsProvider =
    StateNotifierProvider<ProductsNotifier, List<Product>>(
  (ref) => ProductsNotifier(),
);

// Filter enum
enum ProductFilter { all, available, unavailable }

final productFilterProvider = StateProvider<ProductFilter>(
  (ref) => ProductFilter.all,
);

final filteredProductsProvider = Provider<List<Product>>((ref) {
  final products = ref.watch(productsProvider);
  final filter = ref.watch(productFilterProvider);

  switch (filter) {
    case ProductFilter.all:
      return products;
    case ProductFilter.available:
      return products.where((p) => p.isAvailable).toList();
    case ProductFilter.unavailable:
      return products.where((p) => !p.isAvailable).toList();
  }
});

// Vendor info provider
final vendorNameProvider = StateProvider<String>((ref) => 'Jaymar');
final isLiveProvider = StateProvider<bool>((ref) => false);
final todaysSalesProvider = StateProvider<double>((ref) => 4689.0);
final buyersNearbyProvider = StateProvider<int>((ref) => 10);
final orderRequestsProvider = StateProvider<int>((ref) => 3);
