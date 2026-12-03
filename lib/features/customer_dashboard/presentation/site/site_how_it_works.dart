import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/localization/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/back_to_top.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../reports/presentation/report_form_screen.dart';
import 'site_detail_parts.dart';
import 'site_guide.dart';
import 'site_look.dart';
import 'site_orders.dart';

/// One step of «كيف يعمل الموقع».
class SiteHowStep {
  const SiteHowStep(this.icon, this.title, this.text);

  final IconData icon;
  final String title;
  final String text;
}

/// The four steps of buying (sictm.net's `customerSteps`).
List<SiteHowStep> siteCustomerSteps(AppLocalizations l10n) => [
  SiteHowStep(
    Icons.search_rounded,
    l10n.siteHowChooseTitle,
    l10n.siteHowChooseText,
  ),
  SiteHowStep(
    Icons.inventory_2_outlined,
    l10n.siteHowPayTitle,
    l10n.siteHowPayText,
  ),
  SiteHowStep(
    Icons.chat_bubble_outline_rounded,
    l10n.siteHowConfirmTitle,
    l10n.siteHowConfirmText,
  ),
  SiteHowStep(
    Icons.place_outlined,
    l10n.siteHowReceiveTitle,
    l10n.siteHowReceiveText,
  ),
];

/// The four steps of selling (sictm.net's `companySteps`).
List<SiteHowStep> siteCompanySteps(AppLocalizations l10n) => [
  SiteHowStep(
    Icons.apartment_rounded,
    l10n.siteHowJoinTitle,
    l10n.siteHowJoinText,
  ),
  SiteHowStep(
    Icons.grid_view_rounded,
    l10n.siteHowStoreTitle,
    l10n.siteHowStoreText,
  ),
  SiteHowStep(
    Icons.notifications_none_rounded,
    l10n.siteHowOrdersTitle,
    l10n.siteHowOrdersText,
  ),
  SiteHowStep(
    Icons.build_outlined,
    l10n.siteHowDeliverTitle,
    l10n.siteHowDeliverText,
  ),
];

/// Numbered steps, one under the other (`.how-steps`).
class SiteHowSteps extends StatelessWidget {
  const SiteHowSteps({super.key, required this.steps});

  final List<SiteHowStep> steps;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          Container(
            key: ValueKey('site-how-step-$i'),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: colors.borderDefault),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 54,
                  height: 54,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        top: 6,
                        left: 0,
                        right: 6,
                        bottom: 0,
                        child: Container(
                          decoration: BoxDecoration(
                            color: colors.brandPrimarySubtle,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            steps[i].icon,
                            size: 24,
                            color: colors.textBrand,
                          ),
                        ),
                      ),
                      PositionedDirectional(
                        top: 0,
                        end: 0,
                        child: Container(
                          width: 22,
                          height: 22,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: colors.success,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${i + 1}',
                            style: AppTextStyles.captionStrong.copyWith(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        steps[i].title,
                        style: AppTextStyles.bodyStrong.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        steps[i].text,
                        style: AppTextStyles.body.copyWith(
                          fontSize: 14,
                          height: 1.7,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// «كيف يعمل الموقع» (sictm.net's /how-it-works): for customers, and for
/// companies.
class SiteHowItWorksPage extends StatefulWidget {
  const SiteHowItWorksPage({super.key, this.forCompanies = false, this.onShop});

  final bool forCompanies;

  /// «ابدأ التسوق»: back to the store's products (else simply back).
  final VoidCallback? onShop;

  @override
  State<SiteHowItWorksPage> createState() => _SiteHowItWorksPageState();
}

class _SiteHowItWorksPageState extends State<SiteHowItWorksPage> {
  late bool _companies = widget.forCompanies;

  Future<void> _open(String url) =>
      launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final questions = [
      (l10n.siteHowQPayTitle, l10n.siteHowQPayText, null),
      (l10n.siteHowQServicesTitle, l10n.siteHowQServicesText, null),
      (l10n.siteHowQCancelTitle, l10n.siteHowQCancelText, null),
      (l10n.siteHowQWarrantyTitle, l10n.siteHowQWarrantyText, null),
      (
        l10n.siteHowQProblemTitle,
        l10n.siteHowQProblemText,
        (
          l10n.siteHowQProblemLink,
          () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const ReportFormScreen()),
          ),
        ),
      ),
    ];
    return Scaffold(
      appBar: AppBar(),
      body: BackToTop(
        child: ListView(
          key: const ValueKey('site-how-page'),
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 48),
          children: [
            SitePageTitle(l10n.siteHowTitle),
            const SizedBox(height: 8),
            Text(
              l10n.siteHowIntro,
              style: AppTextStyles.body.copyWith(
                fontSize: 14,
                height: 1.7,
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                SiteChip(
                  key: const ValueKey('site-how-customers'),
                  label: l10n.siteHowForCustomers,
                  selected: !_companies,
                  onTap: () => setState(() => _companies = false),
                ),
                const SizedBox(width: 8),
                SiteChip(
                  key: const ValueKey('site-how-companies'),
                  label: l10n.siteHowForCompanies,
                  selected: _companies,
                  onTap: () => setState(() => _companies = true),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_companies) ...[
              SiteTile(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SiteTileTitle(l10n.siteHowSellTitle),
                    const SizedBox(height: 12),
                    SiteHowSteps(steps: siteCompanySteps(l10n)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppButton(
                key: const ValueKey('site-how-join'),
                expand: true,
                label: l10n.siteHowJoinTitle,
                onPressed: () => _open('https://sictm.net/join-company'),
              ),
              const SizedBox(height: 10),
              AppButton(
                variant: AppButtonVariant.outlined,
                expand: true,
                label: l10n.siteHowCompanyPanel,
                onPressed: () => _open('https://company.sictm.net'),
              ),
            ] else ...[
              SiteTile(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SiteTileTitle(l10n.siteHowOrderTitle),
                    const SizedBox(height: 12),
                    SiteHowSteps(steps: siteCustomerSteps(l10n)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SiteTile(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SiteTileTitle(l10n.siteHowQuestions),
                    // Its own Material, so a tap shows on the tile's colour.
                    for (final (title, text, link) in questions)
                      Material(
                        type: MaterialType.transparency,
                        child: Theme(
                          data: Theme.of(context)
                              .copyWith(dividerColor: Colors.transparent),
                          child: ExpansionTile(
                            tilePadding: EdgeInsets.zero,
                            childrenPadding: const EdgeInsets.only(bottom: 12),
                            expandedCrossAxisAlignment:
                                CrossAxisAlignment.start,
                            title: Text(
                              title,
                              style: AppTextStyles.bodyStrong.copyWith(
                                fontSize: 16,
                              ),
                            ),
                            children: [
                              Text(
                                text,
                                style: AppTextStyles.body.copyWith(
                                  height: 1.8,
                                  color: colors.textSecondary,
                                ),
                              ),
                              if (link != null)
                                TextButton(
                                  onPressed: link.$2,
                                  child: Text(link.$1),
                                ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppButton(
                key: const ValueKey('site-how-shop'),
                expand: true,
                label: l10n.siteHowShop,
                onPressed: () {
                  Navigator.of(context).pop();
                  widget.onShop?.call();
                },
              ),
              const SizedBox(height: 10),
              Consumer(
                builder: (context, ref, _) => AppButton(
                  key: const ValueKey('site-how-guide'),
                  variant: AppButtonVariant.outlined,
                  expand: true,
                  label: l10n.siteGuideShow,
                  onPressed: () => showSiteGuide(context, ref),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
