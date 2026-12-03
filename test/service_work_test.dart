import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sudan_it_marketplace/core/theme/app_theme.dart';
import 'package:sudan_it_marketplace/features/companies/presentation/companies_providers.dart';
import 'package:sudan_it_marketplace/features/notifications/presentation/notification_events.dart';
import 'package:sudan_it_marketplace/features/orders/domain/entities/visit_slot.dart';
import 'package:sudan_it_marketplace/features/service_requests/domain/entities/service_request.dart';
import 'package:sudan_it_marketplace/features/service_requests/presentation/service_request_providers.dart';
import 'package:sudan_it_marketplace/features/service_requests/presentation/widgets/service_work_widgets.dart';
import 'package:sudan_it_marketplace/features/tech_chat/presentation/tech_chat_providers.dart';
import 'package:sudan_it_marketplace/features/technician/presentation/jobs/technician_service_screen.dart';
import 'package:sudan_it_marketplace/features/technicians/domain/entities/technician.dart';
import 'package:sudan_it_marketplace/features/technicians/presentation/technicians_providers.dart';
import 'package:sudan_it_marketplace/l10n/app_localizations.dart';

ServiceRequest _request({
  ServiceRequestStatus status = ServiceRequestStatus.accepted,
  double? price = 50000,
  ServicePaymentTiming? timing = ServicePaymentTiming.before,
  ServicePaymentStatus payment = ServicePaymentStatus.none,
  String? technicianId,
}) =>
    ServiceRequest(
      id: 'r1',
      customerId: 'cust1',
      customerName: 'Amna',
      companyId: 'c1',
      companyName: 'Nile',
      companyServiceId: 'l',
      serviceId: 's',
      serviceName: 'Cameras',
      details: 'Four cameras',
      address: 'Street',
      contactPhone: '+249912345678',
      status: status,
      createdAt: DateTime(2026, 12),
      agreedPrice: price,
      paymentTiming: timing,
      paymentStatus: payment,
      technicianId: technicianId,
      technicianName: technicianId == null ? '' : 'Ali',
      visit: VisitSlot(date: DateTime(2026, 12, 20), period: VisitPeriod.morning),
    );

Future<void> _pump(WidgetTester tester, Widget child, ServiceRequest request) =>
    tester.pumpWidget(
      ProviderScope(
        overrides: [
          companyPaymentAccountsProvider.overrideWith((ref, id) => Stream.value(const [])),
          companyTechniciansStreamProvider
              .overrideWith((ref, id) => Stream.value(const <Technician>[])),
          serviceRequestStreamProvider
              .overrideWith((ref, id) => Stream.value(request)),
          techChatProvider.overrideWith((ref, id) => Stream.value(null)),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: child,
        ),
      ),
    );

Widget _page(Widget child) =>
    Scaffold(body: SingleChildScrollView(child: child));

void main() {
  test('the receipt is sent when the agreement says so', () {
    expect(_request().canPay, isTrue);
    expect(_request(status: ServiceRequestStatus.completed).canPay, isFalse);
    expect(_request(timing: ServicePaymentTiming.after).canPay, isFalse);
    expect(
      _request(
        timing: ServicePaymentTiming.after,
        status: ServiceRequestStatus.completed,
      ).canPay,
      isTrue,
    );
    expect(_request(payment: ServicePaymentStatus.submitted).canPay, isFalse);
    expect(_request(payment: ServicePaymentStatus.rejected).canPay, isTrue);
    expect(_request(price: null).canPay, isFalse);
    expect(_request(price: null, timing: null).waitsForPayment, isFalse);
    expect(_request().waitsForPayment, isTrue);
  });

  test('a price is read as it is typed here', () {
    expect(parseServicePrice('٥٠٬٠٠٠'), 50000);
    expect(parseServicePrice('50,000.5'), 50000.5);
    expect(parseServicePrice('0'), isNull);
    expect(parseServicePrice('abc'), isNull);
  });

  test('a technician\'s notice has the id the rules require', () {
    final notice = NotificationEvents.forServiceTechnician(
      _request(),
      NotificationTypes.technicianAssigned,
      technicianId: 't1',
    );
    expect(notice.id, 'r1_technician_assigned_t1');
    expect(notice.recipientId, 't1');
    expect(notice.type, 'technician_assigned');
    expect(serviceTechChatId('r1', 't1'), 'svc__r1__t1');
  });

  testWidgets('the customer sees the agreement and the payment', (tester) async {
    final request = _request(technicianId: 't1');
    await _pump(tester, _page(CustomerServiceWork(request: request)), request);
    await tester.pump();
    expect(find.byKey(const ValueKey('service-agreement')), findsOneWidget);
    expect(find.byKey(const ValueKey('service-payment')), findsOneWidget);
    expect(find.byKey(const ValueKey('tech-chat-open')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the company records the agreement and confirms the receipt', (tester) async {
    final request = _request(payment: ServicePaymentStatus.submitted);
    await _pump(tester, _page(CompanyServiceWork(request: request)), request);
    await tester.pump();
    expect(find.byKey(const ValueKey('service-agreement-form')), findsOneWidget);
    expect(find.byKey(const ValueKey('service-payment-confirm')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the technician waits for the payment, then starts', (tester) async {
    for (final paid in [false, true]) {
      final request = _request(
        technicianId: 't1',
        payment: paid ? ServicePaymentStatus.confirmed : ServicePaymentStatus.none,
      );
      await _pump(
        tester,
        TechnicianServiceScreen(key: ValueKey(paid), requestId: paid ? 'r2' : 'r1'),
        request,
      );
      await tester.pumpAndSettle();
      final button = find.byKey(const ValueKey('service-start'));
      expect(button, findsOneWidget);
      final l10n = AppLocalizations.of(tester.element(button));
      expect(find.text(l10n.swTechWait), paid ? findsNothing : findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }
  });
}
