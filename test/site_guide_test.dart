import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sudan_it_marketplace/features/customer_dashboard/presentation/site/site_guide.dart';
import 'package:sudan_it_marketplace/l10n/app_localizations.dart';

Future<void> _pump(
  WidgetTester tester,
  VoidCallback onClose, {
  Locale locale = const Locale('ar'),
  bool signedIn = false,
}) async {
  tester.view.physicalSize = const Size(320, 700);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final t = SiteGuideTargets();
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: const TextScaler.linear(1.3)),
        child: child!,
      ),
      home: Stack(
        children: [
          Scaffold(
            body: Column(
              children: [
                for (final k in [
                  t.account,
                  t.products,
                  t.services,
                  t.companies,
                  t.search,
                ])
                  SizedBox(key: k, height: 40, width: 90),
              ],
            ),
          ),
          Positioned.fill(
            child: SiteGuide(targets: t, signedIn: signedIn, onClose: onClose),
          ),
        ],
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final code in const ['ar', 'en']) {
    testWidgets('five steps, back and forth, then shopping ($code)', (
      tester,
    ) async {
      var closed = 0;
      await _pump(tester, () => closed++, locale: Locale(code));
      final next = find.byKey(const ValueKey('site-guide-next'));
      final back = find.byKey(const ValueKey('site-guide-back'));
      expect(back, findsNothing);
      for (var i = 0; i < 4; i++) {
        await tester.tap(next);
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('site-guide-skip')), findsOneWidget);
      }
      expect(find.text(code == 'ar' ? '5 من 5' : '5 of 5'), findsOneWidget);
      await tester.tap(back);
      await tester.pumpAndSettle();
      expect(find.text(code == 'ar' ? '4 من 5' : '4 of 5'), findsOneWidget);
      await tester.tap(next);
      await tester.pumpAndSettle();
      await tester.tap(next);
      expect(closed, 1);
    });
  }

  testWidgets('skip closes it; signed in there is no account step', (
    tester,
  ) async {
    var closed = 0;
    await _pump(
      tester,
      () => closed++,
      locale: const Locale('en'),
      signedIn: true,
    );
    expect(find.text('1 of 4'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('site-guide-skip')));
    expect(closed, 1);
  });
}
