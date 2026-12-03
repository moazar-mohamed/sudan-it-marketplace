import '../../categories/domain/category_tree.dart';
import 'entities/product.dart';

/// Up to [limit] products like [product], for the bottom of its page (the
/// site's relatedProducts): the same category first, then its family (the
/// other categories under the same parent), then the same brand. Within each
/// step, products of companies that serve the customer's city come first
/// ([serves]), then those in stock, then the newest.
List<Product> relatedProducts(
  Product product,
  List<Product> products,
  CategoryTree tree, {
  bool Function(Product)? serves,
  int limit = 8,
}) {
  final own = tree.byId(product.categoryId);
  final parentId = own?.parentId;
  final family = own == null
      ? const <String>{}
      : tree.subtreeIds(
          parentId != null && tree.contains(parentId) ? parentId : own.id,
        );
  final brand = product.brand.trim().toLowerCase();
  int score(Product p) {
    var s = 0;
    final category = p.categoryId;
    if (product.categoryId != null && category == product.categoryId) {
      s += 4;
    } else if (category != null && family.contains(category)) {
      s += 2;
    }
    if (brand.isNotEmpty && p.brand.trim().toLowerCase() == brand) s += 1;
    return s;
  }

  final scored = [
    for (var i = 0; i < products.length; i++)
      if (products[i].id != product.id) (products[i], score(products[i]), i),
  ].where((x) => x.$2 > 0).toList();
  int flag(bool first) => first ? 0 : 1;
  scored.sort((a, b) {
    final (pa, sa, ia) = a;
    final (pb, sb, ib) = b;
    if (sa != sb) return sb.compareTo(sa);
    if (serves != null) {
      final city = flag(serves(pa)).compareTo(flag(serves(pb)));
      if (city != 0) return city;
    }
    final stock = flag(pa.isAvailable).compareTo(flag(pb.isAvailable));
    if (stock != 0) return stock;
    final x = pa.createdAt;
    final y = pb.createdAt;
    if (x != null && y != null && x != y) return y.compareTo(x);
    if (x == null && y != null) return 1;
    if (x != null && y == null) return -1;
    return ia.compareTo(ib);
  });
  return [for (final x in scored.take(limit)) x.$1];
}
