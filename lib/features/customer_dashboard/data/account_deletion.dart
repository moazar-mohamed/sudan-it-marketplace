import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/datasources/firebase_auth_remote_data_source.dart';
import '../../auth/domain/exceptions/auth_exception.dart';

/// How deleting an account ended.
enum AccountDeletionResult {
  done,

  /// The person closed the Google window: nothing to say.
  cancelled,
  openWork,
  wrongPassword,
  wrongGoogleAccount,
  failed,
}

/// Whether an order or a service request in this status is still going.
bool isOpenOrderStatus(Object? status) =>
    status == 'processing' || status == 'out_for_delivery';

bool isOpenRequestStatus(Object? status) =>
    status == 'pending' || status == 'accepted' || status == 'in_progress';

final accountDeletionProvider = Provider<AccountDeletion>(
  (ref) => FirebaseAccountDeletion(),
);

abstract class AccountDeletion {
  /// [password] for an account that has one; otherwise Google is asked.
  Future<AccountDeletionResult> deleteMine({String? password});
}

/// A customer deletes their own account, as on sictm.net
/// (`data/deleteAccount.ts`): the login, profile, favourites, notifications and
/// join request go at once, and the name comes off the reviews. What old
/// orders, conversations and reports hold is wiped 90 days later, from the
/// admin panel.
class FirebaseAccountDeletion implements AccountDeletion {
  @override
  Future<AccountDeletionResult> deleteMine({String? password}) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return AccountDeletionResult.failed;

    try {
      if (password != null) {
        await user.reauthenticateWithCredential(
          EmailAuthProvider.credential(
            email: user.email ?? '',
            password: password,
          ),
        );
      } else {
        await FirebaseAuthRemoteDataSource().reauthenticateWithGoogle(user);
      }
    } on FirebaseAuthException catch (error) {
      return _refused(error.code);
    } on AuthException catch (error) {
      return _refused(error.code);
    } catch (_) {
      return AccountDeletionResult.failed;
    }

    final db = FirebaseFirestore.instance;
    final uid = user.uid;
    const server = GetOptions(source: Source.server);
    try {
      Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> mine(
        String name,
      ) async => (await db
              .collection(name)
              .where('customerId', isEqualTo: uid)
              .get(server))
          .docs;
      final orders = await mine('orders');
      final requests = await mine('service_requests');
      if (orders.any((d) => isOpenOrderStatus(d.data()['orderStatus'])) ||
          requests.any((d) => isOpenRequestStatus(d.data()['status']))) {
        return AccountDeletionResult.openWork;
      }

      // The name comes off the reviews while the account can still do it.
      for (final source in [...orders, ...requests]) {
        final data = source.data();
        if (data['orderStatus'] != 'completed' &&
            data['status'] != 'completed') {
          continue;
        }
        final review = await db
            .collection('reviews')
            .doc(source.id)
            .get(server);
        if ((review.data()?['authorName'] ?? '') != '') {
          await review.reference.update({'authorName': ''});
        }
      }

      final favorites = await db
          .collection('users')
          .doc(uid)
          .collection('favorites')
          .get(server);
      final notices = await db
          .collection('notifications')
          .where('recipientType', isEqualTo: 'customer')
          .where('recipientId', isEqualTo: uid)
          .get(server);
      for (final d in [...favorites.docs, ...notices.docs]) {
        await d.reference.delete();
      }

      final application = db.collection('company_applications').doc(uid);
      final applied = (await application.get(server)).exists;
      final batch = db.batch()
        ..set(db.collection('deleted_accounts').doc(uid), {
          'id': uid,
          'deletedAt': FieldValue.serverTimestamp(),
          'deletedBy': uid,
        })
        ..delete(db.collection('users').doc(uid));
      if (applied) batch.delete(application);
      await batch.commit();
    } catch (_) {
      return AccountDeletionResult.failed;
    }

    // The account is gone from here on. Should the login itself stay behind,
    // the record above keeps it out; it just cannot be used again.
    try {
      await user.delete();
    } catch (_) {
      await FirebaseAuth.instance.signOut();
    }
    return AccountDeletionResult.done;
  }

  AccountDeletionResult _refused(String? code) => switch (code) {
    'wrong-password' ||
    'invalid-credential' => AccountDeletionResult.wrongPassword,
    'user-mismatch' => AccountDeletionResult.wrongGoogleAccount,
    'canceled' ||
    'popup-closed-by-user' ||
    'web-context-canceled' => AccountDeletionResult.cancelled,
    _ => AccountDeletionResult.failed,
  };
}
