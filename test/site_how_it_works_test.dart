import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sudan_it_marketplace/features/customer_dashboard/presentation/site/site_how_it_works.dart';
import 'package:sudan_it_marketplace/l10n/app_localizations.dart';

Widget _app(Widget child, {Locale locale = const Locale('en')}) => ProviderScope(
  child: MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  ),
);

void main() {
  testWidgets('the page shows the four buying steps and the shop button goes back', (tester) async {
    var shopped = 0;
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => SiteHowItWorksPage(onShop: () => shopped++)),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 4; i++) {
      expect(find.byKey(ValueKey('site-how-step-$i')), findsOneWidget);
    }
    expect(find.text('Order and pay by transfer'), findsOneWidget);

    expect(find.byKey(const ValueKey('site-how-page')), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Common questions'), 300);
    expect(find.text('Common questions'), findsOneWidget);

    await tester.scrollUntilVisible(find.byKey(const ValueKey('site-how-shop')), 300);
    await tester.tap(find.byKey(const ValueKey('site-how-shop')));
    await tester.pumpAndSettle();
    expect(shopped, 1);
    expect(find.byKey(const ValueKey('site-how-page')), findsNothing);
  });

  testWidgets('for companies: the selling steps and the way to register', (tester) async {
    await tester.pumpWidget(_app(const SiteHowItWorksPage()));
    expect(find.text('Choose what you need'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('site-how-companies')));
    await tester.pumpAndSettle();
    expect(find.text('Set up your store'), findsOneWidget);
    expect(find.text('Choose what you need'), findsNothing);
    await tester.scrollUntilVisible(find.byKey(const ValueKey('site-how-join')), 300);
    expect(find.byKey(const ValueKey('site-how-join')), findsOneWidget);
  });

  testWidgets('a question opens to its answer, in Arabic too', (tester) async {
    await tester.pumpWidget(_app(const SiteHowItWorksPage(), locale: const Locale('ar')));
    expect(find.text('كيف يعمل الموقع'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('الضمان وحالة المنتج'), 300);
    await tester.ensureVisible(find.text('إلغاء الطلب'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إلغاء الطلب'));
    await tester.pumpAndSettle();
    expect(find.textContaining('قبل خروج الطلب للتوصيل'), findsOneWidget);
  });
}
