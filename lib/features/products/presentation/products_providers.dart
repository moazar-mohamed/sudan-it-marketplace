import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../cities/presentation/city_providers.dart';
import '../../companies/domain/entities/company.dart';
import '../../companies/presentation/companies_providers.dart';
import '../data/datasources/firestore_products_remote_data_source.dart';
import '../data/datasources/products_remote_data_source.dart';
import '../data/repositories/products_repository_impl.dart';
import '../domain/entities/product.dart';
import '../domain/repositories/products_repository.dart';

final productsRemoteDataSourceProvider = Provider<ProductsRemoteDataSource>((
  ref,
) {
  return FirestoreProductsRemoteDataSource();
});

final productsRepositoryProvider = Provider<ProductsRepository>((ref) {
  return ProductsRepositoryImpl(ref.watch(productsRemoteDataSourceProvider));
});

/// Products published by companies in Firestore.
final firestoreProductsStreamProvider = StreamProvider<List<Product>>((ref) {
  return ref.watch(productsRepositoryProvider).watchMarketplaceProducts();
});

/// Keeps only products a customer may see: those of an active company.
/// A product whose company is deactivated, rejected, pending or deleted is
/// hidden, and reappears as soon as the company is active again. While the
/// company list has not loaded (`companies == null`) company products stay
/// hidden rather than flashing. Products with no company are kept.
///
/// With a [cityId], the products of companies that serve that city come first;
/// the others stay, after them (a customer may be ordering for someone in
/// another city). Each group keeps the order it had.
List<Product> productsOfActiveCompanies(
  List<Product> products,
  List<Company>? companies, {
  String? cityId,
}) {
  final activeIds = companies == null
      ? const <String>{}
      : {
          for (final company in companies)
            if (company.isActive) company.id,
        };
  final servingIds = companies == null
      ? const <String>{}
      : {
          for (final company in companies)
            if (company.isActive && company.servesCity(cityId)) company.id,
        };
  final visible = products.where((product) {
    final companyId = product.companyId;
    if (companyId == null || companyId.isEmpty) {
      return true;
    }
    return activeIds.contains(companyId);
  }).toList();
  if (cityId == null) {
    return visible;
  }
  bool serves(Product product) {
    final companyId = product.companyId;
    return companyId == null ||
        companyId.isEmpty ||
        servingIds.contains(companyId);
  }

  return [
    ...visible.where(serves),
    ...visible.where((product) => !serves(product)),
  ];
}

/// Whether a product's company serves the customer's chosen city, or null when
/// no city is chosen (then no product comes first).
final productServesCityProvider = Provider<bool Function(Product)?>((ref) {
  final cityId = ref.watch(cityFilterProvider);
  final companies = ref.watch(firestoreCompaniesStreamProvider).asData?.value;
  if (cityId == null || companies == null) return null;
  final serving = {
    for (final company in companies)
      if (company.isActive && company.servesCity(cityId)) company.id,
  };
  return (product) {
    final companyId = product.companyId;
    return companyId == null ||
        companyId.isEmpty ||
        serving.contains(companyId);
  };
});

/// Drops products with no units left. The marketplace query already filters
/// on the server; this keeps the rule in one testable place and covers any
/// stale or cached snapshot.
List<Product> productsWithStock(List<Product> products) =>
    products.where((product) => product.hasStock).toList();

/// Customer-facing catalogue: the in-stock products of active companies.
/// Nothing here is made up: no demo products.
final marketplaceProductsProvider = Provider<List<Product>>((ref) {
  final remote =
      ref.watch(firestoreProductsStreamProvider).asData?.value ??
      const <Product>[];
  final companies = ref.watch(firestoreCompaniesStreamProvider).asData?.value;
  final cityId = ref.watch(cityFilterProvider);
  return productsWithStock(
    productsOfActiveCompanies(remote, companies, cityId: cityId),
  );
});

/// The product as the marketplace currently stands, for a screen that was
/// opened earlier (a stale card or a direct link).
///
/// Once the catalogue has loaded, a product that is no longer listed (sold
/// out, or its company went inactive) is treated as out of stock so it cannot
/// be bought from an old screen; a listed product takes its latest stock. Any
/// state where the catalogue has not loaded keeps the snapshot. The order
/// transaction still re-checks stock on submit.
Product resolveLiveProduct(
  Product snapshot,
  AsyncValue<List<Product>> catalogue,
) {
  final listed = catalogue.asData?.value;
  if (listed == null) {
    return snapshot;
  }
  for (final product in listed) {
    if (product.id == snapshot.id) {
      return product;
    }
  }
  return snapshot.withStockCount(0);
}

final companyProductsStreamProvider =
    StreamProvider.family<List<Product>, String>((ref, companyId) {
      if (companyId.isEmpty) {
        return Stream.value(const []);
      }
      return ref
          .watch(productsRepositoryProvider)
          .watchCompanyProducts(companyId);
    });
