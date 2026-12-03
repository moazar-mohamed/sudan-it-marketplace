import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sudan_it_marketplace/features/chats/domain/entities/chat_conversation.dart';
import 'package:sudan_it_marketplace/features/chats/domain/entities/chat_message.dart';
import 'package:sudan_it_marketplace/features/chats/domain/repositories/chats_repository.dart';
import 'package:sudan_it_marketplace/features/chats/presentation/chat_providers.dart';
import 'package:sudan_it_marketplace/features/orders/domain/entities/order_entity.dart';
import 'package:sudan_it_marketplace/features/orders/domain/entities/visit_slot.dart';
import 'package:sudan_it_marketplace/features/orders/domain/repositories/orders_repository.dart';
import 'package:sudan_it_marketplace/features/orders/presentation/orders_providers.dart';
import 'package:sudan_it_marketplace/features/orders/presentation/widgets/order_visit.dart';
import 'package:sudan_it_marketplace/features/technician/presentation/technician_job_helpers.dart';
import 'package:sudan_it_marketplace/l10n/app_localizations.dart';

final _dec1Morning = VisitSlot(date: DateTime(2026, 12, 1), period: VisitPeriod.morning);
final _dec1Evening = VisitSlot(date: DateTime(2026, 12, 1), period: VisitPeriod.evening);
final _dec3 = VisitSlot(date: DateTime(2026, 12, 3), period: VisitPeriod.morning);

OrderEntity _order({
  String id = 'o1',
  bool installation = true,
  OrderStatus status = OrderStatus.processing,
  PaymentStatus payment = PaymentStatus.confirmed,
  VisitSlot? preferred,
  VisitSlot? visit,
  String? technicianId,
  DateTime? createdAt,
}) => OrderEntity(
  id: id,
  customerId: 'cust1',
  companyId: 'c1',
  companyName: 'Nile Tech',
  productId: 'p1',
  productName: 'Router',
  quantity: 1,
  unitPrice: 100,
  productSubtotal: 100,
  installationSelected: installation,
  installationFee: installation ? 50 : 0,
  deliveryFee: 0,
  totalAmount: installation ? 150 : 100,
  deliveryAddress: 'Street',
  contactPhone: '+249911111111',
  customerName: 'Amna',
  paymentStatus: payment,
  orderStatus: status,
  technicianId: technicianId,
  preferredVisit: preferred,
  visit: visit,
  createdAt: createdAt ?? DateTime(2026, 11, 27),
);

class _FakeOrders extends Fake implements OrdersRepository {
  final suggested = <VisitSlot>[];
  final fixed = <VisitSlot>[];

  @override
  Future<void> suggestVisit({required String orderId, required VisitSlot slot}) async =>
      suggested.add(slot);

  @override
  Future<void> setVisit({required String orderId, required VisitSlot slot}) async =>
      fixed.add(slot);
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

Widget _app(Widget child, _FakeOrders orders, _FakeChats chats) => ProviderScope(
  overrides: [
    ordersRepositoryProvider.overrideWithValue(orders),
    chatsRepositoryProvider.overrideWithValue(chats),
    currentUserIdProvider.overrideWithValue('me'),
  ],
  child: MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  ),
);

void main() {
  group('a visit slot', () {
    test('is read only when it is a real day and part of it', () {
      expect(VisitSlot.fromMap({'date': '2026-12-01', 'period': 'morning'}), _dec1Morning);
      expect(VisitSlot.fromMap({'date': '2026-12-01', 'period': 'night'}), isNull);
      expect(VisitSlot.fromMap({'date': 'tomorrow', 'period': 'morning'}), isNull);
      expect(VisitSlot.fromMap('2026-12-01'), isNull);
      expect(_dec1Evening.toMap(), {'date': '2026-12-01', 'period': 'evening'});
    });

    test('earlier first; one without a time last', () {
      expect(compareVisits(_dec1Morning, _dec1Evening), lessThan(0));
      expect(compareVisits(_dec3, _dec1Evening), greaterThan(0));
      expect(compareVisits(_dec3, null), lessThan(0));
      expect(compareVisits(null, null), 0);
      expect(firstVisitDay(DateTime(2026, 11, 30, 22)), DateTime(2026, 12, 1));
    });

    test('who may suggest and who may fix', () {
      expect(_order().canSuggestVisit, isTrue);
      expect(_order(visit: _dec3).canSuggestVisit, isFalse);
      expect(_order(installation: false).canSuggestVisit, isFalse);
      expect(_order(status: OrderStatus.outForDelivery).canSetVisit, isTrue);
      expect(_order(status: OrderStatus.completed).canSetVisit, isFalse);
    });
  });

  test('the technician\'s next job is the earliest visit among the paid ones', () {
    final jobs = [
      _order(id: 'late', visit: _dec3),
      _order(id: 'none', createdAt: DateTime(2026, 11, 1)),
      _order(id: 'soon', visit: _dec1Evening),
      _order(id: 'sooner', visit: _dec1Morning),
      // Earliest of all, but its payment is still waiting: paid jobs come first.
      _order(id: 'waiting', payment: PaymentStatus.pendingVerification, visit: VisitSlot(date: DateTime(2026, 11, 29), period: VisitPeriod.morning)),
    ];
    expect(nextJob(jobs, null)?.id, 'sooner');
  });

  testWidgets('the customer sees the fixed time', (tester) async {
    await tester.pumpWidget(_app(CustomerVisitCard(order: _order(visit: _dec3)), _FakeOrders(), _FakeChats()));
    expect(find.textContaining('3 December'), findsOneWidget);
    expect(find.byKey(const ValueKey('customer-visit-suggest')), findsNothing);
  });

  testWidgets('before it is fixed, the customer sees their suggestion and may change it', (tester) async {
    await tester.pumpWidget(
      _app(CustomerVisitCard(order: _order(preferred: _dec1Morning)), _FakeOrders(), _FakeChats()),
    );
    expect(find.textContaining('You suggested'), findsOneWidget);
    expect(find.byKey(const ValueKey('customer-visit-suggest')), findsOneWidget);
  });

  testWidgets('no card for an order without an installation', (tester) async {
    await tester.pumpWidget(
      _app(CustomerVisitCard(order: _order(installation: false)), _FakeOrders(), _FakeChats()),
    );
    expect(find.byKey(const ValueKey('customer-visit')), findsNothing);
  });

  testWidgets('the company fixes the time and the customer is told in the chat', (tester) async {
    final orders = _FakeOrders();
    final chats = _FakeChats();
    final container = ProviderContainer(
      overrides: [
        ordersRepositoryProvider.overrideWithValue(orders),
        chatsRepositoryProvider.overrideWithValue(chats),
        currentUserIdProvider.overrideWithValue('me'),
      ],
    );
    addTearDown(container.dispose);
    final error = await container.read(orderVisitActionsProvider).fix(_order(preferred: _dec1Morning), _dec3);
    expect(error, isNull);
    expect(orders.fixed, [_dec3]);
    expect(chats.sent.single, contains('December'));
  });

  testWidgets('the company sees the customer\'s suggestion next to its own time', (tester) async {
    await tester.pumpWidget(
      _app(CompanyVisitRow(order: _order(preferred: _dec1Morning)), _FakeOrders(), _FakeChats()),
    );
    expect(find.textContaining('The customer suggested'), findsOneWidget);
    expect(find.text('Not fixed yet'), findsOneWidget);
    expect(find.byKey(const ValueKey('company-visit-fix')), findsOneWidget);
  });
}
