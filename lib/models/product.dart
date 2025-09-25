class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final List<String> colors; // hex strings
  final List<String> sizes; // e.g. ['S','M','L','XL']
  final String category;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.colors,
    required this.sizes,
    required this.category,
  });

  factory Product.fromMap(String id, Map<String, dynamic> data) => Product(
    id: id,
    name: data['name'] ?? '',
    description: data['description'] ?? '',
    price: (data['price'] ?? 0).toDouble(),
    imageUrl: data['imageUrl'] ?? '',
    colors: List<String>.from(data['colors'] ?? []),
    sizes: List<String>.from(data['sizes'] ?? []),
    category: data['category'] ?? 'general',
  );

  Map<String, dynamic> toMap() => {
    'name': name,
    'description': description,
    'price': price,
    'imageUrl': imageUrl,
    'colors': colors,
    'sizes': sizes,
    'category': category,
  };
}
