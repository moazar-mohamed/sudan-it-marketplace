import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../orders/domain/entities/visit_slot.dart';
import '../../domain/entities/service_request.dart';

/// Firestore mapping of `service_requests/{id}`.
class ServiceRequestModel {
  const ServiceRequestModel._();

  static ServiceRequest fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data() ?? const <String, dynamic>{};
    final rawPrice = data['price'];
    final rawLatitude = data['latitude'];
    final rawLongitude = data['longitude'];
    return ServiceRequest(
      id: snapshot.id,
      customerId: data['customerId'] as String? ?? '',
      customerName: data['customerName'] as String? ?? '',
      companyId: data['companyId'] as String? ?? '',
      companyName: data['companyName'] as String? ?? '',
      companyServiceId: data['companyServiceId'] as String? ?? '',
      serviceId: data['serviceId'] as String? ?? '',
      serviceName: data['serviceName'] as String? ?? '',
      price: rawPrice is num && rawPrice > 0 ? rawPrice.toDouble() : null,
      details: data['details'] as String? ?? '',
      address: data['address'] as String? ?? '',
      latitude: rawLatitude is num ? rawLatitude.toDouble() : null,
      longitude: rawLongitude is num ? rawLongitude.toDouble() : null,
      cityId: data['cityId'] as String?,
      contactPhone: data['contactPhone'] as String? ?? '',
      status: ServiceRequestStatus.fromValue(data['status'] as String?),
      // A just-written server timestamp is null until the server confirms it.
      createdAt: _date(data['createdAt']) ?? DateTime.now(),
      updatedAt: _date(data['updatedAt']),
      preferredVisit: VisitSlot.fromMap(data['preferredVisit']),
      visit: VisitSlot.fromMap(data['visit']),
      agreedPrice: data['agreedPrice'] is num
          ? (data['agreedPrice'] as num).toDouble()
          : null,
      paymentTiming: ServicePaymentTiming.fromValue(data['paymentTiming']),
      paymentStatus: ServicePaymentStatus.fromValue(data['paymentStatus']),
      technicianId: data['technicianId'] as String?,
      technicianName: data['technicianName'] as String? ?? '',
    );
  }

  /// The document a customer writes when sending [request]. The price is
  /// left null (never 0) when the company set none.
  static Map<String, dynamic> toCreateMap(ServiceRequest request) {
    final coordinates = request.coordinates;
    return {
      'id': request.id,
      'customerId': request.customerId,
      'customerName': request.customerName.trim(),
      'companyId': request.companyId,
      'companyName': request.companyName,
      'companyServiceId': request.companyServiceId,
      'serviceId': request.serviceId,
      'serviceName': request.serviceName,
      'price': request.price,
      'details': request.details.trim(),
      'address': request.address.trim(),
      'latitude': coordinates?.latitude,
      'longitude': coordinates?.longitude,
      // Left out (not null) when there is none: the rules read an absent city
      // as the customer's own.
      if (request.cityId != null) 'cityId': request.cityId,
      'contactPhone': request.contactPhone.trim(),
      if (request.preferredVisit != null)
        'preferredVisit': request.preferredVisit!.toMap(),
      'status': ServiceRequestStatus.pending.value,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  static DateTime? _date(Object? value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }
}
