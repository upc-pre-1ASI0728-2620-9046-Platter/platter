import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Reactive locale controller defaulting to `en_US` and supporting `es_419`.
class LocaleController extends ValueNotifier<Locale> {
  LocaleController([super.initial = enUS]);

  static const Locale enUS = Locale('en', 'US');
  static const Locale es419 = Locale('es', '419');
  static const List<Locale> supportedLocales = [enUS, es419];

  static const _prefsKey = 'app.locale';

  bool get isSpanish => value.languageCode == 'es';

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_prefsKey);
      if (saved == 'es_419' || saved == 'es') {
        value = es419;
      } else if (saved == 'en_US' || saved == 'en') {
        value = enUS;
      }
    } catch (_) {
      // Keep default en_US if SharedPreferences is unavailable.
    }
  }

  void setLocale(Locale locale) {
    final normalized = locale.languageCode == 'es' ? es419 : enUS;
    if (value == normalized) return;
    value = normalized;
    SharedPreferences.getInstance()
        .then((p) => p.setString(_prefsKey, normalized.languageCode == 'es' ? 'es_419' : 'en_US'))
        .ignore();
  }
}

/// Exposes [LocaleController] to the widget tree.
class LocaleScope extends InheritedNotifier<LocaleController> {
  const LocaleScope({
    super.key,
    required LocaleController controller,
    required super.child,
  }) : super(notifier: controller);

  static LocaleController? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LocaleScope>()?.notifier;

  static LocaleController? maybeRead(BuildContext context) =>
      context.getInheritedWidgetOfExactType<LocaleScope>()?.notifier;
}

/// Localized strings for Platter Admin (`en_US` default, `es_419`).
class AppStrings {
  const AppStrings(this.locale);

  final Locale locale;

  bool get isEs => locale.languageCode == 'es';

  static const LocalizationsDelegate<AppStrings> delegate = _AppStringsDelegate();

  static AppStrings of(BuildContext context) {
    final fromLocalizations = Localizations.of<AppStrings>(context, AppStrings);
    if (fromLocalizations != null) return fromLocalizations;
    final scoped = LocaleScope.maybeOf(context)?.value;
    if (scoped != null) return AppStrings(scoped);
    return const AppStrings(LocaleController.enUS);
  }

  String _t(String en, String es) => isEs ? es : en;

  // ---- Common ----
  String get retry => _t('Retry', 'Reintentar');
  String get cancel => _t('Cancel', 'Cancelar');
  String get confirm => _t('Confirm', 'Aceptar');
  String get save => _t('Save', 'Guardar');
  String get refresh => _t('Refresh', 'Actualizar');
  String get back => _t('Back', 'Volver');
  String get or => _t('or', 'o');
  String get sessionExpired => _t('Your session expired. Please sign in again.', 'Tu sesión expiró. Vuelve a iniciar sesión.');
  String get openLinkError => _t('Could not open the link.', 'No se pudo abrir el enlace.');
  String get language => _t('Language', 'Idioma');

  // ---- Legal ----
  String get termsOfService => _t('Terms of Service', 'Términos de servicio');
  String get privacyPolicy => _t('Privacy Policy', 'Política de privacidad');

  // ---- Auth / Brand Panel ----
  String get brandHeadline => _t(
        'Your menu,\non your guests\'\ntables.',
        'Tu carta,\nsobre la mesa de\ntus clientes.',
      );
  String get brandBody => _t(
        'Publish dishes from a photo and let diners view them in life-size 3D by scanning their table QR code.',
        'Publica tus platos con una foto y deja que tus comensales los vean en 3D, a tamaño real, escaneando el QR de su mesa.',
      );
  String get brandFeatureAiTitle => _t('AI Dish Cards', 'Fichas con IA');
  String get brandFeatureAiBody => _t(
        'Ingredients, allergens, and description from a single photo.',
        'Ingredientes, alérgenos y descripción desde una foto.',
      );
  String get brandFeatureArTitle => _t('Augmented Reality', 'Realidad Aumentada');
  String get brandFeatureArBody => _t(
        'No app downloads or sign-ups for your guests.',
        'Sin apps ni registro para tus clientes.',
      );
  String get brandFeatureMetricsTitle => _t('Real Metrics', 'Métricas reales');
  String get brandFeatureMetricsBody => _t(
        'See which dishes guests view and order most.',
        'Descubre qué platos miran y piden más.',
      );
  String get brandFooter => _t('Built in Lima for restaurants', 'Hecho en Lima para restaurantes del Perú');

