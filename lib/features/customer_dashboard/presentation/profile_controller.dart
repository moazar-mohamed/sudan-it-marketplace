import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/locale_controller.dart';
import '../../auth/data/profile_cache.dart';
import '../../auth/domain/entities/user_profile.dart';
import '../../auth/domain/exceptions/auth_exception.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../auth/presentation/auth_error_messages.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../auth/presentation/auth_state.dart';

// ── Profile state ──────────────────────────────────────────────────────────────

sealed class ProfileState {
  const ProfileState();
}

final class ProfileLoading extends ProfileState {
  const ProfileLoading();
}

final class ProfileLoaded extends ProfileState {
  const ProfileLoaded(this.profile);
  final UserProfile profile;
}

final class ProfileError extends ProfileState {
  const ProfileError(this.message);
  final String message;
}

// ── Profile controller ─────────────────────────────────────────────────────────

/// The Firebase account that is signed in right now (null when signed out).
/// It follows the app's auth state, and is its own provider so the profile
/// logic can be tested without a Firebase app.
final signedInFirebaseUserProvider = Provider<User?>((ref) {
  ref.watch(authControllerProvider);
  return FirebaseAuth.instance.currentUser;
});

/// Whether the account has a password here. Someone who signs in only with
/// Google has none to change (as on sictm.net).
final hasPasswordProvider = Provider<bool>((ref) {
  final user = ref.watch(signedInFirebaseUserProvider);
  if (user == null) return true;
  return user.providerData.any((p) => p.providerId == 'password');
});

final profileControllerProvider =
    AsyncNotifierProvider<ProfileController, UserProfile?>(
      ProfileController.new,
    );

class ProfileController extends AsyncNotifier<UserProfile?> {
  @override
  Future<UserProfile?> build() async {
    final authState = ref.watch(authControllerProvider);
    final userId = switch (authState) {
      AuthAuthenticated(:final user) => user.id,
      _ => null,
    };
    if (userId == null) return null;
    final repo = ref.read(userProfileRepositoryProvider);

    final firebaseUser = ref.watch(signedInFirebaseUserProvider);
    final accountEmail = firebaseUser?.uid == userId
        ? (firebaseUser?.email ?? '')
        : '';
    final accountName = firebaseUser?.uid == userId
        ? (firebaseUser?.displayName ?? '')
        : '';

    UserProfile? withEmail(UserProfile? profile) =>
        profile != null && profile.email.isEmpty && accountEmail.isNotEmpty
        ? profile.copyWith(email: accountEmail)
        : profile;
    Future<UserProfile?> fromServer() async => withEmail(
      await repo.fetchOrCreateCustomerProfile(
        userId: userId,
        fullName: accountName,
        email: accountEmail,
      ),
    );

    // The profile this phone saved last time opens the app at once (waiting for
    // the server took about two and a half seconds); the server's copy replaces
    // it as soon as it arrives. A first sign-in has nothing saved and waits.
    final generation = ++_generation;
    final cached = await ref.read(cachedProfileReaderProvider)(userId);
    if (cached != null) {
      fromServer().then((fresh) {
        if (generation == _generation && ref.mounted) {
          state = AsyncData(fresh);
        }
      }, onError: (Object _) {});
      return withEmail(cached);
    }
    return fromServer();
  }

  /// Which build is current, so a server answer for an older one is dropped.
  int _generation = 0;

  /// Returns null on success, or an error message string.
  Future<String?> updateProfile({
    required String fullName,
    String? phone,
    String? photoUrl,
  }) async {
    final authState = ref.read(authControllerProvider);
    final userId = switch (authState) {
      AuthAuthenticated(:final user) => user.id,
      _ => null,
    };
    final l10n = ref.read(appLocalizationsProvider);
    if (userId == null) return l10n.authErrorNotAuthenticated;

    try {
      final repo = ref.read(userProfileRepositoryProvider);
      final trimmedPhone = (phone?.trim().isEmpty ?? true)
          ? null
          : phone!.trim();
      await repo.updateProfile(
        userId: userId,
        fullName: fullName.trim(),
        phone: trimmedPhone,
        photoUrl: photoUrl,
      );
      // Optimistically update state
      final current = state.asData?.value;
      if (current != null) {
        state = AsyncData(
          current.copyWith(
            fullName: fullName.trim(),
            phone: trimmedPhone,
            photoUrl: photoUrl,
          ),
        );
      } else {
        ref.invalidateSelf();
      }
      return null;
    } on AuthException catch (e) {
      return authErrorMessage(l10n, e.code);
    } catch (_) {
      return l10n.errorProfileUpdate;
    }
  }

  /// Clears the temporary-password flag once the user has chosen their own
  /// password. Returns null on success, or an error message string.
  Future<String?> markPasswordChanged() async {
    final authState = ref.read(authControllerProvider);
    final userId = switch (authState) {
      AuthAuthenticated(:final user) => user.id,
      _ => null,
    };
    final l10n = ref.read(appLocalizationsProvider);
    if (userId == null) return l10n.authErrorNotAuthenticated;

    try {
      await ref.read(userProfileRepositoryProvider).markPasswordChanged(userId);
      final current = state.asData?.value;
      if (current != null) {
        state = AsyncData(current.copyWith(mustChangePassword: false));
      } else {
        ref.invalidateSelf();
      }
      return null;
    } on AuthException catch (e) {
      return authErrorMessage(l10n, e.code);
    } catch (_) {
      return l10n.errorSetupAccount;
    }
  }

  /// Returns null on success, or an error message string.
  Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final l10n = ref.read(appLocalizationsProvider);
    try {
      final firebaseUser = FirebaseAuth.instance.currentUser;
      if (firebaseUser == null) return l10n.authErrorNotAuthenticated;

      // Re-authenticate before changing password
      final credential = EmailAuthProvider.credential(
        email: firebaseUser.email ?? '',
        password: currentPassword,
      );
      await firebaseUser.reauthenticateWithCredential(credential);
      await firebaseUser.updatePassword(newPassword);
      return null;
    } on FirebaseAuthException catch (e) {
      return passwordChangeErrorMessage(l10n, e.code);
    } catch (_) {
      return l10n.passwordErrorGeneric;
    }
  }

  /// Reflects a city the customer just chose (and saved) in the loaded profile.
  void applyCity(String cityId) {
    final current = state.asData?.value;
    if (current != null && current.cityId != cityId) {
      state = AsyncData(current.copyWith(cityId: cityId));
    }
  }

  /// Reflects a language the user just chose (and saved) in the loaded
  /// profile, so a later profile refresh does not read back the old one.
  void applyLanguage(String language) {
    final current = state.asData?.value;
    if (current != null && current.language != language) {
      state = AsyncData(current.copyWith(language: language));
    }
  }
}
