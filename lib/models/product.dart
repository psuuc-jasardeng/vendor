class Product {
  final String id;
  final String name;
  final double price;
  final String unit;
  final String? description;
  final List<String> imagePaths;
  final bool isAvailable;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    this.unit = 'kg',
    this.description,
    this.imagePaths = const [],
    this.isAvailable = true,
  });

  Product copyWith({
    String? id,
    String? name,
    double? price,
    String? unit,
    String? description,
    List<String>? imagePaths,
    bool? isAvailable,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      unit: unit ?? this.unit,
      description: description ?? this.description,
      imagePaths: imagePaths ?? this.imagePaths,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }
}
