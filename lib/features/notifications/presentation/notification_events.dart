import '../../orders/domain/entities/order_entity.dart';
import '../../service_requests/domain/entities/service_request.dart';
import '../domain/entities/app_notification.dart';

/// The type of each notification the app sends. Keep in step with the
/// security rules (which allow exactly these, each only from its own kind of
/// sender), NotificationFormat and the push relay's texts.
abstract final class NotificationTypes {
  static const newOrder = 'new_order';
  static const paymentConfirmed = 'payment_confirmed';
  static const outForDelivery = 'out_for_delivery';
  static const orderCompleted = 'order_completed';
  static const technicianAssigned = 'technician_assigned';

  /// To a job's technician: the company confirmed the payment (the job can be
  /// started) or cancelled the order. To the company: the technician
  /// finished the job.
  static const jobReady = 'job_ready';
  static const jobCancelled = 'job_cancelled';
  static const jobCompleted = 'job_completed';
  static const newReview = 'new_review';
  static const reviewReply = 'review_reply';
  static const newServiceRequest = 'new_service_request';
  static const serviceRequestAccepted = 'service_request_accepted';
  static const serviceRequestRejected = 'service_request_rejected';
  static const serviceRequestInProgress = 'service_request_in_progress';
  static const serviceRequestCompleted = 'service_request_completed';
  static const serviceRequestCancelled = 'service_request_cancelled';

  /// Written by Platform Admin when it moves a report along (never by the
  /// app itself, so they are not in [all]).
  static const reportInProgress = 'report_in_progress';
  static const reportClosed = 'report_closed';

  /// Written by Platform Admin in the batch that cancels an order (one for
  /// the customer, one for the company) and in the one that hides or shows a
  /// product (for its company). Never created by the app itself.
  static const orderCancelledByAdmin = 'order_cancelled_by_admin';
  static const orderCancelledByAdminCompany = 'order_cancelled_by_admin_company';

  /// Written by the company's admin in the write that cancels the customer's
  /// order (by hand, as out of stock, or as expired).
  static const orderCancelledByCompany = 'order_cancelled_by_company';
  static const productHidden = 'product_hidden';
  static const productShown = 'product_shown';

  /// Written by Platform Admin in the batch that turns a customer's account
  /// into the admin of a new company. It is for the new company's admins and
  /// opens no screen.
  static const accountConvertedToCompany = 'account_converted_to_company';

  /// Written by Platform Admin: the person's request to join as a company was
  /// not accepted. The reason is on the site, where the request was sent.
  static const companyApplicationRejected = 'company_application_rejected';

  /// To the customer, from the order's company: a technician was sent
  /// (2026-11-18). Sent with the technician's own notice.
  static const orderTechAssigned = 'order_technician_assigned';

  /// Written by Platform Admin about a decision on a company (never by the
  /// app itself): its status, a review on it, a service it offers, an offer.
  static const companyActivated = 'company_activated';
  static const companyDeactivated = 'company_deactivated';
  static const companyRejected = 'company_rejected';
  static const reviewHidden = 'review_hidden';
  static const reviewShown = 'review_shown';
  static const serviceHidden = 'service_hidden';
  static const serviceShown = 'service_shown';
  static const productOfferEnded = 'product_offer_ended';
  static const serviceOfferEnded = 'service_offer_ended';

  static const all = {
    newOrder,
    paymentConfirmed,
    outForDelivery,
    orderCompleted,
    technicianAssigned,
    jobReady,
    jobCancelled,
    jobCompleted,
    newReview,
    reviewReply,
    newServiceRequest,
    serviceRequestAccepted,
    serviceRequestRejected,
    serviceRequestInProgress,
    serviceRequestCompleted,
    serviceRequestCancelled,
    orderTechAssigned,
  };
}

/// Builds the [AppNotification] for each app event: its type, who it goes
/// to and the order's product name. There is no wording here; the words are
/// built where it is shown (NotificationFormat, the push relay).
class NotificationEvents {
  NotificationEvents._();

