/// Clean category entity.
///
/// Trap: DummyJSON `/products/categories` returns objects, not plain
/// strings: `{"slug": "smartphones", "name": "Smartphones", "url": "..."}`.
/// Use `slug` in `/products/category/{slug}` and `name` for display.
class ProductCategory {
  final String slug;
  final String name;
  final String url;

  const ProductCategory({
    required this.slug,
    required this.name,
    required this.url,
  });
}
