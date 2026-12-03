import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sudan_it_marketplace/core/localization/locale_controller.dart';
import 'package:sudan_it_marketplace/features/auth/domain/entities/auth_user.dart';
import 'package:sudan_it_marketplace/features/auth/domain/repositories/auth_repository.dart';
import 'package:sudan_it_marketplace/features/auth/presentation/auth_gate.dart';
import 'package:sudan_it_marketplace/features/auth/presentation/auth_providers.dart';
import 'package:sudan_it_marketplace/features/customer_dashboard/presentation/profile_controller.dart';
import 'package:sudan_it_marketplace/features/companies/presentation/companies_providers.dart';
import 'package:sudan_it_marketplace/features/customer_dashboard/presentation/site/site_guide.dart';
import 'package:sudan_it_marketplace/features/customer_dashboard/presentation/site/site_how_it_works.dart';
import 'package:sudan_it_marketplace/features/products/presentation/products_providers.dart';

class _SignedOut extends Fake implements AuthRepository {
  @override
  Stream<AuthUser?> authStateChanges() => Stream.value(null);

  @override
  AuthUser? get currentUser => null;
}

Future<void> _pump(WidgetTester tester, SharedPreferences prefs) async {
  tester.view.physicalSize = const Size(700, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authRepositoryProvider.overrideWithValue(_SignedOut()),
        signedInFirebaseUserProvider.overrideWith((ref) => null),
        firestoreProductsStreamProvider.overrideWith(
          (ref) => Stream.value(const []),
        ),
        firestoreCompaniesStreamProvider.overrideWith(
          (ref) => Stream.value(const []),
        ),
      ],
      child: const MaterialApp(home: AuthGate()),
    ),
  );
  await tester.pumpAndSettle();
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a first visit starts the guide; skipped, it stays away', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await _pump(tester, prefs);
    expect(find.byType(SiteGuide), findsOneWidget);
    expect(find.text('1 of 5'), findsOneWidget);

    // Every step lights something, and the card never covers it.
    final next = find.byKey(const ValueKey('site-guide-next'));
    for (var i = 1; i < 5; i++) {
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(find.text('${i + 1} of 5'), findsOneWidget);
    }
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('site-guide'))).dy,
      greaterThan(tester.getBottomLeft(find.byTooltip('Login')).dy),
    );
    await tester.tap(find.byKey(const ValueKey('site-guide-skip')));
    await tester.pumpAndSettle();
    expect(find.byType(SiteGuide), findsNothing);
    expect(prefs.getBool(siteGuideSeenKey), isTrue);

    await tester.pumpWidget(const SizedBox());
    await _pump(tester, prefs);
    expect(find.byType(SiteGuide), findsNothing);
  });

  testWidgets('"Show the guide" brings it back', (tester) async {
    SharedPreferences.setMockInitialValues({siteGuideSeenKey: true});
    await _pump(tester, await SharedPreferences.getInstance());
    expect(find.byType(SiteGuide), findsNothing);

    Navigator.of(tester.element(find.byType(AuthGate))).push(
      MaterialPageRoute<void>(builder: (_) => const SiteHowItWorksPage()),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('site-how-guide')),
      300,
      scrollable: find
          .descendant(
            of: find.byType(SiteHowItWorksPage),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.byKey(const ValueKey('site-how-guide')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.byType(SiteHowItWorksPage), findsNothing);
    expect(find.byType(SiteGuide), findsOneWidget);
  });
}