  static AppNotification _build({
    required NotificationRecipientType recipientType,
    required String recipientId,
    required String orderId,
    required String type,
    required String productName,
  }) {
    return AppNotification(
      id: AppNotification.idFor(
        orderId: orderId,
        type: type,
        recipientType: recipientType,
        recipientId: recipientId,
      ),
      recipientType: recipientType,
      recipientId: recipientId,
      orderId: orderId,
      type: type,
      productName: productName,
      createdAt: DateTime.now(),
    );
  }

  /// A notification about a service request: [serviceName] travels as the
  /// notification's name, like an order's product name.
  static AppNotification _buildForServiceRequest({
    required NotificationRecipientType recipientType,
    required String recipientId,
    required String serviceRequestId,
    required String type,
    required String serviceName,
    String idSuffix = '',
  }) {
    return AppNotification(
      id: AppNotification.idForServiceRequest(
        serviceRequestId: serviceRequestId,
        type: '$type$idSuffix',
      ),
      recipientType: recipientType,
      recipientId: recipientId,
      serviceRequestId: serviceRequestId,
      type: type,
      productName: serviceName,
      createdAt: DateTime.now(),
    );
  }

  static AppNotification newOrder({
    required String orderId,
    required String companyId,
    required String productName,
  }) =>
      _build(
        recipientType: NotificationRecipientType.companyAdmin,
        recipientId: companyId,
        orderId: orderId,
        type: NotificationTypes.newOrder,
        productName: productName,
      );

  static AppNotification paymentConfirmed({
    required String orderId,
    required String customerId,
    required String productName,
  }) =>
      _build(
        recipientType: NotificationRecipientType.customer,
        recipientId: customerId,
        orderId: orderId,
        type: NotificationTypes.paymentConfirmed,
        productName: productName,
      );

  static AppNotification orderOutForDelivery({
    required String orderId,
    required String customerId,
    required String productName,
  }) =>
      _build(
        recipientType: NotificationRecipientType.customer,
        recipientId: customerId,
        orderId: orderId,
        type: NotificationTypes.outForDelivery,
        productName: productName,
      );

  static AppNotification orderCompleted({
    required String orderId,
    required String customerId,
    required String productName,
  }) =>
      _build(
        recipientType: NotificationRecipientType.customer,
        recipientId: customerId,
        orderId: orderId,
        type: NotificationTypes.orderCompleted,
        productName: productName,
      );

  /// The customer-facing notification for a job/order status change, or
  /// null when the new status (Processing) doesn't warrant one.
  static AppNotification? forOrderStatusChange({
    required OrderStatus status,
    required String orderId,
    required String customerId,
    required String productName,
  }) {
    return switch (status) {
      OrderStatus.outForDelivery => orderOutForDelivery(
          orderId: orderId,
          customerId: customerId,
          productName: productName,
        ),
      OrderStatus.completed => orderCompleted(
          orderId: orderId,
          customerId: customerId,
          productName: productName,
        ),
      // No status-change notification for these (a cancellation is not a
      // status step; see CompanyAdminActions.cancelOrder).
      OrderStatus.processing || OrderStatus.cancelled => null,
    };
  }

  static AppNotification technicianAssigned({
    required String orderId,
    required String technicianId,
    required String productName,
  }) =>
      _build(
        recipientType: NotificationRecipientType.technician,
        recipientId: technicianId,
        orderId: orderId,
        type: NotificationTypes.technicianAssigned,
        productName: productName,
      );

  /// To the order's customer: the company sent a technician.
  static AppNotification orderTechAssigned({
    required String orderId,
    required String customerId,
    required String productName,
  }) =>
      _build(
        recipientType: NotificationRecipientType.customer,
        recipientId: customerId,
        orderId: orderId,
        type: NotificationTypes.orderTechAssigned,
        productName: productName,
      );

  /// To the job's technician: the payment was confirmed, so the job can start.
  static AppNotification jobReady({
    required String orderId,
    required String technicianId,
    required String productName,
  }) =>
      _build(
        recipientType: NotificationRecipientType.technician,
        recipientId: technicianId,
        orderId: orderId,
        type: NotificationTypes.jobReady,
        productName: productName,
      );

