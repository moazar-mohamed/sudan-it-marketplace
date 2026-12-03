import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/localization/locale_controller.dart';
import '../../chats/domain/entities/chat_conversation.dart';
import '../../chats/presentation/chat_providers.dart';
import '../../notifications/domain/entities/app_notification.dart';
import '../../notifications/presentation/notification_events.dart';
import '../../notifications/presentation/notifications_providers.dart';
import '../../orders/data/models/order_receipt_model.dart';
import '../../orders/domain/entities/order_receipt.dart';
import '../../orders/domain/entities/visit_slot.dart';
import '../../orders/presentation/widgets/order_visit.dart';
import '../../technicians/domain/entities/technician.dart';
import '../data/models/service_request_model.dart';
import '../domain/entities/service_request.dart';
import 'service_request_actions.dart';
import 'service_request_labels.dart';

/// What happens to a service request after the company accepts it: the
/// agreement, the payment's receipt and the technician's work.
class ServiceWorkStore {
  ServiceWorkStore({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _request(String id) =>
      _firestore.collection('service_requests').doc(id);

  DocumentReference<Map<String, dynamic>> _receipt(String id) =>
      _firestore.collection('service_receipts').doc(id);

  /// The requests assigned to a technician, the soonest visit first.
  Stream<List<ServiceRequest>> watchForTechnician(String technicianId) =>
      _firestore
          .collection('service_requests')
          .where('technicianId', isEqualTo: technicianId)
          .snapshots()
          .map(
            (snapshot) =>
                snapshot.docs.map(ServiceRequestModel.fromFirestore).toList()
                  ..sort((a, b) {
                    final byVisit = compareVisits(a.visit, b.visit);
                    return byVisit != 0
                        ? byVisit
                        : b.createdAt.compareTo(a.createdAt);
                  }),
          );

  Future<void> update(String requestId, Map<String, Object?> changes) =>
      _request(requestId).update({
        ...changes,
        'updatedAt': FieldValue.serverTimestamp(),
      });

  /// The receipt and the request's new payment status, in one write.
  Future<void> sendReceipt(
    ServiceRequest request,
    String customerId,
    ReceiptImage image,
  ) {
    final receipt = OrderReceiptModel.toFirestoreCreateMap(
      orderId: request.id,
      customerId: customerId,
      companyId: request.companyId,
      image: image,
    )..remove('orderId');
    final batch = _firestore.batch()
      ..set(_receipt(request.id), {'requestId': request.id, ...receipt})
      ..update(_request(request.id), {
        'paymentStatus': ServicePaymentStatus.submitted.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    return batch.commit().timeout(const Duration(seconds: 60));
  }

  Future<OrderReceipt?> getReceipt(String requestId) async {
    try {
      final snapshot = await _receipt(requestId).get();
      return OrderReceiptModel.fromMap(requestId, snapshot.data());
    } on FirebaseException catch (error) {
      throw AppException(
        AppErrorCode.orderReceiptLoadFailed,
        detail: error.code,
      );
    }
  }
}

final serviceWorkStoreProvider = Provider<ServiceWorkStore>(
  (ref) => ServiceWorkStore(),
);

/// The stored receipt of a service request, read when it is opened.
final serviceReceiptProvider =
    FutureProvider.autoDispose.family<OrderReceipt?, String>(
  (ref, requestId) => ref.watch(serviceWorkStoreProvider).getReceipt(requestId),
);

/// The service requests assigned to a technician.
final technicianServicesProvider =
    StreamProvider.family<List<ServiceRequest>, String>((ref, technicianId) {
  if (technicianId.isEmpty) return Stream.value(const []);
  return ref.watch(serviceWorkStoreProvider).watchForTechnician(technicianId);
});

final serviceWorkActionsProvider = Provider<ServiceWorkActions>(
  (ref) => ServiceWorkActions(ref),
);

/// The writes of the agreement, the payment and the work. Each says in the
/// request's conversation what changed, which reaches the other side's phone.
class ServiceWorkActions {
  ServiceWorkActions(this._ref);

  final Ref _ref;

  ServiceWorkStore get _store => _ref.read(serviceWorkStoreProvider);

  /// Saves what was agreed. Throws when refused; otherwise whether the
  /// customer was told.
  Future<bool> saveAgreement(
    ServiceRequest request, {
    required double price,
    required ServicePaymentTiming timing,
    VisitSlot? visit,
    Technician? technician,
  }) async {
    final newPrice =
        price != request.agreedPrice || timing != request.paymentTiming;
    final newVisit = visit != null && visit != request.visit;
    final newTechnician =
        technician != null && technician.id != request.technicianId;
    if (!newPrice && !newVisit && !newTechnician) return true;
    await _store.update(request.id, {
      if (price != request.agreedPrice) 'agreedPrice': price,
      if (timing != request.paymentTiming) 'paymentTiming': timing.name,
      if (newVisit) 'visit': visit.toMap(),
      if (newTechnician) ...{
        'technicianId': technician.id,
        'technicianName': technician.fullName,
      },
    });
    if (newTechnician) {
      await _notify(
        NotificationEvents.forServiceTechnician(
          request,
          NotificationTypes.technicianAssigned,
          technicianId: technician.id,
        ),
      );
    }
    final l10n = _ref.read(appLocalizationsProvider);
    final priceText = formatServicePrice(price);
    return _say(
      request,
      [
        l10n.swChatIntro(request.serviceName),
        if (newPrice)
          timing == ServicePaymentTiming.before
              ? l10n.swChatBefore(priceText)
              : l10n.swChatAfter(priceText),
        if (newVisit) l10n.swChatVisit(visitLabel(l10n, visit)),
        if (newTechnician) l10n.swChatTechnician(technician.fullName),
      ].join('\n'),
    );
  }

  /// Confirms the receipt, or refuses it so the customer sends another.
  Future<void> answerPayment(
    ServiceRequest request, {
    required bool confirmed,
  }) async {
    final status = confirmed
        ? ServicePaymentStatus.confirmed
        : ServicePaymentStatus.rejected;
    await _store.update(request.id, {'paymentStatus': status.name});
    if (confirmed &&
        request.hasTechnician &&
        request.status == ServiceRequestStatus.accepted) {
      await _notify(
        NotificationEvents.forServiceTechnician(
          request,
          NotificationTypes.jobReady,
        ),
      );
    }
    final l10n = _ref.read(appLocalizationsProvider);
    await _say(
      request,
      confirmed
          ? l10n.swChatConfirmed(request.serviceName)
          : l10n.swChatRefused(request.serviceName),
    );
  }

  /// The customer sends the payment's receipt. Returns an error, or null.
  Future<String?> pay(ServiceRequest request, ReceiptImage image) async {
    final l10n = _ref.read(appLocalizationsProvider);
    final uid = _ref.read(currentUserIdProvider);
    try {
      if (uid == null) return l10n.swReceiptFailed;
      await _store.sendReceipt(request, uid, image);
    } catch (_) {
      return l10n.swReceiptFailed;
    }
    await _say(
      request,
      l10n.swReceiptChat(request.serviceName),
      asCustomer: true,
    );
    return null;
  }

  /// The technician begins the work or finishes it. Returns an error or null.
  Future<String?> advance(
    ServiceRequest request,
    ServiceRequestStatus status,
  ) async {
    final error = await _ref
        .read(serviceRequestActionsProvider)
        .updateStatus(request, status);
    if (error == null && status == ServiceRequestStatus.completed) {
      await _notify(NotificationEvents.serviceJobCompleted(request));
    }
    return error;
  }

  Future<bool> _say(
    ServiceRequest request,
    String text, {
    bool asCustomer = false,
  }) async {
    final uid = _ref.read(currentUserIdProvider);
    if (uid == null) return false;
    try {
      await _ref.read(chatsRepositoryProvider).sendMessage(
            chatId: request.id,
            senderId: uid,
            senderRole: asCustomer
                ? ChatParticipantRole.customer
                : ChatParticipantRole.company,
            senderName:
                asCustomer ? request.customerName : request.companyName,
            text: text,
          );
      return true;
    } catch (_) {
      return false;
    }
  }

  /// A notice that cannot be sent never undoes what was saved.
  Future<void> _notify(AppNotification notification) async {
    try {
      await _ref
          .read(notificationsRepositoryProvider)
          .createNotification(notification);
    } catch (_) {}
  }
}
