import 'package:flutter_test/flutter_test.dart';
import 'package:sudan_it_marketplace/features/categories/domain/category_tree.dart';
import 'package:sudan_it_marketplace/features/categories/domain/entities/category.dart';
import 'package:sudan_it_marketplace/features/products/domain/entities/product.dart';
import 'package:sudan_it_marketplace/features/products/domain/related_products.dart';

Category _c(String id, String? parent) => Category(
  id: id,
  name: id,
  description: '',
  iconName: '',
  isActive: true,
  createdAt: DateTime(2026),
  parentId: parent,
);

Product _p(
  String id, {
  String? category,
  String brand = '',
  String companyId = 'c1',
  int stock = 5,
  DateTime? createdAt,
}) => Product(
  id: id,
  name: id,
  price: 100,
  companyId: companyId,
  categoryId: category,
  brand: brand,
  stockCount: stock,
  inStock: stock > 0,
  createdAt: createdAt,
);

void main() {
  final tree = CategoryTree([
    _c('print', null),
    _c('laser', 'print'),
    _c('ink', 'print'),
    _c('net', null),
  ]);
  final self = _p('self', category: 'laser', brand: 'HP');
  List<String> ids(List<Product> list) => [for (final p in list) p.id];

  test(
    'same category first, then the family, then the same brand; never itself',
    () {
      final list = [
        self,
        _p('brandOnly', category: 'net', brand: 'hp '),
        _p('family', category: 'ink'),
        _p('same', category: 'laser'),
        _p('familyBrand', category: 'ink', brand: 'HP'),
        _p('unrelated', category: 'net', brand: 'Cisco'),
        _p('parent', category: 'print'),
      ];
      expect(ids(relatedProducts(self, list, tree)), [
        'same',
        'familyBrand',
        'family',
        'parent',
        'brandOnly',
      ]);
    },
  );

  test('within a step: the city first, then in stock, then the newest', () {
    final list = [
      _p('old', category: 'laser', createdAt: DateTime(2026, 1, 1)),
      _p('new', category: 'laser', createdAt: DateTime(2026, 1, 5)),
      _p(
        'soldOut',
        category: 'laser',
        stock: 0,
        createdAt: DateTime(2026, 1, 9),
      ),
      _p(
        'far',
        category: 'laser',
        companyId: 'c2',
        createdAt: DateTime(2026, 1, 9),
      ),
    ];
    expect(
      ids(
        relatedProducts(self, list, tree, serves: (p) => p.companyId == 'c1'),
      ),
      ['new', 'old', 'soldOut', 'far'],
    );
  });

  test(
    'keeps to the limit; a product with no category or brand finds nothing',
    () {
      final many = [for (var i = 0; i < 12; i++) _p('p$i', category: 'laser')];
      expect(relatedProducts(self, many, tree), hasLength(8));
      expect(relatedProducts(_p('bare'), many, tree), isEmpty);
    },
  );
}
