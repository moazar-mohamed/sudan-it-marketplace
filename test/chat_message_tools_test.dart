import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sudan_it_marketplace/features/chats/domain/entities/chat_conversation.dart';
import 'package:sudan_it_marketplace/features/chats/domain/entities/chat_message.dart';
import 'package:sudan_it_marketplace/features/chats/domain/repositories/chats_repository.dart';
import 'package:sudan_it_marketplace/features/chats/presentation/chat_providers.dart';
import 'package:sudan_it_marketplace/features/chats/presentation/chat_screen.dart';
import 'package:sudan_it_marketplace/features/reports/domain/report.dart';
import 'package:sudan_it_marketplace/features/reports/presentation/reports_providers.dart';
import 'package:sudan_it_marketplace/l10n/app_localizations.dart';

final _now = DateTime.now();

ChatMessage _msg(
  String id,
  ChatParticipantRole role, {
  required String text,
  Duration ago = const Duration(minutes: 2),
  ChatReply? replyTo,
  DateTime? editedAt,
  bool deleted = false,
}) => ChatMessage(
  id: id,
  senderId: role == ChatParticipantRole.customer ? 'cust1' : 'ca1',
  senderRole: role,
  senderName: role == ChatParticipantRole.customer ? 'Amna' : 'Nile Tech',
  text: text,
  createdAt: _now.subtract(ago),
  replyTo: replyTo,
  editedAt: editedAt,
  deleted: deleted,
);

final _conversation = ChatConversation(
  id: 'cust1_company_c1',
  customerId: 'cust1',
  companyId: 'c1',
  customerName: 'Amna',
  companyName: 'Nile Tech',
  createdAt: _now.subtract(const Duration(hours: 1)),
  customerLastReadAt: _now,
);

class _FakeChats extends Fake implements ChatsRepository {
  _FakeChats(this.messages);

  final List<ChatMessage> messages;
  final sent = <({String text, ChatReply? replyTo})>[];
  final edits = <({String id, String text})>[];
  final deletes = <String>[];

  @override
  Stream<ChatConversation?> watchConversation(String chatId) =>
      Stream.value(_conversation);

  @override
  Stream<List<ChatMessage>> watchMessages(String chatId) =>
      Stream.value(messages);

  @override
  Future<void> markRead({
    required String chatId,
    required ChatParticipantRole role,
  }) async {}

  @override
  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required ChatParticipantRole senderRole,
    required String senderName,
    required String text,
    ChatReply? replyTo,
    ChatImage? image,
  }) async => sent.add((text: text, replyTo: replyTo));

  @override
  Future<void> editMessage({
    required String chatId,
    required ChatMessage message,
    required String text,
  }) async => edits.add((id: message.id, text: text));

  @override
  Future<void> deleteMessage({
    required String chatId,
    required ChatMessage message,
  }) async => deletes.add(message.id);
}

class _FakeReports extends ReportActions {
  _FakeReports(super.ref);

  static final drafts = <ReportDraft>[];

  @override
  Future<String?> submit(ReportDraft draft) async {
    drafts.add(draft);
    return null;
  }
}

