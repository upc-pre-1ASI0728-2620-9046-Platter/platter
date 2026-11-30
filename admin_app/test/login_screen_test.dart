import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:platter_admin/l10n/app_strings.dart';
import 'package:platter_admin/main.dart';
import 'package:platter_admin/state/session.dart';
import 'package:platter_admin/widgets/brand.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // Sin red en las pruebas: fuentes del sistema en lugar de Google Fonts.
  setUpAll(() => platterBrandFonts = false);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<(Session, LocaleController)> pumpApp(WidgetTester tester) async {
    final session = Session(
      baseUrl: 'http://api.test/api/v1',
      httpClient: MockClient((_) async => http.Response('', 500)),
    );
    final localeController = LocaleController();
    await session.load();
    await tester.pumpWidget(PlatterAdminApp(session: session, localeController: localeController));
    await tester.pumpAndSettle();
    return (session, localeController);
  }

  testWidgets('defaults to en_US, shows login and legal links, and switches to es_419', (tester) async {
    final (session, localeController) = await pumpApp(tester);
    expect(session.isAuthenticated, isFalse);
    expect(localeController.value, LocaleController.enUS);
    expect(find.byType(PlatterLogo), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('New to Platter? Register your restaurant'), findsOneWidget);
    expect(find.byKey(const Key('legal-terms')), findsOneWidget);
    expect(find.byKey(const Key('legal-privacy')), findsOneWidget);
    expect(find.text('Terms of Service'), findsOneWidget);
    expect(find.text('Privacy Policy'), findsOneWidget);

    await tester.tap(find.byKey(const Key('lang-es')));
    await tester.pumpAndSettle();

    expect(localeController.value, LocaleController.es419);
    expect(find.text('Iniciar sesión'), findsOneWidget);
    expect(find.text('¿Nuevo en Platter? Registra tu restaurante'), findsOneWidget);
    expect(find.text('Términos de servicio'), findsOneWidget);
    expect(find.text('Política de privacidad'), findsOneWidget);

    await tester.tap(find.byKey(const Key('lang-en')));
    await tester.pumpAndSettle();
    expect(localeController.value, LocaleController.enUS);
    expect(find.text('Sign in'), findsOneWidget);
  });

  testWidgets('validates empty fields and invalid email in default en_US locale', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Sign in'));
    await tester.pump();
    expect(find.text('Enter your email'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('login-email')), 'not-an-email');
    await tester.tap(find.text('Sign in'));
    await tester.pump();
    expect(find.text('Invalid email address'), findsOneWidget);
  });

  testWidgets('connection error shows friendly localized message', (tester) async {
    final session = Session(
      baseUrl: 'http://api.test/api/v1',
      httpClient: MockClient((_) async => throw http.ClientException('no network')),
    );
    await session.load();
    await tester.pumpWidget(PlatterAdminApp(session: session));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('login-email')), 'rosa@example.pe');
    await tester.enterText(find.byKey(const Key('login-password')), 'secreta123');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Could not connect to the server. Check your connection.'), findsOneWidget);
  });
}