  // ---- Login / Register ----
  String get loginTitle => _t('Welcome back', 'Bienvenido de vuelta');
  String get loginSubtitle => _t('Manage your Augmented Reality menu.', 'Gestiona tu carta en Realidad Aumentada.');
  String get emailLabel => _t('Email address', 'Correo electrónico');
  String get emailRequired => _t('Enter your email', 'Ingresa tu correo');
  String get emailInvalid => _t('Invalid email address', 'Correo no válido');
  String get passwordLabel => _t('Password', 'Contraseña');
  String get passwordRequired => _t('Enter your password', 'Ingresa tu contraseña');
  String get showPassword => _t('Show', 'Mostrar');
  String get hidePassword => _t('Hide', 'Ocultar');
  String get signIn => _t('Sign in', 'Iniciar sesión');
  String get enterWithDemo => _t('Sign in with demo account', 'Entrar con la cuenta demo');
  String get newToPlatter => _t('New to Platter? Register your restaurant', '¿Nuevo en Platter? Registra tu restaurante');

  String get registerTitle => _t('Register your restaurant', 'Registra tu restaurante');
  String get registerSubtitle => _t('Create your account and publish your menu in minutes.', 'Crea tu cuenta y publica tu carta en minutos.');
  String get ownerNameLabel => _t('Your name', 'Tu nombre');
  String get ownerNameRequired => _t('Enter your name', 'Ingresa tu nombre');
  String get passwordMinHelper => _t('Minimum 8 characters', 'Mínimo 8 caracteres');
  String get restaurantNameLabel => _t('Restaurant name', 'Nombre del restaurante');
  String get restaurantNameRequired => _t('Enter the restaurant name', 'Ingresa el nombre del restaurante');
  String get addressOptionalLabel => _t('Address (optional)', 'Dirección (opcional)');
  String get createAccount => _t('Create account', 'Crear cuenta');

  // ---- Navigation / Home ----
  String get sidebarSubtitle => _t('RESTAURANT PANEL', 'PANEL DEL RESTAURANTE');
  String get tabHome => _t('Home', 'Inicio');
  String get tabMenu => _t('Menu', 'Carta');
  String get tabTables => _t('Tables', 'Mesas');
  String get tabMetrics => _t('Metrics', 'Métricas');
  String get tabAccount => _t('Account', 'Cuenta');
  String get signOut => _t('Sign out', 'Cerrar sesión');
  String get signOutConfirm => _t('Do you want to sign out on this device?', '¿Quieres cerrar tu sesión en este dispositivo?');
  String planPrefix(String name) => _t('$name Plan', 'Plan $name');

  // ---- Dashboard ----
  String greeting(int hour) {
    if (hour < 12) return _t('Good morning', 'Buenos días');
    if (hour < 19) return _t('Good afternoon', 'Buenas tardes');
    return _t('Good evening', 'Buenas noches');
  }

