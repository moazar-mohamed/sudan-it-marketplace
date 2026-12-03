import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/entities/app_notification.dart';
import 'notification_events.dart';

/// The words and look of a notification, built only from its type and its
/// product name, in the reader's language. Nothing a sender wrote is shown:
/// an unknown type gets a plain, general message.
class NotificationFormat {
  NotificationFormat._();

  static String title(AppLocalizations l10n, AppNotification notification) {
    return switch (notification.type) {
      NotificationTypes.newOrder => l10n.notifNewOrderTitle,
      NotificationTypes.paymentConfirmed => l10n.notifPaymentConfirmedTitle,
      NotificationTypes.outForDelivery => l10n.notifOutForDeliveryTitle,
      NotificationTypes.orderCompleted => l10n.notifOrderCompletedTitle,
      NotificationTypes.technicianAssigned
          when notification.serviceRequestId.isNotEmpty =>
        l10n.notifServiceAssignedTitle,
      NotificationTypes.jobCompleted
          when notification.serviceRequestId.isNotEmpty =>
        l10n.notifServiceDoneTitle,
      NotificationTypes.technicianAssigned =>
        l10n.notifTechnicianAssignedTitle,
      NotificationTypes.jobReady => l10n.notifJobReadyTitle,
      NotificationTypes.jobCancelled => l10n.notifJobCancelledTitle,
      NotificationTypes.jobCompleted => l10n.notifJobCompletedTitle,
      NotificationTypes.newReview => l10n.notifNewReviewTitle,
      NotificationTypes.reviewReply => l10n.notifReviewReplyTitle,
      NotificationTypes.newServiceRequest =>
        l10n.notifNewServiceRequestTitle,
      NotificationTypes.serviceRequestAccepted =>
        l10n.notifServiceRequestAcceptedTitle,
      NotificationTypes.serviceRequestRejected =>
        l10n.notifServiceRequestRejectedTitle,
      NotificationTypes.serviceRequestInProgress =>
        l10n.notifServiceRequestInProgressTitle,
      NotificationTypes.serviceRequestCompleted =>
        l10n.notifServiceRequestCompletedTitle,
      NotificationTypes.serviceRequestCancelled =>
        l10n.notifServiceRequestCancelledTitle,
      NotificationTypes.reportInProgress => l10n.notifReportInProgressTitle,
      NotificationTypes.reportClosed => l10n.notifReportClosedTitle,
      NotificationTypes.orderCancelledByAdmin =>
        l10n.notifOrderCancelledByAdminTitle,
      NotificationTypes.orderCancelledByAdminCompany =>
        l10n.notifOrderCancelledByAdminCompanyTitle,
      NotificationTypes.orderCancelledByCompany =>
        l10n.notifOrderCancelledByCompanyTitle,
      NotificationTypes.productHidden => l10n.notifProductHiddenTitle,
      NotificationTypes.productShown => l10n.notifProductShownTitle,
      NotificationTypes.accountConvertedToCompany =>
        l10n.notifAccountConvertedTitle,
      NotificationTypes.companyApplicationRejected =>
        l10n.notifApplicationRejectedTitle,
      NotificationTypes.orderTechAssigned => l10n.notifOrderTechAssignedTitle,
      NotificationTypes.companyActivated => l10n.notifCompanyActivatedTitle,
      NotificationTypes.companyDeactivated => l10n.notifCompanyDeactivatedTitle,
      NotificationTypes.companyRejected => l10n.notifCompanyRejectedTitle,
      NotificationTypes.reviewHidden => l10n.notifReviewHiddenTitle,
      NotificationTypes.reviewShown => l10n.notifReviewShownTitle,
      NotificationTypes.serviceHidden => l10n.notifServiceHiddenTitle,
      NotificationTypes.serviceShown => l10n.notifServiceShownTitle,
      NotificationTypes.productOfferEnded => l10n.notifProductOfferEndedTitle,
      NotificationTypes.serviceOfferEnded => l10n.notifServiceOfferEndedTitle,
      _ => l10n.notifGenericTitle,
    };
  }

