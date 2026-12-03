import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../offers/domain/offer_pricing.dart';
import '../../domain/entities/product.dart';

class ProductModel {
  ProductModel._();

  static Product fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final map = doc.data() ?? const <String, dynamic>{};
    final rawSpecs = map['specifications'];
    final specs = <String, String>{};
    if (rawSpecs is Map) {
      rawSpecs.forEach((key, value) {
        specs['$key'] = '$value';
      });
    }
    final rawCreatedAt = map['createdAt'];
    final mainImage = map['imageUrl'] as String?;
    final rawImages = map['imageUrls'];
    final images = <String>[
      if (rawImages is List)
        for (final u in rawImages)
          if (u is String && u.trim().isNotEmpty) u.trim(),
    ].take(5).toList();
    final rawOfferEndsAt = map['offerEndsAt'];
    return Product(
      id: doc.id,
      name: map['name'] as String? ?? '',
      price: (map['price'] as num?)?.toDouble(),
      currency: map['currency'] as String? ?? 'SDG',
      imageUrl: mainImage,
      imageUrls: images.isNotEmpty
          ? images
          : (mainImage != null && mainImage.trim().isNotEmpty
                ? [mainImage.trim()]
                : const []),
      companyId: map['companyId'] as String?,
      companyName: map['companyName'] as String?,
      categoryId: map['categoryId'] as String?,
      description: map['description'] as String?,
      brand: (map['brand'] as String? ?? '').trim(),
      inStock: map['inStock'] as bool? ?? true,
      stockCount: (map['stockCount'] as num?)?.toInt() ?? 0,
      specifications: specs,
      isDeliveryAvailable: map['isDeliveryAvailable'] as bool? ?? true,
      isInstallationAvailable: map['isInstallationAvailable'] as bool? ?? false,
      installationPrice: (map['installationPrice'] as num?)?.toDouble(),
      offerPrice: (map['offerPrice'] as num?)?.toDouble(),
      offerEndsAt: rawOfferEndsAt is Timestamp ? rawOfferEndsAt.toDate() : null,
      offerBadge: OfferBadge.parse(map['offerBadge']),
      createdAt: rawCreatedAt is Timestamp ? rawCreatedAt.toDate() : null,
      // Set only by Platform Admin; the app never writes them, so a company's
      // edit leaves them as they are.
      hidden: map['hidden'] == true,
      hiddenReason: map['hiddenReason'] as String? ?? '',
      // Set only by the company web panel; anything else reads as published.
      status: map['status'] == 'draft' || map['status'] == 'archived'
          ? map['status'] as String
          : 'published',
      priceUsd: _positive(map['priceUsd']),
      offerPriceUsd: _positive(map['offerPriceUsd']),
      installationPriceUsd: _positive(map['installationPriceUsd']),
      usdRateApplied: _positive(map['usdRateApplied']),
      condition: Product.conditions.contains(map['condition'])
          ? map['condition'] as String
          : 'new',
      warrantyMonths:
          map['warrantyMonths'] is int &&
              (map['warrantyMonths'] as int) > 0 &&
              (map['warrantyMonths'] as int) <= 120
          ? map['warrantyMonths'] as int
          : 0,
    );
  }

  static double? _positive(Object? value) {
    final number = value is num ? value.toDouble() : null;
    return number != null && number > 0 ? number : null;
  }

  /// Fields shared by create and update. Installation price is stored only
  /// when installation is enabled so the two settings can never disagree.
  static Map<String, dynamic> toFirestoreFields(Product product) {
    return {
      'id': product.id,
      'companyId': product.companyId ?? '',
      'companyName': product.companyName ?? '',
      'name': product.name,
      'imageUrl': product.imageUrl ?? '',
      // Reference into the official `categories` collection. Null means no
      // category has been assigned; existing products are never migrated.
      'categoryId': product.categoryId,
      // null (not 0) when the company left the price out.
      'price': product.price,
      'currency': product.currency,
      'stockCount': product.stockCount,
      'inStock': product.inStock,
      'description': product.description ?? '',
      'brand': product.brand.trim(),
      'specifications': product.specifications,
      'isDeliveryAvailable': product.isDeliveryAvailable,
      'isInstallationAvailable': product.isInstallationAvailable,
      'installationPrice': product.isInstallationAvailable
          ? (product.installationPrice ?? 0)
          : null,
      // An offer lives on the product; null fields mean no offer.
      'offerPrice': product.offerPrice,
      'offerEndsAt': product.offerPrice == null || product.offerEndsAt == null
          ? null
          : Timestamp.fromDate(product.offerEndsAt!),
      'offerBadge': product.offerPrice == null
          ? null
          : product.offerBadge?.name,
      // A product priced in dollars keeps what the company typed, beside the
      // pounds above (worked out from usdRateApplied); null in pounds.
      'priceUsd': product.priceUsd,
      'offerPriceUsd': product.offerPrice == null || product.priceUsd == null
          ? null
          : product.offerPriceUsd,
      'installationPriceUsd':
          product.isInstallationAvailable && product.priceUsd != null
          ? product.installationPriceUsd
          : null,
      'usdRateApplied': product.priceUsd == null
          ? null
          : product.usdRateApplied,
      'condition': product.condition,
      'warrantyMonths': product.warrantyMonths,
    };
  }
}