  String get liveMenuPill => _t('LIVE MENU', 'CARTA EN VIVO');
  String get yourRestaurant => _t('Your restaurant', 'Tu restaurante');
  String get publishFirstDish => _t(
        'Publish your first dish so guests can view it on their table.',
        'Publica tu primer plato para que tus clientes lo vean en su mesa.',
      );
  String publishedDishesCount(int n) => isEs
      ? '$n plato${n == 1 ? '' : 's'} visibles en Realidad Aumentada'
      : '$n dish${n == 1 ? '' : 'es'} live in Augmented Reality';
  String get viewMyMenu => _t('View my menu', 'Ver mi carta');
  String get newDish => _t('New dish', 'Nuevo plato');
  String get qrScans => _t('QR scans', 'Escaneos de QR');
  String get last7Days => _t('Last 7 days', 'Últimos 7 días');
  String get dishViews => _t('Dish views', 'Platos vistos');
  String get cardsOpened => _t('Cards opened', 'Fichas abiertas');
  String get arViews => _t('AR views', 'Vistas en AR');
  String get dishesOnTable => _t('Dishes on the table', 'Platos sobre la mesa');
  String get arRate => _t('AR rate', 'Tasa de AR');
  String get per100Views => _t('Per 100 views', 'De cada 100 vistas');
  String get topDishes => _t('Top dishes', 'Platos estrella');
  String get viewMetrics => _t('View metrics', 'Ver métricas');
  String get topDishesEmpty => _t(
        'Once guests scan your QR codes, your most viewed dishes will appear here.',
        'Cuando tus clientes escaneen el QR, aquí verás los platos que más miran.',
      );
  String viewsAndAr(int views, int ar) => isEs ? '$views vistas · $ar AR' : '$views views · $ar AR';
  String get quickActions => _t('Quick actions', 'Accesos rápidos');
  String get photoPlusAi => _t('Photo + AI', 'Foto + IA');
  String get tablesAndQr => _t('Tables & QR', 'Mesas y QR');
  String get printYourCodes => _t('Print your codes', 'Imprime tus códigos');
  String get editMenu => _t('Edit menu', 'Editar carta');
  String get pricesAndSoldOut => _t('Prices & availability', 'Precios y agotados');
  String get myPlan => _t('My plan', 'Mi plan');
  String get usageAndLimits => _t('Usage & billing', 'Uso y facturación');
  String get yourMenu => _t('Your menu', 'Tu carta');
  String get manage => _t('Manage', 'Gestionar');
  String get published => _t('Published', 'Publicados');
  String get drafts => _t('Drafts', 'Borradores');
  String get soldOutToday => _t('Sold out today', 'Agotados hoy');
  String dishesOfPlan(int count, int max) =>
      isEs ? '$count de $max platos de tu plan' : '$count of $max dishes in your plan';
  String get viewQr => _t('View QR', 'Ver QR');
  String activeTablesOf(int active, int total) =>
      isEs ? '$active de $total mesas activas' : '$active of $total active tables';
  String get noScansThisWeek => _t('No scans yet this week.', 'Aún no hay escaneos esta semana.');
  String mostActiveTable(String label, int scans) =>
      isEs ? 'La más activa: $label ($scans escaneos)' : 'Most active: $label ($scans scans)';
  String avgArTime(String formatted) =>
      isEs ? 'Tiempo medio en AR: $formatted' : 'Avg. AR time: $formatted';

  // ---- Dishes ----
  String get noCategory => _t('Uncategorized', 'Sin categoría');
  String get noDishesYet => _t('You have no dishes yet', 'Aún no tienes platos');
  String menuSubtitle(int total, int pub, int soldOut) => isEs
      ? '$total platos · $pub publicados · $soldOut agotados hoy'
      : '$total dishes · $pub published · $soldOut sold out today';
  String get emptyMenuTitle => _t('Your menu is empty', 'Tu carta está vacía');
  String get emptyMenuMessage => _t(
        'Take a photo of your first dish and AI will help fill out the card.',
        'Toma una foto de tu primer plato y la IA te ayudará a completar la ficha.',
      );
  String get searchDishesHint => _t('Search dish or category', 'Buscar plato o categoría');
  String get allCategories => _t('All', 'Todas');
  String get noMatchingDishes => _t('No matching dishes', 'No hay platos que coincidan');
  String get statusPublished => _t('Published', 'Publicado');
  String get statusDraft => _t('Draft', 'Borrador');
  String get with3dModel => _t('Includes 3D model', 'Con modelo 3D');
  String get soldOutBadge => _t('Sold out today', 'Agotado por hoy');
  String get available => _t('Available', 'Disponible');
  String get soldOut => _t('Sold out', 'Agotado');
  String dishAvailableSnack(String name, bool avail) => avail
      ? (isEs ? '$name está disponible' : '$name is now available')
      : (isEs ? '$name: agotado por hoy' : '$name: marked sold out');

