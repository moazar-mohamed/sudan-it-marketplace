import 'package:flutter/widgets.dart';

import '../../../core/localization/l10n_extension.dart';

/// «جديد» / «مستعمل» / «مجدّد» for a product's condition.
String productConditionLabel(BuildContext context, String condition) =>
    switch (condition) {
      'used' => context.l10n.productConditionUsed,
      'refurbished' => context.l10n.productConditionRefurbished,
      _ => context.l10n.productConditionNew,
    };

/// «ضمان سنة» / «ضمان 6 أشهر», or null when the product has none.
String? productWarrantyLabel(BuildContext context, int months) {
  if (months <= 0) return null;
  if (months % 12 == 0) return context.l10n.productWarrantyYears(months ~/ 12);
  return context.l10n.productWarrantyMonthsCount(months);
}
