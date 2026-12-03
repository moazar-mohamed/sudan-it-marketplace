import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sudan_it_marketplace/features/chat_block/chat_block.dart';
import 'package:sudan_it_marketplace/l10n/app_localizations.dart';

class _FakeStore extends ChatBlockStore {
  _FakeStore(this.block);

  ChatBlock block;
  ChatBlock? saved;

  @override
  Stream<ChatBlock> watch(ChatBlockPair pair) => Stream.value(block);

  @override
  Future<void> save(ChatBlockPair pair, ChatBlock block) async => saved = block;
}

const _pair = (customerId: 'cust1', companyId: 'c1', technicianId: '');

Widget _app(_FakeStore store, {required bool customer, bool workOpen = false}) =>
    ProviderScope(
      overrides: [chatBlockStoreProvider.overrideWithValue(store)],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          appBar: AppBar(
            actions: [
              ChatBlockMenu(
                pair: _pair,
                isCustomer: customer,
                name: 'Nile Tech',
                workOpen: workOpen,
              ),
            ],
          ),
          bottomNavigationBar: ChatBlockedBar(
            state: ChatBlockState.mine,
            pair: _pair,
            isCustomer: customer,
            name: 'Nile Tech',
          ),
        ),
      ),
    );

void main() {
  test('says who closed the conversation', () {
    ChatBlockState at(
      ChatBlock? b, {
      bool customer = true,
      bool open = false,
    }) => chatBlockState(b, isCustomer: customer, workOpen: open);
    const byCustomer = ChatBlock(byCustomer: true);
    const byCompany = ChatBlock(byCompany: true);
    expect(at(null), ChatBlockState.none);
    expect(at(byCustomer), ChatBlockState.mine);
    expect(at(byCustomer, customer: false), ChatBlockState.theirs);
    expect(at(byCompany), ChatBlockState.theirs);
    expect(at(byCompany, customer: false), ChatBlockState.mine);
    // An open order's conversation stays open to a company's block only.
    expect(at(byCompany, open: true), ChatBlockState.none);
    expect(at(byCompany, customer: false, open: true), ChatBlockState.none);
    expect(at(byCustomer, open: true), ChatBlockState.mine);
  });

  testWidgets('the customer blocks after confirming', (tester) async {
    final store = _FakeStore(const ChatBlock(byCompany: true));
    await tester.pumpWidget(_app(store, customer: true, workOpen: true));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('chat-block-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Block'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Your order continues'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('chat-block-confirm')));
    await tester.pumpAndSettle();
    expect(store.saved?.byCustomer, isTrue);
    expect(store.saved?.byCompany, isTrue);
  });

  testWidgets('unblocking needs no confirmation', (tester) async {
    final store = _FakeStore(const ChatBlock(byCustomer: true));
    await tester.pumpWidget(_app(store, customer: true));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('chat-unblock')));
    await tester.pumpAndSettle();
    expect(store.saved?.byCustomer, isFalse);
  });

  testWidgets("a company is not offered it while the order is open", (
    tester,
  ) async {
    final store = _FakeStore(const ChatBlock());
    await tester.pumpWidget(_app(store, customer: false, workOpen: true));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('chat-block-menu')), findsNothing);
    await tester.pumpWidget(_app(store, customer: false));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('chat-block-menu')), findsOneWidget);
  });
}