Widget _app(_FakeChats chats) => ProviderScope(
  overrides: [
    reportActionsProvider.overrideWith(_FakeReports.new),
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
  final question = _msg(
    'q',
    ChatParticipantRole.customer,
    text: 'Is it in stock?',
    ago: const Duration(minutes: 10),
  );
  final answer = _msg(
    'a',
    ChatParticipantRole.company,
    text: 'Yes, three left',
    replyTo: const ChatReply(
      id: 'q',
      text: 'Is it in stock?',
      senderRole: ChatParticipantRole.customer,
    ),
    editedAt: _now,
  );
  final gone = _msg(
    'g',
    ChatParticipantRole.customer,
    text: '',
    deleted: true,
    ago: const Duration(minutes: 1),
  );

  testWidgets('shows quotes, «edited» and deleted messages', (tester) async {
    await tester.pumpWidget(_app(_FakeChats([question, answer, gone])));
    await tester.pumpAndSettle();

    final quote = find.byKey(const ValueKey('message-quote'));
    expect(quote, findsOneWidget);
    expect(
      find.descendant(of: quote, matching: find.text('You')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('message-edited')), findsOneWidget);
    expect(find.text('This message was deleted'), findsOneWidget);
  });

  testWidgets('own message: reply, copy, edit, delete; edit saves the text', (
    tester,
  ) async {
    final chats = _FakeChats([question, answer]);
    await tester.pumpWidget(_app(chats));
    await tester.pumpAndSettle();

    await tester.longPress(
      find.descendant(
        of: find.byKey(const ValueKey('message-q')),
        matching: find.text('Is it in stock?'),
      ),
    );
    await tester.pumpAndSettle();
    for (final a in ['reply', 'copy', 'edit', 'delete']) {
      expect(find.byKey(ValueKey('message-action-$a')), findsOneWidget);
    }
    await tester.tap(find.byKey(const ValueKey('message-action-edit')));
    await tester.pumpAndSettle();
    expect(find.text('Edit message'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Is it still in stock?');
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();
    expect(chats.edits.single, (id: 'q', text: 'Is it still in stock?'));
    expect(find.byKey(const ValueKey('chat-draft-bar')), findsNothing);
  });

  testWidgets(
    "the other side's message: reply and copy only; a reply quotes it",
    (tester) async {
      final chats = _FakeChats([question, answer]);
      await tester.pumpWidget(_app(chats));
      await tester.pumpAndSettle();

      await tester.longPress(find.text('Yes, three left'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('message-action-edit')), findsNothing);
      expect(find.byKey(const ValueKey('message-action-delete')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('message-action-reply')));
      await tester.pumpAndSettle();
      expect(find.text('Replying to a message'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'I will take one');
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();
      expect(chats.sent.single.text, 'I will take one');
      expect(chats.sent.single.replyTo?.id, 'a');
    },
  );

  testWidgets('deleting asks first, then deletes', (tester) async {
    final chats = _FakeChats([question]);
    await tester.pumpWidget(_app(chats));
    await tester.pumpAndSettle();

    await tester.longPress(find.text('Is it in stock?'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('message-action-delete')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('message-delete-confirm')));
    await tester.pumpAndSettle();
    expect(chats.deletes, ['q']);
  });

  test('editing closes 15 minutes after sending', () {
    final fresh = _msg('f', ChatParticipantRole.customer, text: 'x');
    final old = _msg(
      'o',
      ChatParticipantRole.customer,
      text: 'x',
      ago: const Duration(minutes: 16),
    );
    expect(fresh.canBeEditedBy('cust1', _now), isTrue);
    expect(fresh.canBeEditedBy('ca1', _now), isFalse);
    expect(old.canBeEditedBy('cust1', _now), isFalse);
  });

  testWidgets('a picture without a caption shows only the picture', (
    tester,
  ) async {
    // A 1×1 transparent PNG.
    final png = Uint8List.fromList(const [
      137,
      80,
      78,
      71,
      13,
      10,
      26,
      10,
      0,
      0,
      0,
      13,
      73,
      72,
      68,
      82,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      1,
      8,
      6,
      0,
      0,
      0,
      31,
      21,
      196,
      137,
      0,
      0,
      0,
      13,
      73,
      68,
      65,
      84,
      120,
      156,
      99,
      0,
      1,
      0,
      0,
      5,
      0,
      1,
      13,
      10,
      45,
      180,
      0,
      0,
      0,
      0,
      73,
      69,
      78,
      68,
      174,
      66,
      96,
      130,
    ]);
    final picture = ChatMessage(
      id: 'p',
      senderId: 'ca1',
      senderRole: ChatParticipantRole.company,
      senderName: 'Nile Tech',
      text: ChatMessage.imageOnlyText,
      createdAt: _now,
      image: ChatImage(bytes: png, width: 1, height: 1),
    );
    await tester.pumpWidget(_app(_FakeChats([picture])));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('message-image')), findsOneWidget);
    expect(find.text(ChatMessage.imageOnlyText), findsNothing);
    expect(find.byKey(const ValueKey('chat-picture-button')), findsOneWidget);
  });

  testWidgets("reporting the other side's message sends its text", (
    tester,
  ) async {
    _FakeReports.drafts.clear();
    await tester.pumpWidget(_app(_FakeChats([question, answer])));
    await tester.pumpAndSettle();

    await tester.longPress(find.text('Yes, three left'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('message-action-report')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('report-reason-chat_fraud')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('report-send')));
    await tester.pumpAndSettle();

    final draft = _FakeReports.drafts.single;
    expect(draft.reason, ReportReason.chatFraud);
    expect(draft.chatRef?.messageId, 'a');
    expect(draft.chatRef?.text, 'Yes, three left');
    expect(draft.chatRef?.senderRole, 'company');
  });

  testWidgets('own message has no report', (tester) async {
    await tester.pumpWidget(_app(_FakeChats([question])));
    await tester.pumpAndSettle();
    await tester.longPress(find.text('Is it in stock?'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('message-action-report')), findsNothing);
  });
}