  /// To the job's technician: the company cancelled the order.
  static AppNotification jobCancelled({
    required String orderId,
    required String technicianId,
    required String productName,
  }) =>
      _build(
        recipientType: NotificationRecipientType.technician,
        recipientId: technicianId,
        orderId: orderId,
        type: NotificationTypes.jobCancelled,
        productName: productName,
      );

  /// To the company: the technician finished the job.
  static AppNotification jobCompleted({
    required String orderId,
    required String companyId,
    required String productName,
  }) =>
      _build(
        recipientType: NotificationRecipientType.companyAdmin,
        recipientId: companyId,
        orderId: orderId,
        type: NotificationTypes.jobCompleted,
        productName: productName,
      );

  /// To the company: a customer rated an order. Only orders notify; the
  /// notification rules are keyed on orders.
  static AppNotification newReview({
    required String orderId,
    required String companyId,
    required String productName,
  }) =>
      _build(
        recipientType: NotificationRecipientType.companyAdmin,
        recipientId: companyId,
        orderId: orderId,
        type: NotificationTypes.newReview,
        productName: productName,
      );

  /// To the customer: the company replied to their rating of an order.
  static AppNotification reviewReply({
    required String orderId,
    required String customerId,
    required String productName,
  }) =>
      _build(
        recipientType: NotificationRecipientType.customer,
        recipientId: customerId,
        orderId: orderId,
        type: NotificationTypes.reviewReply,
        productName: productName,
      );

  /// To the company: a customer sent a service request. [serviceName] is the
  /// service's own name, which the security rules check against the request.
  static AppNotification newServiceRequest({
    required String serviceRequestId,
    required String companyId,
    required String serviceName,
  }) =>
      _buildForServiceRequest(
        recipientType: NotificationRecipientType.companyAdmin,
        recipientId: companyId,
        serviceRequestId: serviceRequestId,
        type: NotificationTypes.newServiceRequest,
        serviceName: serviceName,
      );

  /// To a service request's technician ([technicianId], its own by default):
  /// assigned, ready to start, or cancelled.
  static AppNotification forServiceTechnician(
    ServiceRequest request,
    String type, {
    String? technicianId,
  }) {
    final recipient = technicianId ?? request.technicianId ?? '';
    return _buildForServiceRequest(
      recipientType: NotificationRecipientType.technician,
      recipientId: recipient,
      serviceRequestId: request.id,
      type: type,
      serviceName: request.serviceName,
      idSuffix: '_$recipient',
    );
  }

  /// To the company: the technician finished a service.
  static AppNotification serviceJobCompleted(ServiceRequest request) =>
      _buildForServiceRequest(
        recipientType: NotificationRecipientType.companyAdmin,
        recipientId: request.companyId,
        serviceRequestId: request.id,
        type: NotificationTypes.jobCompleted,
        serviceName: request.serviceName,
      );

  /// The notification for a service request moving to [status]: to the
  /// company when the customer cancelled, to the customer for the company's
  /// answers. Null for a status nobody needs to hear about (Pending).
  static AppNotification? forServiceRequestStatus({
    required ServiceRequestStatus status,
    required String serviceRequestId,
    required String customerId,
    required String companyId,
    required String serviceName,
  }) {
    AppNotification toCustomer(String type) => _buildForServiceRequest(
          recipientType: NotificationRecipientType.customer,
          recipientId: customerId,
          serviceRequestId: serviceRequestId,
          type: type,
          serviceName: serviceName,
        );

    return switch (status) {
      ServiceRequestStatus.accepted =>
        toCustomer(NotificationTypes.serviceRequestAccepted),
      ServiceRequestStatus.rejected =>
        toCustomer(NotificationTypes.serviceRequestRejected),
      ServiceRequestStatus.inProgress =>
        toCustomer(NotificationTypes.serviceRequestInProgress),
      ServiceRequestStatus.completed =>
        toCustomer(NotificationTypes.serviceRequestCompleted),
      ServiceRequestStatus.cancelled => _buildForServiceRequest(
          recipientType: NotificationRecipientType.companyAdmin,
          recipientId: companyId,
          serviceRequestId: serviceRequestId,
          type: NotificationTypes.serviceRequestCancelled,
          serviceName: serviceName,
        ),
      ServiceRequestStatus.pending => null,
    };
  }
}
