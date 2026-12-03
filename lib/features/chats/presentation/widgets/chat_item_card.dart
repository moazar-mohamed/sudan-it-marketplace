import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../categories/domain/entities/category.dart';
import '../../../categories/presentation/category_label.dart';
import '../../../categories/presentation/category_providers.dart';
import '../../../company_services/domain/entities/company_service.dart';
import '../../../company_services/presentation/company_service_providers.dart';
import '../../../customer_dashboard/presentation/site/site_look.dart';
import '../../../products/domain/entities/product.dart';
import '../../../products/presentation/product_details_screen.dart';
import '../../../products/presentation/products_providers.dart';
import '../../../services/domain/entities/catalog_service.dart';
import '../../../services/presentation/service_details_screen.dart';
import '../../../services/presentation/service_providers.dart';
import '../../domain/entities/chat_conversation.dart';

/// What a question before ordering is about, at the top of its conversation
/// (the site's `.chat-item`): the picture (or the category's), the name, the
/// price now, whether it is available, and for the customer a link to its
/// page. It shrinks to one line while older messages are being read.
class ChatItemCard extends ConsumerWidget {
  const ChatItemCard({
    super.key,
    required this.conversation,
    required this.isCustomer,
    this.compact = false,
  });

  final ChatConversation conversation;
  final bool isCustomer;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!conversation.isInquiry || conversation.isCompanyChat) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    final categories = ref.watch(categoriesByIdProvider);
    final productId = conversation.productId;
    if (productId != null) {
      // The customer sees the marketplace; the company its own catalogue,
      // sold-out products included.
      final list = isCustomer
          ? ref.watch(firestoreProductsStreamProvider).asData?.value
          : ref
                .watch(companyProductsStreamProvider(conversation.companyId))
                .asData
                ?.value;
      Product? product;
      for (final p in list ?? const <Product>[]) {
        if (p.id == productId) product = p;
      }
      final found = product;
      return _Card(
        key: const ValueKey('chat-item-card'),
        image: (found?.imageUrl ?? '').trim(),
        category: categories[found?.categoryId],
        colorKey: productId,
        fallbackKey: 'box',
        name: found?.name ?? conversation.productName,
        price: found?.salePrice,
        available: list == null ? null : (found?.isAvailable ?? false),
        linkLabel: l10n.chatItemViewProduct,
        compact: compact,
        onTap: isCustomer && found != null
            ? () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ProductDetailsScreen(product: found),
                ),
              )
            : null,
      );
    }
    final links =
        ref.watch(allActiveCompanyServicesProvider).asData?.value ??
        const <CompanyService>[];
    CompanyService? link;
    for (final l in links) {
      if (l.id == conversation.companyServiceId) link = l;
    }
    final services =
        ref.watch(activeServicesProvider(null)).asData?.value ??
        const <CatalogService>[];
    CatalogService? service;
    for (final s in services) {
      if (s.id == link?.serviceId) service = s;
    }
    final found = service;
    return _Card(
      key: const ValueKey('chat-item-card'),
      image: '',
      category: categories[found?.categoryId],
      colorKey: found?.id ?? conversation.id,
      fallbackKey: 'service',
      name: found?.name ?? conversation.serviceName,
      price: link?.salePrice,
      available: null,
      linkLabel: l10n.chatItemViewService,
      compact: compact,
      onTap: isCustomer && found != null
          ? () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ServiceDetailsScreen(service: found),
              ),
            )
          : null,
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    super.key,
    required this.image,
    required this.category,
    required this.colorKey,
    required this.fallbackKey,
    required this.name,
    required this.price,
    required this.available,
    required this.linkLabel,
    required this.compact,
    required this.onTap,
  });

  final String image;
  final Category? category;
  final String colorKey;
  final String fallbackKey;
  final String name;
  final double? price;

  /// Null while unknown (still loading, or a service).
  final bool? available;
  final String linkLabel;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final color = siteCategoryColor(category, colorKey);
    final size = compact ? 32.0 : 56.0;
    final priceText = Text(
      price == null ? l10n.sitePriceOnRequest : sitePrice(context, price!),
      style: AppTextStyles.bodyStrong.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w800,
        color: colors.price,
      ),
    );
    final pill = available == null
        ? null
        : SitePill(
            label: available!
                ? l10n.chatItemAvailable
                : l10n.chatItemUnavailable,
            background: available! ? colors.successSubtle : colors.errorSubtle,
            foreground: available! ? colors.successText : colors.errorText,
            fontSize: 11,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
          );
    final title = Text(
      name,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTextStyles.bodyStrong.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w700,
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Material(
        color: colors.bgSubtle,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: colors.borderDefault),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: AnimatedPadding(
            duration: const Duration(milliseconds: 150),
            padding: EdgeInsets.symmetric(
              horizontal: 10,
              vertical: compact ? 6 : 10,
            ),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: image.isEmpty ? color : colors.surface,
                    borderRadius: BorderRadius.circular(compact ? 8 : 12),
                  ),
                  clipBehavior: Clip.antiAlias,
                  alignment: Alignment.center,
                  child: image.isNotEmpty
                      ? Image.network(
                          image,
                          width: size,
                          height: size,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => SiteGlyph(
                            emoji: siteCategoryEmoji(category, fallbackKey),
                            size: compact ? 18 : 24,
                          ),
                        )
                      : SiteGlyph(
                          emoji: siteCategoryEmoji(category, fallbackKey),
                          size: compact ? 18 : 24,
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: compact
                      ? Row(
                          children: [
                            Flexible(child: title),
                            const SizedBox(width: 10),
                            priceText,
                            if (pill != null) ...[
                              const SizedBox(width: 8),
                              pill,
                            ],
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            title,
                            const SizedBox(height: 3),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                priceText,
                                ?pill,
                                if (category != null)
                                  Text(
                                    category!.localizedName(context),
                                    style: AppTextStyles.caption.copyWith(
                                      fontSize: 12,
                                      color: colors.textSecondary,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                ),
                if (onTap != null) ...[
                  const SizedBox(width: 8),
                  if (!compact)
                    Text(
                      linkLabel,
                      style: AppTextStyles.bodyStrong.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: colors.textBrand,
                      ),
                    ),
                  Icon(Icons.chevron_left, size: 18, color: colors.textBrand),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
