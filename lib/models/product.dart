class Product {
  final String barcode;
  final String? name;
  final String? brand;
  final String? imageUrl;
  final String? nutriscore;
  final String? country;

  Product({
    required this.barcode,
    this.name,
    this.brand,
    this.imageUrl,
    this.nutriscore,
    this.country,
  });

  factory Product.fromJson(String barcode, Map<String, dynamic> json) {
    final product = json['product'] as Map<String, dynamic>? ?? {};

    return Product(
      barcode: barcode,
      name: product['product_name'] as String?,
      brand: product['brands'] as String?,
      imageUrl: product['image_url'] as String?,
      nutriscore: product['nutriscore_grade'] as String?,
      country: product['countries'] as String?,
    );
  }
}
