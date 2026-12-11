// TODO: Add category slug and name model.
import '../../domain/entities/category.dart';

/// Data-layer version of [ProductCategory]: knows the DummyJSON shape.
///
/// The endpoint returns a list of objects (`slug` / `name` / `url`),
/// not plain strings — see the entity for why that matters.
class ProductCategoryModel extends ProductCategory {
  const ProductCategoryModel({
    required super.slug,
    required super.name,
    required super.url,
  });

  factory ProductCategoryModel.fromJson(Map<String, dynamic> json) {
    return ProductCategoryModel(
      slug: (json['slug'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      url: (json['url'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'slug': slug,
      'name': name,
      'url': url,
    };
  }
}
