import '../../../location/domain/geo_location.dart';
import '../../../orders/domain/entities/visit_slot.dart';
import '../../../../core/utils/short_id.dart';

/// Lifecycle of a service request:
/// pending -> accepted | rejected | cancelled (by the customer),
/// accepted -> in_progress -> completed.
enum ServiceRequestStatus {
  pending('pending'),
  accepted('accepted'),
  rejected('rejected'),
  inProgress('in_progress'),
  completed('completed'),
  cancelled('cancelled');

  const ServiceRequestStatus(this.value);

  final String value;

  static ServiceRequestStatus fromValue(String? value) {
    for (final status in values) {
      if (status.value == value) return status;
    }
    return ServiceRequestStatus.pending;
  }

  /// No further change can happen to a request in this status.
  bool get isFinal =>
      this == rejected || this == completed || this == cancelled;
}

/// When an agreed service is paid.
enum ServicePaymentTiming {
  before,
  after;

  static ServicePaymentTiming? fromValue(Object? value) {
    for (final timing in values) {
      if (timing.name == value) return timing;
    }
    return null;
  }
}

/// The payment's receipt: none yet, sent, confirmed, or refused (the customer
/// then sends another).
enum ServicePaymentStatus {
  none,
  submitted,
  confirmed,
  rejected;

  static ServicePaymentStatus fromValue(Object? value) {
    for (final status in values) {
      if (status.name == value) return status;
    }
    return none;
  }
}

/// The id of the conversation between a request's customer and one of its
/// technicians. One per technician, so a later one never reads what was said
/// with the one before.
String serviceTechChatId(String requestId, String technicianId) =>
    'svc__${requestId}__$technicianId';

/// A customer's request for one company to perform one catalogue service.
/// Separate from product orders: no stock or delivery.
class ServiceRequest {
  const ServiceRequest({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.companyId,
    required this.companyName,
    required this.companyServiceId,
    required this.serviceId,
    required this.serviceName,
    required this.details,
    required this.address,
    required this.contactPhone,
    required this.status,
    required this.createdAt,
    this.price,
    this.latitude,
    this.longitude,
    this.cityId,
    this.updatedAt,
    this.preferredVisit,
    this.visit,
    this.agreedPrice,
    this.paymentTiming,
    this.paymentStatus = ServicePaymentStatus.none,
    this.technicianId,
    this.technicianName = '',
  });

  final String id;
  final String customerId;
  final String customerName;
  final String companyId;
  final String companyName;
  final String companyServiceId;
  final String serviceId;
  final String serviceName;

  /// The company's price for the service when the request was sent, or null
  /// when the company had set none (then nothing is shown).
  final double? price;

  /// What the customer needs, in their own words.
  final String details;

  /// Where the service is needed: a written address, a map point, both or
  /// neither (some services are done remotely).
  final String address;
  final double? latitude;
  final double? longitude;

  /// The city the service is wanted in (a customer can ask for someone in
  /// another city). Null on requests sent before it was recorded, which were
  /// for the customer's own city.
  final String? cityId;
  final String contactPhone;
  final ServiceRequestStatus status;
  final DateTime createdAt;
  final DateTime? updatedAt;

  /// The time the customer would like, and the one the company fixed.
  final VisitSlot? preferredVisit;
  final VisitSlot? visit;

  /// What the company recorded after agreeing with the customer; null on a
  /// request it has not (or an older one), which then has no payment.
  final double? agreedPrice;
  final ServicePaymentTiming? paymentTiming;
  final ServicePaymentStatus paymentStatus;
  final String? technicianId;
  final String technicianName;

  bool get hasTechnician => (technicianId ?? '').isNotEmpty;

  bool get receiptSent =>
      paymentStatus == ServicePaymentStatus.submitted ||
      paymentStatus == ServicePaymentStatus.confirmed;

  /// Paid before the visit and not confirmed yet: the work cannot begin.
  bool get waitsForPayment =>
      paymentTiming == ServicePaymentTiming.before &&
      paymentStatus != ServicePaymentStatus.confirmed;

  /// The customer may send a receipt now (as the rules say).
  bool get canPay =>
      agreedPrice != null &&
      !receiptSent &&
      status ==
          (paymentTiming == ServicePaymentTiming.before
              ? ServiceRequestStatus.accepted
              : ServiceRequestStatus.completed);

  /// Still needs its technician.
  bool get isOpenJob =>
      status == ServiceRequestStatus.accepted ||
      status == ServiceRequestStatus.inProgress;

  String get shortId => shortReference(id);

  GeoLocation? get coordinates => GeoLocation.tryCreate(latitude, longitude);

  String? get addressText {
    final text = address.trim();
    return text.isEmpty ? null : text;
  }

  bool get hasLocation => coordinates != null || addressText != null;

  /// The customer may cancel until the work begins.
  bool get canCustomerCancel =>
      status == ServiceRequestStatus.pending ||
      status == ServiceRequestStatus.accepted;
}
