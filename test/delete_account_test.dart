import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sudan_it_marketplace/features/auth/domain/entities/auth_user.dart';
import 'package:sudan_it_marketplace/features/auth/domain/repositories/auth_repository.dart';
import 'package:sudan_it_marketplace/features/auth/presentation/auth_providers.dart';
import 'package:sudan_it_marketplace/features/customer_dashboard/data/account_deletion.dart';
import 'package:sudan_it_marketplace/features/customer_dashboard/presentation/delete_account_screen.dart';
import 'package:sudan_it_marketplace/features/customer_dashboard/presentation/profile_controller.dart';
import 'package:sudan_it_marketplace/l10n/app_localizations.dart';

class _Auth extends Fake implements AuthRepository {
  int signOuts = 0;

  @override
  Stream<AuthUser?> authStateChanges() => Stream.value(null);

  @override
  AuthUser? get currentUser => null;

  @override
  Future<void> signOut() async => signOuts++;
}

class _Deletion implements AccountDeletion {
  _Deletion(this.result);

  AccountDeletionResult result;
  final passwords = <String?>[];

  @override
  Future<AccountDeletionResult> deleteMine({String? password}) async {
    passwords.add(password);
    return result;
  }
}

Future<void> _pump(
  WidgetTester tester,
  _Deletion deletion,
  _Auth auth, {
  bool hasPassword = true,
  String language = 'en',
}) async {
  tester.view.physicalSize = const Size(390, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        accountDeletionProvider.overrideWithValue(deletion),
        hasPasswordProvider.overrideWithValue(hasPassword),
      ],
      child: MaterialApp(
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const DeleteAccountScreen(),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

final _do = find.byKey(const ValueKey('delete-account-do'));
final _sure = find.byKey(const ValueKey('delete-account-sure'));
final _password = find.byKey(const ValueKey('delete-account-password'));

void main() {
  testWidgets('needs the tick and the password, then leaves as a visitor', (
    tester,
  ) async {
    final deletion = _Deletion(AccountDeletionResult.done);
    final auth = _Auth();
    await _pump(tester, deletion, auth);
    await tester.tap(_do);
    await tester.pumpAndSettle();
    expect(deletion.passwords, isEmpty);

    await tester.tap(_sure);
    await tester.pumpAndSettle();
    await tester.tap(_do);
    await tester.pumpAndSettle();
    expect(deletion.passwords, isEmpty);

    await tester.enterText(
      find.descendant(of: _password, matching: find.byType(EditableText)),
      'secret1',
    );
    await tester.tap(_do);
    await tester.pumpAndSettle();
    expect(deletion.passwords, ['secret1']);
    expect(find.byType(DeleteAccountScreen), findsNothing);
    expect(auth.signOuts, 1);
  });

  testWidgets('a Google account is not asked for a password', (tester) async {
    final deletion = _Deletion(AccountDeletionResult.done);
    await _pump(tester, deletion, _Auth(), hasPassword: false);
    expect(_password, findsNothing);
    await tester.tap(_sure);
    await tester.pumpAndSettle();
    await tester.tap(_do);
    await tester.pumpAndSettle();
    expect(deletion.passwords, [null]);
  });

  testWidgets('says why it was refused and stays, in Arabic too', (
    tester,
  ) async {
    final deletion = _Deletion(AccountDeletionResult.openWork);
    final auth = _Auth();
    await _pump(tester, deletion, auth, hasPassword: false, language: 'ar');
    await tester.tap(_sure);
    await tester.pumpAndSettle();
    await tester.tap(_do);
    await tester.pumpAndSettle();
    expect(find.textContaining('لديك طلب لم يكتمل'), findsOneWidget);
    expect(find.byType(DeleteAccountScreen), findsOneWidget);
    expect(auth.signOuts, 0);
  });

  test('what counts as open work', () {
    expect(isOpenOrderStatus('processing'), isTrue);
    expect(isOpenOrderStatus('out_for_delivery'), isTrue);
    expect(isOpenOrderStatus('completed'), isFalse);
    expect(isOpenRequestStatus('accepted'), isTrue);
    expect(isOpenRequestStatus('cancelled'), isFalse);
  });
}
