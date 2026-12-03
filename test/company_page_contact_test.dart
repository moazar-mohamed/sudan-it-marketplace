import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sudan_it_marketplace/features/auth/domain/entities/user_profile.dart';
import 'package:sudan_it_marketplace/features/auth/domain/entities/user_role.dart';
import 'package:sudan_it_marketplace/features/auth/domain/repositories/user_profile_repository.dart';
import 'package:sudan_it_marketplace/features/auth/presentation/auth_providers.dart';
import 'package:sudan_it_marketplace/features/categories/presentation/category_providers.dart';
import 'package:sudan_it_marketplace/features/chats/data/datasources/chats_remote_data_source.dart';
import 'package:sudan_it_marketplace/features/chats/data/models/chat_models.dart';
import 'package:sudan_it_marketplace/features/chats/data/repositories/chats_repository_impl.dart';
import 'package:sudan_it_marketplace/features/chats/domain/entities/chat_conversation.dart';
import 'package:sudan_it_marketplace/features/chats/domain/entities/chat_message.dart';
import 'package:sudan_it_marketplace/features/chats/domain/repositories/chats_repository.dart';
import 'package:sudan_it_marketplace/features/chats/presentation/chat_providers.dart';
import 'package:sudan_it_marketplace/features/chats/presentation/chat_screen.dart';
import 'package:sudan_it_marketplace/features/companies/domain/entities/company.dart';
import 'package:sudan_it_marketplace/features/companies/presentation/company_details_screen.dart';
import 'package:sudan_it_marketplace/features/company_services/domain/entities/company_service.dart';
import 'package:sudan_it_marketplace/features/company_services/presentation/company_service_providers.dart';
import 'package:sudan_it_marketplace/features/products/domain/entities/product.dart';
import 'package:sudan_it_marketplace/features/products/presentation/products_providers.dart';
import 'package:sudan_it_marketplace/features/reviews/domain/review.dart';
import 'package:sudan_it_marketplace/features/reviews/presentation/reviews_providers.dart';
import 'package:sudan_it_marketplace/features/services/domain/entities/catalog_service.dart';
import 'package:sudan_it_marketplace/features/services/presentation/service_providers.dart';
import 'package:sudan_it_marketplace/l10n/app_localizations.dart';

final _created = DateTime(2026, 11, 27, 10);

const _company = Company(
  id: 'c1',
  name: 'Nile Tech',
  rating: 4.5,
  reviewCount: 3,
  status: 'active',
);

CatalogService _service(String id, String name) => CatalogService(
  id: id,
  categoryId: 'cat1',
  name: name,
  description: '',
  isActive: true,
  createdAt: _created,
);

CompanyService _offer(
  String id,
  String companyId,
  String serviceId, {
  double? price,
}) => CompanyService(
  id: id,
  companyId: companyId,
  serviceId: serviceId,
  isActive: true,
  createdAt: _created,
  price: price,
);

/// Records what «تواصل» asked for and serves the conversation it opens.
class _FakeChats extends Fake implements ChatsRepository {
  final opened = <Map<String, String>>[];
  ChatConversation? conversation;

  @override
  Future<String> openCompanyChat({
    required String customerId,
    required String customerName,
    required String companyId,
    required String companyName,
  }) async {
    opened.add({
      'customerId': customerId,
      'customerName': customerName,
      'companyId': companyId,
      'companyName': companyName,
    });
    conversation = ChatConversation(
      id: ChatConversation.companyChatId(customerId, companyId),
      customerId: customerId,
      companyId: companyId,
      customerName: customerName,
      companyName: companyName,
      createdAt: _created,
    );
    return conversation!.id;
  }

  @override
  Stream<ChatConversation?> watchConversation(String chatId) =>
      Stream.value(conversation);

  @override
  Stream<List<ChatMessage>> watchMessages(String chatId) =>
      Stream.value(const []);

  @override
  Future<void> markRead({
    required String chatId,
    required ChatParticipantRole role,
  }) async {}
}

class _FakeProfiles extends Fake implements UserProfileRepository {
  @override
  Future<UserProfile?> fetchProfile(String userId) async => UserProfile(
    id: userId,
    fullName: 'Amna Ali',
    email: 'amna@example.test',
    role: UserRole.customer,
    isActive: true,
    createdAt: _created,
  );
}

