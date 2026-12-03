import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sudan_it_marketplace/features/customer_dashboard/presentation/profile_controller.dart';

class _Info extends Fake implements UserInfo {
  _Info(this.providerId);

  @override
  final String providerId;
}

class _User extends Fake implements User {
  _User(this.providers);

  final List<String> providers;

  @override
  List<UserInfo> get providerData => [for (final p in providers) _Info(p)];
}

bool _hasPassword(List<String> providers) {
  final container = ProviderContainer(
    overrides: [
      signedInFirebaseUserProvider.overrideWith((ref) => _User(providers)),
    ],
  );
  addTearDown(container.dispose);
  return container.read(hasPasswordProvider);
}

void main() {
  test('only an account with a password here can change it', () {
    expect(_hasPassword(['google.com']), isFalse);
    expect(_hasPassword(['password']), isTrue);
    expect(_hasPassword(['google.com', 'password']), isTrue);
  });
}
