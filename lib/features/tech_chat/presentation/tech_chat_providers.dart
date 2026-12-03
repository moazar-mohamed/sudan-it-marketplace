import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../orders/domain/entities/order_entity.dart';
import '../../orders/presentation/orders_providers.dart';
import '../../service_requests/presentation/service_request_providers.dart';
import '../data/tech_chat_store.dart';
import '../domain/tech_chat.dart';

final techChatStoreProvider = Provider<TechChatStore>((ref) => TechChatStore());

final techChatProvider =
    StreamProvider.autoDispose.family<TechChat?, String>((ref, orderId) {
  if (orderId.isEmpty) return Stream.value(null);
  return ref.watch(techChatStoreProvider).watchChat(orderId);
});

/// The order, or the service request, the conversation [chatId] is about.
/// An order's has the order's id, a request's `svc__{request}__{technician}`.
final techWorkProvider =
    Provider.autoDispose.family<TechWork?, String>((ref, chatId) {
  if (chatId.startsWith('svc__')) {
    final parts = chatId.split('__');
    if (parts.length != 3) return null;
    final request =
        ref.watch(serviceRequestStreamProvider(parts[1])).asData?.value;
    if (request == null) return null;
    final current = request.technicianId == parts[2];
    return TechWork(
      companyId: request.companyId,
      customerId: request.customerId,
      customerName: request.customerName,
      name: request.serviceName,
      technicianId: parts[2],
      technicianName: current ? request.technicianName : '',
      isOpen: current && request.isOpenJob,
      serviceRequestId: request.id,
    );
  }
  final order = ref.watch(orderStreamProvider(chatId)).asData?.value;
  if (order == null) return null;
  final technicianId = order.technicianId ?? '';
  return TechWork(
    companyId: order.companyId,
    customerId: order.customerId,
    customerName: order.customerName,
    name: order.productName,
    technicianId: technicianId,
    technicianName: order.technicianName ?? '',
    isOpen: technicianId.isNotEmpty &&
        order.orderStatus != OrderStatus.completed &&
        order.orderStatus != OrderStatus.cancelled,
  );
});

final techChatMessagesProvider =
    StreamProvider.autoDispose.family<List<TechChatMessage>, String>((ref, orderId) {
  if (orderId.isEmpty) return Stream.value(const []);
  return ref.watch(techChatStoreProvider).watchMessages(orderId);
});
