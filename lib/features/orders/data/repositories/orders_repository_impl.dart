import '../../domain/entities/order_entity.dart';
import '../../domain/entities/visit_slot.dart';
import '../../domain/repositories/orders_repository.dart';
import '../datasources/orders_remote_data_source.dart';
import '../models/order_model.dart';
import '../../domain/entities/order_receipt.dart';

class OrdersRepositoryImpl implements OrdersRepository {
  const OrdersRepositoryImpl(this._remoteDataSource);

  final OrdersRemoteDataSource _remoteDataSource;

  @override
  Future<OrderEntity> createOrder({
    required String orderId,
    required String customerId,
    required String companyId,
    String companyName = '',
    required String productId,
    required String productName,
    required int quantity,
    required double unitPrice,
    required double productSubtotal,
    required bool installationSelected,
    required double installationFee,
    required double deliveryFee,
    required double totalAmount,
    required String deliveryAddress,
    required String contactPhone,
    DeliveryMethod deliveryMethod = DeliveryMethod.delivery,
    String? deliveryCityId,
    String customerName = '',
    String? receiptFileName,
    double? deliveryLatitude,
    double? deliveryLongitude,
    ReceiptImage? receipt,
  }) async {
    final model = OrderModel(
      id: orderId,
      customerId: customerId,
      companyId: companyId,
      companyName: companyName,
      productId: productId,
      productName: productName,
      quantity: quantity,
      unitPrice: unitPrice,
      productSubtotal: productSubtotal,
      installationSelected: installationSelected,
      installationFee: installationFee,
      deliveryFee: deliveryFee,
      totalAmount: totalAmount,
      deliveryAddress: deliveryAddress,
      contactPhone: contactPhone,
      deliveryMethod: deliveryMethod,
      deliveryCityId: deliveryCityId,
      customerName: customerName,
      paymentStatus: PaymentStatus.pendingVerification,
      orderStatus: OrderStatus.processing,
      // The marker the company sees; the image itself lives in order_receipts.
      receiptFileName: receipt?.fileName ?? receiptFileName,
      deliveryLatitude: deliveryLatitude,
      deliveryLongitude: deliveryLongitude,
      createdAt: DateTime.now(),
    );

    final created =
        await _remoteDataSource.createOrder(model, receipt: receipt);
    // The two names are the ones that were stored (the product's own), not
    // the ones passed in: what is built from this order next, such as its
    // "new order" notification, must name the product as the order does.
    return model.toEntity().copyWith(
          id: created.id,
          productName: created.productName,
          companyName: created.companyName,
        );
  }

  @override
  Future<OrderReceipt?> getReceipt(String orderId) =>
      _remoteDataSource.getReceipt(orderId);

  @override
  Future<void> attachReceipt({
    required String orderId,
    required String receiptFileName,
  }) {
    return _remoteDataSource.attachReceipt(
      orderId: orderId,
      receiptFileName: receiptFileName,
    );
  }

  @override
  Future<OrderEntity?> getOrderById(String orderId) async {
    final model = await _remoteDataSource.getOrderById(orderId);
    return model?.toEntity();
  }

  @override
  Stream<OrderEntity?> watchOrder(String orderId) {
    return _remoteDataSource
        .watchOrder(orderId)
        .map((model) => model?.toEntity());
  }

  @override
  Stream<List<OrderEntity>> watchCustomerOrders(String customerId) {
    return _remoteDataSource
        .watchCustomerOrders(customerId)
        .map((models) => models.map((m) => m.toEntity()).toList());
  }

  @override
  Stream<List<OrderEntity>> watchCompanyOrders(String companyId) {
    return _remoteDataSource
        .watchCompanyOrders(companyId)
        .map((models) => models.map((m) => m.toEntity()).toList());
  }

  @override
  Stream<List<OrderEntity>> watchTechnicianOrders(String technicianId) {
    return _remoteDataSource
        .watchTechnicianOrders(technicianId)
        .map((models) => models.map((m) => m.toEntity()).toList());
  }

  @override
  Future<void> updateOrderStatus({
    required String orderId,
    required OrderStatus orderStatus,
  }) {
    return _remoteDataSource.updateOrderStatus(
      orderId: orderId,
      orderStatus: orderStatus.value,
    );
  }

  @override
  Future<OrderEntity> confirmPayment(String orderId) async {
    final order = await _remoteDataSource.confirmPayment(orderId);
    return order.toEntity();
  }

  @override
  Future<void> suggestVisit({required String orderId, required VisitSlot slot}) =>
      _remoteDataSource.suggestVisit(orderId: orderId, slot: slot);

  @override
  Future<void> setVisit({required String orderId, required VisitSlot slot}) =>
      _remoteDataSource.setVisit(orderId: orderId, slot: slot);

  @override
  Future<void> requestCancel({required String orderId, required String note}) =>
      _remoteDataSource.requestCancel(orderId: orderId, note: note);

  @override
  Future<void> declineCancelRequest({
    required String orderId,
    required String reply,
  }) => _remoteDataSource.declineCancelRequest(orderId: orderId, reply: reply);

  @override
  Future<void> cancelOrder({
    required String orderId,
    required OrderCancelReason reason,
  }) {
    return _remoteDataSource.cancelOrder(orderId: orderId, reason: reason);
  }

  @override
  Future<int> expireOverdueOrders(String companyId) {
    return _remoteDataSource.expireOverdueOrders(companyId);
  }

  @override
  Future<void> assignTechnician({
    required String orderId,
    required String technicianId,
    required String technicianName,
  }) {
    return _remoteDataSource.assignTechnician(
      orderId: orderId,
      technicianId: technicianId,
      technicianName: technicianName,
    );
  }

  @override
  Future<void> startChat(OrderEntity order) {
    return _remoteDataSource.startChat(
      orderId: order.id,
      customerId: order.customerId,
      companyId: order.companyId,
      customerName: order.customerName,
      companyName: order.companyName,
      productName: order.productName,
    );
  }
}
