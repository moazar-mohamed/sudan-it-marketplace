import 'dart:async';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/push/push_relay.dart';
import '../../domain/entities/chat_conversation.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/chats_repository.dart';
import '../datasources/chats_remote_data_source.dart';

class ChatsRepositoryImpl implements ChatsRepository {
  const ChatsRepositoryImpl(
    this._remoteDataSource, [
    this._pushRelay = const NoPushRelay(),
  ]);

  final ChatsRemoteDataSource _remoteDataSource;
  final PushRelay _pushRelay;

  @override
  Stream<List<ChatConversation>> watchCustomerConversations(
    String customerId,
  ) =>
      _remoteDataSource.watchCustomerConversations(customerId);

  @override
  Stream<List<ChatConversation>> watchCompanyConversations(String companyId) =>
      _remoteDataSource.watchCompanyConversations(companyId);

  @override
  Stream<ChatConversation?> watchConversation(String chatId) =>
      _remoteDataSource.watchConversation(chatId);

  @override
  Stream<List<ChatMessage>> watchMessages(String chatId) =>
      _remoteDataSource.watchMessages(chatId);

  @override
  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required ChatParticipantRole senderRole,
    required String senderName,
    required String text,
    ChatReply? replyTo,
    ChatImage? image,
  }) async {
    var trimmed = text.trim();
    if (trimmed.isEmpty && image != null) trimmed = ChatMessage.imageOnlyText;
    if (trimmed.isEmpty || trimmed.length > ChatMessage.maxLength) {
      throw const AppException(AppErrorCode.chatMessageInvalid);
    }
    final messageId = await _remoteDataSource.sendMessage(
      chatId: chatId,
      senderId: senderId,
      senderRole: senderRole,
      senderName: senderName.trim(),
      text: trimmed,
      replyTo: replyTo,
      image: image,
    );
    // The other side's phones hear about it (in the background: sending
    // never waits for the push).
    unawaited(_pushRelay.chatMessage(chatId: chatId, messageId: messageId));
  }

  @override
  Future<void> editMessage({
    required String chatId,
    required ChatMessage message,
    required String text,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || trimmed.length > ChatMessage.maxLength) {
      throw const AppException(AppErrorCode.chatSendFailed);
    }
    if (trimmed == message.text) return;
    await _remoteDataSource.reviseMessage(
      chatId: chatId,
      message: message,
      text: trimmed,
    );
  }

  @override
  Future<void> deleteMessage({
    required String chatId,
    required ChatMessage message,
  }) => _remoteDataSource.reviseMessage(
    chatId: chatId,
    message: message,
    text: null,
  );

  @override
  Future<void> markRead({
    required String chatId,
    required ChatParticipantRole role,
  }) =>
      _remoteDataSource.markRead(chatId: chatId, role: role);

  @override
  Future<String> openProductInquiry({
    required String customerId,
    required String customerName,
    required String companyId,
    required String companyName,
    required String productId,
    required String productName,
  }) async {
    await _remoteDataSource.openProductInquiry(
      customerId: customerId,
      customerName: customerName.trim(),
      companyId: companyId,
      companyName: companyName.trim(),
      productId: productId,
      productName: productName,
    );
    return ChatConversation.productInquiryId(customerId, productId);
  }

  @override
  Future<String> openServiceInquiry({
    required String customerId,
    required String customerName,
    required String companyId,
    required String companyName,
    required String companyServiceId,
    required String serviceName,
  }) async {
    await _remoteDataSource.openServiceInquiry(
      customerId: customerId,
      customerName: customerName.trim(),
      companyId: companyId,
      companyName: companyName.trim(),
      companyServiceId: companyServiceId,
      serviceName: serviceName,
    );
    return ChatConversation.serviceInquiryId(customerId, companyServiceId);
  }

  @override
  Future<String> openCompanyChat({
    required String customerId,
    required String customerName,
    required String companyId,
    required String companyName,
  }) async {
    await _remoteDataSource.openCompanyChat(
      customerId: customerId,
      customerName: customerName.trim(),
      companyId: companyId,
      companyName: companyName.trim(),
    );
    return ChatConversation.companyChatId(customerId, companyId);
  }
}
