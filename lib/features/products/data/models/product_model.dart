// TODO: Add ProductModel and ProductsPage JSON serialization.
import '../../domain/entities/product.dart';

/// Data-layer version of [Product]: knows how to read/write DummyJSON.
///
/// Traps handled here:
/// - `price`, `discountPercentage` and `rating` are JSON numbers, so parse
///   them as `num` then `.toDouble()` — a plain `as double` crashes on `10`.
/// - `brand` can be missing on some products, so it stays nullable.
/// - `images` is a list of URLs; `thumbnail` is the single card image.
class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.title,
    required super.description,
    required super.category,
    required super.price,
    required super.discountPercentage,
    required super.rating,
    required super.stock,
    required super.brand,
    required super.thumbnail,
    required super.images,
    required super.tags,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      price: (json['price'] as num?)?.toDouble() ?? 0,
      discountPercentage:
          (json['discountPercentage'] as num?)?.toDouble() ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      brand: json['brand'] as String?,
      thumbnail: (json['thumbnail'] ?? '').toString(),
      images: (json['images'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      tags: (json['tags'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'price': price,
      'discountPercentage': discountPercentage,
      'rating': rating,
      'stock': stock,
      'brand': brand,
      'thumbnail': thumbnail,
      'images': images,
      'tags': tags,
    };
  }
}

/// One page of a DummyJSON list endpoint.
///
/// The API never returns a bare list — it returns
/// `{products: [...], total: 194, skip: 0, limit: 20}`.
/// `total` is what pagination uses to know when to stop.
class ProductsPage {
  final List<Product> products;
  final int total;
  final int skip;
  final int limit;

  const ProductsPage({
    required this.products,
    required this.total,
    required this.skip,
    required this.limit,
  });

  bool get hasMore => skip + products.length < total;

  int get nextSkip => skip + products.length;

  factory ProductsPage.fromJson(Map<String, dynamic> json) {
    final list = json['products'] as List<dynamic>? ?? [];
    return ProductsPage(
      products: list
          .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: (json['total'] as num?)?.toInt() ?? 0,
      skip: (json['skip'] as num?)?.toInt() ?? 0,
      limit: (json['limit'] as num?)?.toInt() ?? 0,
    );
  }

  /// Merge this page with the next one, for infinite scroll.
  /// Keep this page's `skip` (the first page's offset, usually 0):
  /// using next.skip would make hasMore/nextSkip double-count the
  /// combined list and stop pagination early.
  ProductsPage merge(ProductsPage next) {
    return ProductsPage(
      products: [...products, ...next.products],
      total: next.total,
      skip: skip,
      limit: next.limit,
    );
  }
}