class _RecordingRemote extends Fake implements ChatsRemoteDataSource {
  final calls = <Map<String, String>>[];

  @override
  Future<void> openCompanyChat({
    required String customerId,
    required String customerName,
    required String companyId,
    required String companyName,
  }) async {
    calls.add({'customerName': customerName, 'companyName': companyName});
  }
}

Widget _app(_FakeChats chats) {
  return ProviderScope(
    overrides: [
      chatsRepositoryProvider.overrideWithValue(chats),
      currentUserIdProvider.overrideWithValue('cust1'),
      userProfileRepositoryProvider.overrideWithValue(_FakeProfiles()),
      marketplaceProductsProvider.overrideWithValue(const <Product>[]),
      allCategoriesProvider.overrideWith((ref) => Stream.value(const [])),
      ratingsProvider.overrideWith(
        (ref) => Stream.value(const <String, RatingStats>{}),
      ),
      companyPublicReviewsProvider.overrideWith(
        (ref, id) => Stream.value(const <Review>[]),
      ),
      marketplaceServicesProvider.overrideWithValue(
        AsyncData([
          _service('svc1', 'Printer repair'),
          _service('svc2', 'Network setup'),
        ]),
      ),
      allActiveCompanyServicesProvider.overrideWith(
        (ref) => Stream.value([
          _offer('c1_svc1', 'c1', 'svc1', price: 15000),
          _offer('c2_svc2', 'c2', 'svc2', price: 9000),
        ]),
      ),
    ],
    child: const MaterialApp(
      locale: Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: CompanyDetailsScreen(company: _company),
    ),
  );
}

void main() {
  group("the customer's general chat with a company", () {
    test('has one fixed id per customer and company, and no anchor', () {
      expect(ChatConversation.companyChatId('cust1', 'c1'), 'cust1_company_c1');
      final map = ChatModels.companyChatCreateMap(
        customerId: 'cust1',
        companyId: 'c1',
        customerName: 'Amna',
        companyName: 'Nile Tech',
      );
      expect(map['id'], 'cust1_company_c1');
      expect(map['productName'], '');
      expect(map['serviceName'], '');
      expect(map['orderId'], isNull);
      expect(map['serviceRequestId'], isNull);
      expect(map.containsKey('productId'), isFalse);
      expect(map.containsKey('companyServiceId'), isFalse);
    });

    test('is a company chat with no subject', () {
      final chat = ChatConversation(
        id: 'cust1_company_c1',
        customerId: 'cust1',
        companyId: 'c1',
        customerName: 'Amna',
        companyName: 'Nile Tech',
        createdAt: _created,
      );
      expect(chat.isCompanyChat, isTrue);
      expect(chat.isInquiry, isTrue);
    });

    test('the repository trims the names and returns the fixed id', () async {
      final remote = _RecordingRemote();
      final id = await ChatsRepositoryImpl(remote).openCompanyChat(
        customerId: 'cust1',
        customerName: '  Amna ',
        companyId: 'c1',
        companyName: ' Nile Tech ',
      );
      expect(id, 'cust1_company_c1');
      expect(remote.calls.single, {
        'customerName': 'Amna',
        'companyName': 'Nile Tech',
      });
    });
  });

  group('the company page', () {
    testWidgets('«Contact» opens the general chat, with no subject line', (
      tester,
    ) async {
      final chats = _FakeChats();
      await tester.pumpWidget(_app(chats));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('company-contact')));
      await tester.pumpAndSettle();

      expect(chats.opened.single, {
        'customerId': 'cust1',
        'customerName': 'Amna Ali',
        'companyId': 'c1',
        'companyName': 'Nile Tech',
      });
      expect(find.byType(ChatScreen), findsOneWidget);
      expect(find.textContaining('Question'), findsNothing);
      expect(
        find.text('A question before ordering - no order yet'),
        findsNothing,
      );
    });

    testWidgets("lists the company's own services with its price", (
      tester,
    ) async {
      await tester.pumpWidget(_app(_FakeChats()));
      await tester.pumpAndSettle();

      expect(find.text('Services (1)'), findsOneWidget);
      expect(find.text('Printer repair'), findsOneWidget);
      // Another company's service is not this company's.
      expect(find.text('Network setup'), findsNothing);
      expect(find.textContaining('15,000'), findsOneWidget);
      expect(find.textContaining('Starts from'), findsNothing);
    });
  });
}