  // ---- Tables ----
  String get tablesSubtitle => _t(
        'Each table has its own QR code. Tap to view; long-press to select multiple.',
        'Cada mesa tiene su propio código. Toca una para verlo; mantén presionado para elegir varias.',
      );
  String get noTablesTitle => _t('You have no tables yet', 'Aún no tienes mesas');
  String get noTablesMessage => _t(
        'Create your tables to generate a QR code for each one. Guests scan it to browse the AR menu.',
        'Crea tus mesas para generar un código QR por cada una. Tus comensales lo escanean para ver la carta en realidad aumentada.',
      );
  String get generateTables => _t('Generate tables', 'Generar mesas');
  String get generateTablesSub => _t('Create a range, e.g. Table 1 to Table 20', 'Crea un rango, p. ej. Mesa 1 a Mesa 20');
  String get addTable => _t('Add table', 'Agregar mesa');
  String get addTableSub => _t('With a custom label, e.g. Patio 01', 'Con una etiqueta libre, p. ej. Terraza 01');
  String get addTablesFab => _t('Add tables', 'Agregar mesas');
  String get addSingleTable => _t('Add one table', 'Agregar una mesa');
  String get cancelSelection => _t('Cancel selection', 'Cancelar selección');
  String selectedCount(int n) => isEs ? '$n seleccionada${n == 1 ? '' : 's'}' : '$n selected';
  String get selectAll => _t('Select all', 'Seleccionar todas');
  String tablesOfMax(int? max) => max != null ? _t('tables of $max', 'mesas de $max') : _t('tables', 'mesas');
  String get activePlural => _t('active', 'activas');
  String get yourPlanLower => _t('your plan', 'tu plan');
  String get printAllQrs => _t('Print all QRs', 'Imprimir todos los QR');
  String get tableActive => _t('Active', 'Activa');
  String get tableInactive => _t('Inactive', 'Inactiva');
  String get tableInactiveWarning => _t('This table is inactive.', 'Esta mesa está inactiva.');
  String get copyLink => _t('Copy link', 'Copiar enlace');
  String get linkCopied => _t('Link copied', 'Enlace copiado');
  String get openMenu => _t('Open menu', 'Abrir carta');
  String get downloadPdf => _t('Download PDF', 'Descargar PDF');
  String get labelField => _t('Label', 'Etiqueta');
  String get labelHint => _t('Patio 01', 'Terraza 01');
  String get enterLabel => _t('Enter a label', 'Ingresa una etiqueta');
  String get add => _t('Add', 'Agregar');
  String get prefix => _t('Prefix', 'Prefijo');
  String get enterPrefix => _t('Enter a prefix', 'Ingresa un prefijo');
  String get fromField => _t('From', 'Desde');
  String get toField => _t('To', 'Hasta');
  String get generate => _t('Generate', 'Generar');
  String get numberMin1 => _t('Number ≥ 1', 'Número ≥ 1');
  String get mustBeGeFrom => _t('Must be ≥ from', 'Debe ser ≥ desde');
  String get max200AtOnce => _t('Max 200 at once', 'Máx. 200 a la vez');
  String batchPreview(String prefix, String from, String to) => isEs
      ? 'Se crearán: $prefix $from … $prefix $to\nLas etiquetas que ya existan se omitirán.'
      : 'Will create: $prefix $from … $prefix $to\nExisting labels will be skipped.';

  // ---- Metrics ----
  String get metricsSubtitle => _t(
        'How guests interact with your menu. Anonymous data, no sign-up required.',
        'Cómo usan tus clientes la carta. Datos anónimos, sin registro.',
      );
  String get exportCsv => _t('Export CSV', 'Exportar CSV');
  String get exportingCsv => _t('Exporting…', 'Exportando…');
  String get csvDownloaded => _t('CSV exported successfully.', 'CSV exportado correctamente.');
  String get csvCopied => _t('CSV copied to clipboard.', 'CSV copiado al portapapeles.');
  String get days7 => _t('7 days', '7 días');
  String get days30 => _t('30 days', '30 días');
  String get qrScanned => _t('QR scans', 'QR escaneados');
  String get menuVisits => _t('Menu visits', 'Visitas a la carta');
  String get dishViewsLabel => _t('Dish views', 'Vistas de plato');
  String perVisit(String n) => isEs ? '$n por visita' : '$n per visit';
  String get arLaunches => _t('AR launches', 'Lanzamientos AR');
  String get timeInAr => _t('Time in AR', 'Tiempo en AR');
  String get avgPerSession => _t('Average per session', 'Promedio por sesión');
  String get inAr => _t('in AR', 'en AR');
  String get arRateTitle => _t('Augmented Reality Rate', 'Tasa de Realidad Aumentada');
  String get noDishViewsPeriod => _t('No dish views in this period yet.', 'Aún no hay vistas de platos en este periodo.');
  String arRateDetail(int outOf10) => isEs
      ? 'De cada 10 clientes que abren un plato, $outOf10 lo ven sobre su mesa.'
      : 'Out of every 10 guests who open a dish, $outOf10 view it on their table.';
  String get mostViewedDishes => _t('Most viewed dishes', 'Platos más vistos');
  String get topTables => _t('Tables with most scans', 'Mesas con más escaneos');
  String get noQrScansPeriod => _t('No QR scans in this period yet.', 'Aún no hay escaneos de QR en este periodo.');

