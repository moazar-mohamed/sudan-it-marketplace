import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sudan_it_marketplace/features/auth/presentation/auth_providers.dart';
import 'package:sudan_it_marketplace/features/chats/domain/entities/chat_conversation.dart';
import 'package:sudan_it_marketplace/features/chats/domain/entities/chat_message.dart';
import 'package:sudan_it_marketplace/features/chats/domain/repositories/chats_repository.dart';
import 'package:sudan_it_marketplace/features/chats/presentation/chat_format.dart';
import 'package:sudan_it_marketplace/features/chats/presentation/chat_providers.dart';
import 'package:sudan_it_marketplace/features/chats/presentation/chat_screen.dart';
import 'package:sudan_it_marketplace/l10n/app_localizations.dart';

final _now = DateTime.now();
final _today = DateTime(_now.year, _now.month, _now.day, 9);
final _yesterday = _today.subtract(const Duration(days: 1));

ChatMessage _message(String id, ChatParticipantRole role, DateTime at) =>
    ChatMessage(
      id: id,
      senderId: role == ChatParticipantRole.customer ? 'cust1' : 'ca1',
      senderRole: role,
      senderName: role == ChatParticipantRole.customer ? 'Amna' : 'Nile Tech',
      text: 'message $id',
      createdAt: at,
    );

class _FakeChats extends Fake implements ChatsRepository {
  _FakeChats(this.conversation, this.messages);

  final ChatConversation conversation;
  final List<ChatMessage> messages;

  @override
  Stream<ChatConversation?> watchConversation(String chatId) =>
      Stream.value(conversation);

  @override
  Stream<List<ChatMessage>> watchMessages(String chatId) =>
      Stream.value(messages);

  @override
  Future<void> markRead({
    required String chatId,
    required ChatParticipantRole role,
  }) async {}
}

Widget _app(_FakeChats chats) => ProviderScope(
  overrides: [
    chatsRepositoryProvider.overrideWithValue(chats),
    currentUserIdProvider.overrideWithValue('cust1'),
  ],
  child: const MaterialApp(
    locale: Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: ChatScreen(
      chatId: 'cust1_company_c1',
      role: ChatParticipantRole.customer,
    ),
  ),
);

void main() {
  test(
    'the first unread is the other side\'s first message after the read',
    () {
      final list = [
        (id: 'a', mine: false, createdAt: _yesterday),
        (id: 'b', mine: true, createdAt: _today),
        (id: 'c', mine: false, createdAt: _today.add(const Duration(hours: 1))),
      ];
      expect(chatFirstUnreadId(list, _yesterday), 'c');
      expect(
        chatFirstUnreadId(list, _today.add(const Duration(hours: 2))),
        isNull,
      );
      expect(chatFirstUnreadId(list, null), 'a');
    },
  );

  testWidgets('days are named, and new messages are marked once', (
    tester,
  ) async {
    final conversation = ChatConversation(
      id: 'cust1_company_c1',
      customerId: 'cust1',
      companyId: 'c1',
      customerName: 'Amna',
      companyName: 'Nile Tech',
      createdAt: _yesterday,
      // Read yesterday, before the company's answer this morning.
      customerLastReadAt: _yesterday.add(const Duration(minutes: 5)),
    );
    await tester.pumpWidget(
      _app(
        _FakeChats(conversation, [
          _message('m1', ChatParticipantRole.customer, _yesterday),
          _message('m2', ChatParticipantRole.company, _today),
          _message(
            'm3',
            ChatParticipantRole.company,
            _today.add(const Duration(minutes: 1)),
          ),
        ]),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Yesterday'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('New messages'), findsOneWidget);
    // The marker sits above the first new message, under today's separator.
    final today = tester.getTopLeft(find.text('Today')).dy;
    final marker = tester.getTopLeft(find.text('New messages')).dy;
    final first = tester.getTopLeft(find.text('message m2')).dy;
    expect(today < marker && marker < first, isTrue);
  });
}