  /// A notification stored without a product name (before names were kept
  /// apart) gets the general message under its own title.
  static String body(AppLocalizations l10n, AppNotification notification) {
    final product = notification.productName.trim();
    final named = product.isNotEmpty;
    return switch (notification.type) {
      NotificationTypes.newOrder when named => l10n.notifNewOrderBody(product),
      NotificationTypes.paymentConfirmed when named =>
        l10n.notifPaymentConfirmedBody(product),
      NotificationTypes.outForDelivery when named =>
        l10n.notifOutForDeliveryBody(product),
      NotificationTypes.orderCompleted => l10n.notifOrderCompletedBody,
      NotificationTypes.technicianAssigned
          when named && notification.serviceRequestId.isNotEmpty =>
        l10n.notifServiceAssignedBody(product),
      NotificationTypes.jobCompleted
          when named && notification.serviceRequestId.isNotEmpty =>
        l10n.notifServiceDoneBody(product),
      NotificationTypes.jobCancelled
          when named && notification.serviceRequestId.isNotEmpty =>
        l10n.notifServiceJobCancelledBody(product),
      NotificationTypes.technicianAssigned when named =>
        l10n.notifTechnicianAssignedBody(product),
      NotificationTypes.jobReady when named => l10n.notifJobReadyBody(product),
      NotificationTypes.jobCancelled when named =>
        l10n.notifJobCancelledBody(product),
      NotificationTypes.jobCompleted when named =>
        l10n.notifJobCompletedBody(product),
      NotificationTypes.newReview when named =>
        l10n.notifNewReviewBody(product),
      NotificationTypes.reviewReply when named =>
        l10n.notifReviewReplyBody(product),
      NotificationTypes.newServiceRequest when named =>
        l10n.notifNewServiceRequestBody(product),
      NotificationTypes.serviceRequestAccepted when named =>
        l10n.notifServiceRequestAcceptedBody(product),
      NotificationTypes.serviceRequestRejected when named =>
        l10n.notifServiceRequestRejectedBody(product),
      NotificationTypes.serviceRequestInProgress when named =>
        l10n.notifServiceRequestInProgressBody(product),
      NotificationTypes.serviceRequestCompleted when named =>
        l10n.notifServiceRequestCompletedBody(product),
      NotificationTypes.serviceRequestCancelled when named =>
        l10n.notifServiceRequestCancelledBody(product),
      NotificationTypes.reportInProgress when named =>
        l10n.notifReportInProgressBody(product),
      NotificationTypes.reportClosed when named =>
        l10n.notifReportClosedBody(product),
      NotificationTypes.orderCancelledByAdmin when named =>
        l10n.notifOrderCancelledByAdminBody(product),
      NotificationTypes.orderCancelledByAdminCompany when named =>
        l10n.notifOrderCancelledByAdminCompanyBody(product),
      NotificationTypes.orderCancelledByCompany when named =>
        l10n.notifOrderCancelledByCompanyBody(product),
      NotificationTypes.productHidden when named =>
        l10n.notifProductHiddenBody(product),
      NotificationTypes.productShown when named =>
        l10n.notifProductShownBody(product),
      NotificationTypes.accountConvertedToCompany when named =>
        l10n.notifAccountConvertedBody(product),
      NotificationTypes.companyApplicationRejected when named =>
        l10n.notifApplicationRejectedBody(product),
      NotificationTypes.orderTechAssigned when named => l10n.notifOrderTechAssignedBody(product),
      NotificationTypes.companyActivated when named => l10n.notifCompanyActivatedBody(product),
      NotificationTypes.companyDeactivated when named => l10n.notifCompanyDeactivatedBody(product),
      NotificationTypes.companyRejected when named => l10n.notifCompanyRejectedBody(product),
      NotificationTypes.reviewHidden when named => l10n.notifReviewHiddenBody(product),
      NotificationTypes.reviewShown when named => l10n.notifReviewShownBody(product),
      NotificationTypes.serviceHidden when named => l10n.notifServiceHiddenBody(product),
      NotificationTypes.serviceShown when named => l10n.notifServiceShownBody(product),
      NotificationTypes.productOfferEnded when named => l10n.notifProductOfferEndedBody(product),
      NotificationTypes.serviceOfferEnded when named => l10n.notifServiceOfferEndedBody(product),
      _ => l10n.notifGenericBody,
    };
  }

  static String date(DateTime value) {
    final local = value.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${local.year}-${two(local.month)}-${two(local.day)} '
        '${two(local.hour)}:${two(local.minute)}';
  }

