import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:platter_admin/l10n/app_strings.dart';
import 'package:platter_admin/main.dart';
import 'package:platter_admin/models/models.dart';
import 'package:platter_admin/screens/account/account_screen.dart';
import 'package:platter_admin/screens/metrics/metrics_screen.dart';
import 'package:platter_admin/state/session.dart';
import 'package:shared_preferences/shared_preferences.dart';

http.Response _json(Object body, [int status = 200]) => http.Response.bytes(
      utf8.encode(jsonEncode(body)),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

void main() {
  setUpAll(() => platterBrandFonts = false);

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'auth.token': 'jwt',
      'auth.expiresAt': DateTime.now().add(const Duration(hours: 1)).toIso8601String(),
      'auth.user': jsonEncode({'id': 'u1', 'name': 'Rosa Perez', 'email': 'rosa@example.pe'}),
      'auth.restaurant': jsonEncode({
        'id': 'r1',
        'name': 'La Picantería',
        'address': 'Av. Larco 123',
        'tableCount': 4,
        'dishCount': 8,
        'plan': {
          'code': 'EMPRENDEDOR',
          'name': 'Emprendedor',
          'priceSoles': 0,
          'maxTables': 10,
          'maxDishes': 15,
          'aiAnalysis': false,
        },
      }),
    });
  });

  group('Billing models', () {
    test('parses BillingInfo with payment method and transactions', () {
      final info = BillingInfo.fromJson({
        'planCode': 'CRECIMIENTO',
        'planName': 'Crecimiento',
        'monthlyPricePen': 79,
        'paymentMethod': {
          'brand': 'VISA',
          'last4': '4242',
          'holderName': 'Rosa Perez',
          'expMonth': 12,
          'expYear': 2028,
        },
        'transactions': [
          {
            'id': 'tx-1',
            'planCode': 'CRECIMIENTO',
            'amountPen': 79,
            'currency': 'PEN',
            'status': 'PAID',
            'cardBrand': 'VISA',
            'cardLast4': '4242',
            'createdAt': '2026-10-01T12:00:00Z',
          },
        ],
      });
      expect(info.planCode, 'CRECIMIENTO');
      expect(info.monthlyPricePen, 79.0);
      expect(info.paymentMethod?.maskedNumber, 'VISA •••• 4242');
      expect(info.paymentMethod?.expiryFormatted, '12/28');
      expect(info.transactions, hasLength(1));
      expect(info.transactions.first.status, 'PAID');
    });

    test('detectCardBrand identifies Visa, Mastercard, Amex', () {
      expect(PaymentMethodInput.detectBrand('4242 4242 4242 4242'), 'VISA');
      expect(PaymentMethodInput.detectBrand('5500000000000004'), 'MASTERCARD');
      expect(PaymentMethodInput.detectBrand('378282246310005'), 'AMEX');
      expect(PaymentMethodInput.detectBrand('6011000000000004'), 'CARD');
    });
  });

  group('AccountScreen (US20 + legal links + i18n)', () {
    testWidgets('renders billing state, payment method, history, legal links, and updates card', (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      Map<String, dynamic>? savedCardPayload;
      final session = Session(
        baseUrl: 'http://api.test/api/v1',
        httpClient: MockClient((req) async {
          final key = '${req.method} ${req.url.path.replaceFirst('/api/v1', '')}';
          return switch (key) {
            'GET /restaurant' => _json({
                'id': 'r1',
                'name': 'La Picantería',
                'address': 'Av. Larco 123',
                'tableCount': 4,
                'dishCount': 8,
                'plan': {
                  'code': 'CRECIMIENTO',
                  'name': 'Crecimiento',
                  'priceSoles': 79,
                  'maxTables': 30,
                  'maxDishes': 50,
                  'aiAnalysis': true,
                },
              }),
            'GET /plans' => _json([
                {
                  'code': 'EMPRENDEDOR',
                  'name': 'Emprendedor',
                  'priceSoles': 0,
                  'maxTables': 10,
                  'maxDishes': 15,
                  'aiAnalysis': false,
                },
                {
                  'code': 'CRECIMIENTO',
                  'name': 'Crecimiento',
                  'priceSoles': 79,
                  'maxTables': 30,
                  'maxDishes': 50,
                  'aiAnalysis': true,
                },
              ]),
            'GET /restaurant/billing' => _json({
                'planCode': 'CRECIMIENTO',
                'planName': 'Crecimiento',
                'monthlyPricePen': 79,
                'paymentMethod': {
                  'brand': 'VISA',
                  'last4': '4242',
                  'holderName': 'Rosa Perez',
                  'expMonth': 12,
                  'expYear': 2028,
                },
                'transactions': [
                  {
                    'id': 'tx-1',
                    'planCode': 'CRECIMIENTO',
                    'amountPen': 79,
                    'currency': 'PEN',
                    'status': 'PAID',
                    'cardBrand': 'VISA',
                    'cardLast4': '4242',
                    'createdAt': '2026-10-01T12:00:00Z',
                  },
                ],
              }),
            'PUT /restaurant/billing/payment-method' => () {
                savedCardPayload = jsonDecode(req.body) as Map<String, dynamic>;
                return _json({
                  'planCode': 'CRECIMIENTO',
                  'planName': 'Crecimiento',
                  'monthlyPricePen': 79,
                  'paymentMethod': {
                    'brand': savedCardPayload!['brand'],
                    'last4': (savedCardPayload!['cardNumber'] as String).substring(12),
                    'holderName': savedCardPayload!['holderName'],
                    'expMonth': savedCardPayload!['expMonth'],
                    'expYear': savedCardPayload!['expYear'],
                  },
                  'transactions': [],
                });
              }(),
            _ => _json({'code': 'NOT_FOUND', 'message': 'not found'}, 404),
          };
        }),
      );
      final localeController = LocaleController();
      await session.load();

      await tester.pumpWidget(
        LocaleScope(
          controller: localeController,
          child: ValueListenableBuilder<Locale>(
            valueListenable: localeController,
            builder: (context, locale, _) => SessionScope(
              session: session,
              child: MaterialApp(
                theme: buildTheme(Brightness.light),
                locale: locale,
                supportedLocales: LocaleController.supportedLocales,
                localizationsDelegates: const [
                  AppStrings.delegate,
                  ...GlobalMaterialLocalizations.delegates,
                ],
                home: const AccountScreen(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Payment method'), findsOneWidget);
      expect(find.text('VISA •••• 4242'), findsOneWidget);
      expect(find.text('Billing history'), findsOneWidget);
      expect(find.text('Paid'), findsOneWidget);
      expect(find.byKey(const Key('legal-terms')), findsOneWidget);
      expect(find.byKey(const Key('legal-privacy')), findsOneWidget);
      expect(find.textContaining('En esta versión no se realiza ningún cobro'), findsNothing);

      // Open Update Card dialog, submit new Mastercard
      await tester.tap(find.byKey(const Key('billing-edit-card-btn')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('card-holder-field')), 'Ana Torres');
      await tester.enterText(find.byKey(const Key('card-number-field')), '5500000000001111');
      await tester.enterText(find.byKey(const Key('card-expiry-field')), '11/29');
      await tester.tap(find.byKey(const Key('card-submit-btn')));
      await tester.pumpAndSettle();

      expect(savedCardPayload, isNotNull);
      expect(savedCardPayload!['holderName'], 'Ana Torres');
      expect(savedCardPayload!['brand'], 'MASTERCARD');
      expect(savedCardPayload!['expMonth'], 11);
      expect(savedCardPayload!['expYear'], 2029);
      expect(find.text('MASTERCARD •••• 1111'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      session.dispose();
      localeController.dispose();
    });
  });

  group('MetricsScreen (T19.3 Export CSV)', () {
    testWidgets('renders Export CSV button and calls GET /analytics/export.csv', (tester) async {
      var csvCalled = false;
      final session = Session(
        baseUrl: 'http://api.test/api/v1',
        httpClient: MockClient((req) async {
          final key = '${req.method} ${req.url.path.replaceFirst('/api/v1', '')}';
          if (key == 'GET /analytics/export.csv') {
            csvCalled = true;
            return http.Response('date,qr_scans,dish_views\n2026-10-01,10,25\n', 200,
                headers: {'content-type': 'text/csv'});
          }
          return switch (key) {
            'GET /restaurant' => _json({'id': 'r1', 'name': 'La Picantería', 'tableCount': 2, 'dishCount': 2}),
            'GET /analytics/summary' => _json({
                'days': 7,
                'qrScans': 12,
                'dishViews': 30,
                'arLaunches': 9,
                'avgArSeconds': 35,
                'topDishes': [],
                'topTables': [],
              }),
            'GET /dishes' => _json([]),
            _ => _json({'code': 'NOT_FOUND', 'message': 'no'}, 404),
          };
        }),
      );
      await session.load();

      await tester.pumpWidget(
        SessionScope(
          session: session,
          child: MaterialApp(
            theme: buildTheme(Brightness.light),
            locale: LocaleController.enUS,
            supportedLocales: LocaleController.supportedLocales,
            localizationsDelegates: const [
              AppStrings.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            home: const MetricsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('metrics-export-csv')), findsOneWidget);
      expect(find.text('Export CSV'), findsOneWidget);

      await tester.tap(find.byKey(const Key('metrics-export-csv')));
      await tester.pumpAndSettle();

      expect(csvCalled, isTrue);
      expect(find.text('CSV copied to clipboard.'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      session.dispose();
    });
  });
}
