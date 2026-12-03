import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sudan_it_marketplace/features/auth/presentation/auth_providers.dart';
import 'package:sudan_it_marketplace/features/chats/domain/entities/chat_conversation.dart';
import 'package:sudan_it_marketplace/features/chats/domain/entities/chat_message.dart';
import 'package:sudan_it_marketplace/features/chats/domain/repositories/chats_repository.dart';
import 'package:sudan_it_marketplace/features/chats/presentation/chat_providers.dart';
import 'package:sudan_it_marketplace/features/orders/domain/entities/order_entity.dart';
import 'package:sudan_it_marketplace/features/orders/domain/repositories/orders_repository.dart';
import 'package:sudan_it_marketplace/features/orders/presentation/orders_providers.dart';
import 'package:sudan_it_marketplace/features/orders/presentation/widgets/order_cancel_request.dart';
import 'package:sudan_it_marketplace/l10n/app_localizations.dart';

OrderEntity _order({
  OrderStatus status = OrderStatus.processing,
  PaymentStatus payment = PaymentStatus.confirmed,
  String? request,
  String? note,
  String? reply,
}) => OrderEntity(
  id: 'o12345678',
  customerId: 'cust1',
  companyId: 'c1',
  companyName: 'Nile Tech',
  productId: 'p1',
  productName: 'Router',
  quantity: 1,
  unitPrice: 100,
  productSubtotal: 100,
  installationSelected: false,
  installationFee: 0,
  deliveryFee: 0,
  totalAmount: 100,
  deliveryAddress: 'Street',
  contactPhone: '+249911111111',
  customerName: 'Amna',
  paymentStatus: payment,
  orderStatus: status,
  cancelRequestStatus: request,
  cancelRequestNote: note,
  cancelRequestReply: reply,
  createdAt: DateTime(2026, 11, 27),
);

class _FakeOrders extends Fake implements OrdersRepository {
  final requests = <String>[];
  final declines = <String>[];

  @override
  Future<void> requestCancel({
    required String orderId,
    required String note,
  }) async => requests.add(note);

  @override
  Future<void> declineCancelRequest({
    required String orderId,
    required String reply,
  }) async => declines.add(reply);
}

class _FakeChats extends Fake implements ChatsRepository {
  final sent = <String>[];

  @override
  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required ChatParticipantRole senderRole,
    required String senderName,
    required String text,
    ChatReply? replyTo,
    ChatImage? image,
  }) async => sent.add(text);
}

Widget _app(Widget child, _FakeOrders orders, _FakeChats chats) =>
    ProviderScope(
      overrides: [
        ordersRepositoryProvider.overrideWithValue(orders),
        chatsRepositoryProvider.overrideWithValue(chats),
        currentUserIdProvider.overrideWithValue('cust1'),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    );

void main() {
  test('who may ask: Processing, paid or waiting, nothing already waiting', () {
    expect(_order().canRequestCancel, isTrue);
    expect(
      _order(payment: PaymentStatus.pendingVerification).canRequestCancel,
      isTrue,
    );
    expect(_order(request: 'declined').canRequestCancel, isTrue);
    expect(_order(request: 'pending').canRequestCancel, isFalse);
    expect(
      _order(status: OrderStatus.outForDelivery).canRequestCancel,
      isFalse,
    );
  });

  testWidgets('the customer asks with a reason; it goes to the chat too', (
    tester,
  ) async {
    final orders = _FakeOrders();
    final chats = _FakeChats();
    await tester.pumpWidget(
      _app(CustomerCancelRequestCard(order: _order()), orders, chats),
    );
    await tester.tap(
      find.byKey(const ValueKey('customer-cancel-request-button')),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('cancel-request-text')),
      'Found it cheaper',
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('cancel-request-send')));
    await tester.pumpAndSettle();
    expect(orders.requests, ['Found it cheaper']);
    expect(chats.sent.single, contains('Found it cheaper'));
  });

  testWidgets('while it waits the customer sees it, and cannot ask again', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        CustomerCancelRequestCard(
          order: _order(request: 'pending', note: 'Late'),
        ),
        _FakeOrders(),
        _FakeChats(),
      ),
    );
    expect(
      find.text('You asked to cancel this order: waiting for the company.'),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('customer-cancel-request-button')),
      findsNothing,
    );
  });

  testWidgets(
    'a declined request shows the reason, and the customer may ask again',
    (tester) async {
      await tester.pumpWidget(
        _app(
          CustomerCancelRequestCard(
            order: _order(request: 'declined', reply: 'Already shipped'),
          ),
          _FakeOrders(),
          _FakeChats(),
        ),
      );
      expect(find.textContaining('Already shipped'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('customer-cancel-request-button')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'the company sees the waiting request and declines it with a reason',
    (tester) async {
      final orders = _FakeOrders();
      final chats = _FakeChats();
      await tester.pumpWidget(
        _app(
          CompanyCancelRequestCard(
            order: _order(request: 'pending', note: 'Found it cheaper'),
          ),
          orders,
          chats,
        ),
      );
      expect(find.textContaining('Found it cheaper'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('cancel-request-accept')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('cancel-request-decline')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('cancel-request-text')),
        'Already with the courier',
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('cancel-request-send')));
      await tester.pumpAndSettle();
      expect(orders.declines, ['Already with the courier']);
      expect(chats.sent.single, contains('Already with the courier'));
    },
  );

  testWidgets('no card for the company when nobody asked', (tester) async {
    await tester.pumpWidget(
      _app(
        CompanyCancelRequestCard(order: _order()),
        _FakeOrders(),
        _FakeChats(),
      ),
    );
    expect(find.byKey(const ValueKey('company-cancel-request')), findsNothing);
  });
}