  static ({IconData icon, AppTone tone}) style(AppNotification notification) {
    return switch (notification.type) {
      NotificationTypes.newOrder => (
          icon: Icons.receipt_long_outlined,
          tone: AppTone.brand,
        ),
      NotificationTypes.paymentConfirmed => (
          icon: Icons.verified_outlined,
          tone: AppTone.success,
        ),
      NotificationTypes.outForDelivery => (
          icon: Icons.local_shipping_outlined,
          tone: AppTone.progress,
        ),
      NotificationTypes.orderCompleted => (
          icon: Icons.check_circle_outline,
          tone: AppTone.success,
        ),
      NotificationTypes.technicianAssigned => (
          icon: Icons.engineering_outlined,
          tone: AppTone.brand,
        ),
      NotificationTypes.jobReady => (
          icon: Icons.play_circle_outline,
          tone: AppTone.success,
        ),
      NotificationTypes.jobCancelled => (
          icon: Icons.cancel_outlined,
          tone: AppTone.error,
        ),
      NotificationTypes.jobCompleted => (
          icon: Icons.task_alt_outlined,
          tone: AppTone.success,
        ),
      NotificationTypes.newReview => (
          icon: Icons.star_outline_rounded,
          tone: AppTone.warning,
        ),
      NotificationTypes.reviewReply => (
          icon: Icons.reply_rounded,
          tone: AppTone.brand,
        ),
      NotificationTypes.newServiceRequest => (
          icon: Icons.build_circle_outlined,
          tone: AppTone.brand,
        ),
      NotificationTypes.serviceRequestAccepted => (
          icon: Icons.thumb_up_alt_outlined,
          tone: AppTone.info,
        ),
      NotificationTypes.serviceRequestRejected => (
          icon: Icons.block_outlined,
          tone: AppTone.error,
        ),
      NotificationTypes.serviceRequestInProgress => (
          icon: Icons.engineering_outlined,
          tone: AppTone.progress,
        ),
      NotificationTypes.serviceRequestCompleted => (
          icon: Icons.check_circle_outline,
          tone: AppTone.success,
        ),
      NotificationTypes.serviceRequestCancelled => (
          icon: Icons.cancel_outlined,
          tone: AppTone.neutral,
        ),
      NotificationTypes.reportInProgress => (
          icon: Icons.flag_outlined,
          tone: AppTone.progress,
        ),
      NotificationTypes.reportClosed => (
          icon: Icons.flag_outlined,
          tone: AppTone.success,
        ),
      NotificationTypes.orderCancelledByAdmin ||
      NotificationTypes.orderCancelledByAdminCompany ||
      NotificationTypes.orderCancelledByCompany => (
          icon: Icons.cancel_outlined,
          tone: AppTone.error,
        ),
      NotificationTypes.productHidden => (
          icon: Icons.visibility_off_outlined,
          tone: AppTone.warning,
        ),
      NotificationTypes.productShown => (
          icon: Icons.visibility_outlined,
          tone: AppTone.success,
        ),
      NotificationTypes.accountConvertedToCompany => (
          icon: Icons.storefront_outlined,
          tone: AppTone.success,
        ),
      NotificationTypes.orderTechAssigned => (
          icon: Icons.engineering_outlined,
          tone: AppTone.info,
        ),
      NotificationTypes.companyActivated => (
          icon: Icons.verified_outlined,
          tone: AppTone.success,
        ),
      NotificationTypes.companyDeactivated => (
          icon: Icons.block_outlined,
          tone: AppTone.error,
        ),
      NotificationTypes.companyRejected ||
      NotificationTypes.companyApplicationRejected => (
          icon: Icons.block_outlined,
          tone: AppTone.error,
        ),
      NotificationTypes.reviewHidden => (
          icon: Icons.star_outline,
          tone: AppTone.warning,
        ),
      NotificationTypes.reviewShown => (
          icon: Icons.star_outline,
          tone: AppTone.success,
        ),
      NotificationTypes.serviceHidden => (
          icon: Icons.visibility_off_outlined,
          tone: AppTone.warning,
        ),
      NotificationTypes.serviceShown => (
          icon: Icons.visibility_outlined,
          tone: AppTone.success,
        ),
      NotificationTypes.productOfferEnded => (
          icon: Icons.local_offer_outlined,
          tone: AppTone.warning,
        ),
      NotificationTypes.serviceOfferEnded => (
          icon: Icons.local_offer_outlined,
          tone: AppTone.warning,
        ),
      _ => (icon: Icons.notifications_outlined, tone: AppTone.brand),
    };
  }
}
