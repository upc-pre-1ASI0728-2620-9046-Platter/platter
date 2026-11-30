import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'l10n/app_strings.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home_screen.dart';
import 'state/session.dart';
import 'theme/platter_theme.dart';
import 'widgets/brand.dart';

export 'theme/platter_theme.dart' show buildTheme, platterBrandFonts;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final session = Session()..load();
  final localeController = LocaleController()..load();
  runApp(PlatterAdminApp(session: session, localeController: localeController));
}

class PlatterAdminApp extends StatefulWidget {
  const PlatterAdminApp({
    super.key,
    required this.session,
    this.localeController,
  });

  final Session session;
  final LocaleController? localeController;

  @override
  State<PlatterAdminApp> createState() => _PlatterAdminAppState();
}

class _PlatterAdminAppState extends State<PlatterAdminApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();
  late final LocaleController _localeController;
  late final bool _ownsLocaleController;
  bool _wasAuthenticated = false;

  @override
  void initState() {
    super.initState();
    _ownsLocaleController = widget.localeController == null;
    _localeController = widget.localeController ?? LocaleController();
    widget.session.addListener(_onSessionChanged);
  }

  @override
  void dispose() {
    widget.session.removeListener(_onSessionChanged);
    if (_ownsLocaleController) _localeController.dispose();
    super.dispose();
  }

  void _onSessionChanged() {
    final auth = widget.session.isAuthenticated;
    if (_wasAuthenticated && !auth) {
      _navigatorKey.currentState?.popUntil((r) => r.isFirst);
      if (widget.session.expiredFlag) {
        final strings = AppStrings(_localeController.value);
        _messengerKey.currentState?.showSnackBar(
          SnackBar(content: Text(strings.sessionExpired)),
        );
      }
    }
    _wasAuthenticated = auth;
  }

  @override
  Widget build(BuildContext context) {
    return LocaleScope(
      controller: _localeController,
      child: ValueListenableBuilder<Locale>(
        valueListenable: _localeController,
        builder: (context, locale, _) => SessionScope(
          session: widget.session,
          child: MaterialApp(
            title: 'Platter',
            debugShowCheckedModeBanner: false,
            navigatorKey: _navigatorKey,
            scaffoldMessengerKey: _messengerKey,
            theme: buildTheme(Brightness.light),
            darkTheme: buildTheme(Brightness.dark),
            locale: locale,
            supportedLocales: LocaleController.supportedLocales,
            localizationsDelegates: const [
              AppStrings.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            home: const _AuthGate(),
          ),
        ),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.of(context);
    if (!session.isLoaded) {
      return const Scaffold(body: Center(child: PlatterMark(size: 56)));
    }
    return session.isAuthenticated ? const HomeScreen() : const LoginScreen();
  }
}