  // ---- Account & Billing (US20) ----
  String get accountSubtitle => _t(
        'Restaurant profile, subscription, payment method, and session.',
        'Datos de tu restaurante, suscripción, método de pago y sesión.',
      );
  String get restaurantSection => _t('Restaurant', 'Restaurante');
  String get nameLabel => _t('Name', 'Nombre');
  String get enterName => _t('Enter the name', 'Ingresa el nombre');
  String get addressLabel => _t('Address', 'Dirección');
  String get saving => _t('Saving…', 'Guardando…');
  String get saveChanges => _t('Save changes', 'Guardar cambios');
  String get restaurantSaved => _t('Restaurant details saved.', 'Datos del restaurante guardados.');
  String get perMonth => _t('/ mo', '/ mes');
  String get tablesLabel => _t('Tables', 'Mesas');
  String get dishesLabel => _t('Dishes', 'Platos');
  String usageUnlimited(int used) => isEs ? '$used · ilimitado' : '$used · unlimited';
  String usageOf(int used, int limit) => isEs ? '$used de $limit' : '$used of $limit';
  String get availablePlans => _t('Available plans', 'Planes disponibles');
  String get yourPlanBadge => _t('Your plan', 'Tu plan');
  String get currentPlan => _t('Current plan', 'Plan actual');
  String switchToPlan(String name) => isEs ? 'Cambiar a $name' : 'Switch to $name';
  String upToTables(int? n) => n != null
      ? (isEs ? 'Hasta $n mesas' : 'Up to $n tables')
      : (isEs ? 'Mesas ilimitadas' : 'Unlimited tables');
  String upToDishes(int? n) => n != null
      ? (isEs ? 'Hasta $n platos' : 'Up to $n dishes')
      : (isEs ? 'Platos ilimitados' : 'Unlimited dishes');
  String get arMenuFeature => _t('Augmented Reality Menu', 'Carta en Realidad Aumentada');
  String planChangedSnack(String name) => isEs ? 'Ahora tienes el plan $name' : 'Switched to $name plan';

  // Payment method & billing history
  String get paymentMethodTitle => _t('Payment method', 'Método de pago');
  String get noPaymentMethod => _t('No payment method on file.', 'No hay ningún método de pago registrado.');
  String get addPaymentMethod => _t('Add payment method', 'Agregar método de pago');
  String get updatePaymentMethod => _t('Update card', 'Actualizar tarjeta');
  String get paymentMethodSaved => _t('Payment method saved.', 'Método de pago guardado.');
  String get cardHolderLabel => _t('Cardholder name', 'Nombre del titular');
  String get cardHolderRequired => _t('Enter the cardholder name', 'Ingresa el nombre del titular');
  String get cardNumberLabel => _t('Card number', 'Número de tarjeta');
  String get cardNumberInvalid => _t('Enter a valid 13–19 digit card number', 'Ingresa un número de tarjeta válido (13–19 dígitos)');
  String get cardExpiryLabel => _t('Expiry (MM/YY)', 'Vencimiento (MM/AA)');
  String get cardExpiryInvalid => _t('Use MM/YY with a valid future date', 'Usa MM/AA con una fecha vigente');
  String expiresLabel(String exp) => isEs ? 'Vence $exp' : 'Expires $exp';
  String get saveCard => _t('Save card', 'Guardar tarjeta');
  String confirmPlanSwitchTitle(String name) => isEs ? 'Cambiar al plan $name' : 'Switch to $name plan';
  String confirmFreePlanBody(String name, String price) => isEs
      ? 'Tu suscripción cambiará a $name ($price al mes).'
      : 'Your subscription will switch to $name ($price/month).';
  String confirmPaidPlanBody(String name, String price, String maskedCard) => isEs
      ? 'Se cobrará $price al mes por el plan $name usando $maskedCard.'
      : 'You will be billed $price/month for the $name plan using $maskedCard.';
  String confirmPaidPlanNewCardBody(String name, String price) => isEs
      ? 'Ingresa los datos de tu tarjeta para activar el plan $name ($price al mes).'
      : 'Enter your card details to activate the $name plan ($price/month).';
  String get confirmAndPay => _t('Confirm & subscribe', 'Confirmar y suscribirme');
  String get switchPlan => _t('Switch plan', 'Cambiar plan');
  String get billingHistoryTitle => _t('Billing history', 'Historial de pagos');
  String get noTransactions => _t('No payments recorded yet.', 'Aún no hay pagos registrados.');
  String get statusPaid => _t('Paid', 'Pagado');
  String get statusPending => _t('Pending', 'Pendiente');
  String get statusFailed => _t('Failed', 'Fallido');
}

class _AppStringsDelegate extends LocalizationsDelegate<AppStrings> {
  const _AppStringsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'en' || locale.languageCode == 'es';

  @override
  Future<AppStrings> load(Locale locale) => SynchronousFuture(AppStrings(locale));

  @override
  bool shouldReload(_AppStringsDelegate old) => false;
}
