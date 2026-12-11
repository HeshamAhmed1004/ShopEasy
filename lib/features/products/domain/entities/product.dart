// TODO: Add the product entity used by the UI.
/// Clean Product entity — the only Product type the UI and Cubits use.
///
/// It has NO JSON code. Turning DummyJSON JSON into a Product is the
/// data layer's job (`ProductModel.fromJson`); the domain layer just
/// describes what a product *is*.
class Product {
  final int id;
  final String title;
  final String description;
  final String category; // slug, e.g. "smartphones"
  final double price;
  final double discountPercentage;
  final double rating;
  final int stock;
  final String? brand; // DummyJSON leaves brand out on some products
  final String thumbnail; // single image used on cards
  final List<String> images; // gallery used on the details screen
  final List<String> tags;

  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.discountPercentage,
    required this.rating,
    required this.stock,
    required this.brand,
    required this.thumbnail,
    required this.images,
    required this.tags,
  });

  /// Price after discount, e.g. $9.99 with 10.48% off -> about $8.94.

  double get discountedPrice =>
      double.parse((price * (1 - discountPercentage / 100)).toStringAsFixed(2));
  bool get isInStock => stock > 0;
}
