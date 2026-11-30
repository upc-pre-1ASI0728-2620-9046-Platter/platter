import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../api/error_messages.dart';
import '../../config.dart';
import '../../l10n/app_strings.dart';
import '../../models/models.dart';
import '../../state/session.dart';
import '../../theme/platter_theme.dart';
import '../../utils/format.dart';
import '../../widgets/brand.dart';
import '../../widgets/language_switcher.dart';
import '../../widgets/legal_links.dart';
import '../../widgets/state_views.dart';

/// Perfil del restaurante, suscripción, método de pago, historial de pagos y sesión (US20).
class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _address = TextEditingController();
  List<Plan>? _plans;
  String? _plansError;
  BillingInfo? _billing;
  String? _billingError;
  bool _loadingBilling = true;
  bool _savingProfile = false;
  bool _savingCard = false;
  String? _changingPlan;

  @override
  void initState() {
    super.initState();
    _fillProfile(SessionScope.read(context).restaurant);
    _refresh();
  }

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    super.dispose();
  }

  void _fillProfile(Restaurant? r) {
    _name.text = r?.name ?? '';
    _address.text = r?.address ?? '';
  }

  Future<void> _refresh() async {
    final session = SessionScope.read(context);
    setState(() {
      _plansError = null;
      _billingError = null;
      _loadingBilling = true;
    });
    await session.refreshRestaurant();
    if (mounted) _fillProfile(session.restaurant);

    await Future.wait([
      _loadPlans(session),
      _loadBilling(session),
    ]);
  }

  Future<void> _loadPlans(Session session) async {
    try {
      final plans = await session.api.plans();
      if (mounted) setState(() => _plans = plans);
    } catch (e) {
      if (mounted) setState(() => _plansError = friendlyErrorLocalized(context, e));
    }
  }

  Future<void> _loadBilling(Session session) async {
    try {
      final billing = await session.api.billing();
      if (mounted) {
        setState(() {
          _billing = billing;
          _billingError = null;
          _loadingBilling = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _billingError = friendlyErrorLocalized(context, e);
          _loadingBilling = false;
        });
      }
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    final session = SessionScope.read(context);
    setState(() => _savingProfile = true);
    try {
      final r = await session.api.updateRestaurant(
        name: _name.text.trim(),
        address: _address.text.trim().isEmpty ? null : _address.text.trim(),
      );
      session.setRestaurant(r);
      if (mounted) showSnack(context, AppStrings.of(context).restaurantSaved);
    } catch (e) {
      if (mounted) showSnack(context, friendlyErrorLocalized(context, e), error: true);
    } finally {
      if (mounted) setState(() => _savingProfile = false);
    }
  }

  Future<void> _openPaymentMethodDialog() async {
    final s = AppStrings.of(context);
    final existing = _billing?.paymentMethod;
    final input = await showDialog<PaymentMethodInput>(
      context: context,
      builder: (_) => _PaymentMethodDialog(
        title: existing == null ? s.addPaymentMethod : s.updatePaymentMethod,
        submitLabel: s.saveCard,
        initialHolderName: existing?.holderName ?? SessionScope.read(context).user?.name ?? '',
      ),
    );
    if (input == null || !mounted) return;
    final session = SessionScope.read(context);
    setState(() => _savingCard = true);
    try {
      final updated = await session.api.updatePaymentMethod(input);
      if (updated != null && mounted) {
        setState(() => _billing = updated);
      } else {
        await _loadBilling(session);
      }
      if (mounted) showSnack(context, AppStrings.of(context).paymentMethodSaved);
    } catch (e) {
      if (mounted) showSnack(context, friendlyErrorLocalized(context, e), error: true);
    } finally {
      if (mounted) setState(() => _savingCard = false);
    }
  }

  Future<void> _changePlan(Plan plan) async {
    final s = AppStrings.of(context);
    final isPaid = plan.priceSoles > 0;
    final savedCard = _billing?.paymentMethod;
    PaymentMethodInput? newCard;

    if (isPaid && savedCard == null) {
      newCard = await showDialog<PaymentMethodInput>(
        context: context,
        builder: (_) => _PaymentMethodDialog(
          title: s.confirmPlanSwitchTitle(plan.name),
          subtitle: s.confirmPaidPlanNewCardBody(plan.name, formatSoles(plan.priceSoles)),
          submitLabel: s.confirmAndPay,
          initialHolderName: SessionScope.read(context).user?.name ?? '',
        ),
      );
      if (newCard == null || !mounted) return;
    } else {
      final ok = await confirmDialog(
        context,
        title: s.confirmPlanSwitchTitle(plan.name),
        message: isPaid && savedCard != null
            ? s.confirmPaidPlanBody(plan.name, formatSoles(plan.priceSoles), savedCard.maskedNumber)
            : s.confirmFreePlanBody(plan.name, formatSoles(plan.priceSoles)),
        confirmLabel: isPaid ? s.confirmAndPay : s.switchPlan,
      );
      if (!ok || !mounted) return;
    }

    final session = SessionScope.read(context);
    setState(() => _changingPlan = plan.code);
    try {
      final updatedRestaurant = await session.api.changePlan(plan.code, paymentMethod: newCard);
      session.setRestaurant(updatedRestaurant);
      await _loadBilling(session);
      if (mounted) showSnack(context, AppStrings.of(context).planChangedSnack(plan.name));
    } catch (e) {
      if (mounted) showSnack(context, friendlyErrorLocalized(context, e), error: true);
    } finally {
      if (mounted) setState(() => _changingPlan = null);
    }
  }

  Future<void> _logout() async {
    final s = AppStrings.of(context);
    final ok = await confirmDialog(
      context,
      title: s.signOut,
      message: s.signOutConfirm,
      confirmLabel: s.signOut,
    );
    if (ok && mounted) await SessionScope.read(context).logout();
  }

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.of(context);
    final s = AppStrings.of(context);
    final restaurant = session.restaurant;
    final plan = restaurant?.plan;
    final theme = Theme.of(context);
    final user = session.user;
    final currentPlanName = _billing?.planName.isNotEmpty == true ? _billing!.planName : plan?.name;
    final currentMonthlyPrice = _billing?.monthlyPricePen ?? plan?.priceSoles;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              PageHeader(
                title: s.tabAccount,
                subtitle: s.accountSubtitle,
                actions: const [LanguageSwitcher()],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 980),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (user != null)
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Row(
                                children: [
                                  GradientAvatar(name: user.name, size: 56),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(user.name, style: theme.textTheme.titleLarge),
                                        Text(
                                          user.email,
                                          style: theme.textTheme.bodyMedium?.copyWith(
                                            color: theme.colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: _logout,
                                    icon: const Icon(Icons.logout_rounded),
                                    label: Text(s.signOut),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        const SizedBox(height: 16),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  SectionTitle(s.restaurantSection),
                                  TextFormField(
                                    controller: _name,
                                    textCapitalization: TextCapitalization.words,
                                    decoration: InputDecoration(
                                      labelText: s.nameLabel,
                                      prefixIcon: const Icon(Icons.storefront_outlined),
                                    ),
                                    validator: (v) => (v == null || v.trim().isEmpty) ? s.enterName : null,
                                  ),
                                  const SizedBox(height: 12),
                                  TextFormField(
                                    controller: _address,
                                    decoration: InputDecoration(
                                      labelText: s.addressLabel,
                                      prefixIcon: const Icon(Icons.place_outlined),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: FilledButton.icon(
                                      onPressed: _savingProfile ? null : _saveProfile,
                                      icon: const Icon(Icons.check_rounded),
                                      label: Text(_savingProfile ? s.saving : s.saveChanges),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (currentPlanName != null && currentMonthlyPrice != null)
                          Container(
                            padding: const EdgeInsets.all(22),
                            decoration: BoxDecoration(
                              gradient: PlatterColors.brandGradient,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.workspace_premium_rounded, color: Colors.white),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        s.planPrefix(currentPlanName),
                                        style: theme.textTheme.titleLarge?.copyWith(color: Colors.white),
                                      ),
                                    ),
                                    Text(
                                      '${formatSoles(currentMonthlyPrice)} ${s.perMonth}',
                                      style: theme.textTheme.titleSmall?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                if (plan != null && restaurant != null) ...[
                                  const SizedBox(height: 18),
                                  _UsageBar(label: s.tablesLabel, used: restaurant.tableCount, max: plan.maxTables),
                                  const SizedBox(height: 14),
                                  _UsageBar(label: s.dishesLabel, used: restaurant.dishCount, max: plan.maxDishes),
                                ],
                              ],
                            ),
                          ),
                        const SizedBox(height: 16),
                        _PaymentMethodCard(
                          billing: _billing,
                          loading: _loadingBilling,
                          error: _billingError,
                          saving: _savingCard,
                          onRetry: _refresh,
                          onEdit: _openPaymentMethodDialog,
                        ),
                        const SizedBox(height: 24),
                        SectionTitle(s.availablePlans),
                        if (_plansError != null)
                          ErrorBanner(message: _plansError!, onRetry: _refresh)
                        else if (_plans == null)
                          const LinearProgressIndicator()
                        else
                          LayoutBuilder(
                            builder: (context, c) {
                              final cols = c.maxWidth >= 720 ? 3 : 1;
                              final w = (c.maxWidth - 14 * (cols - 1)) / cols;
                              final activeCode = _billing?.planCode.isNotEmpty == true ? _billing!.planCode : plan?.code;
                              return Wrap(
                                spacing: 14,
                                runSpacing: 14,
                                children: [
                                  for (final p in _plans!)
                                    SizedBox(
                                      width: w,
                                      child: _PlanCard(
                                        plan: p,
                                        current: p.code == activeCode,
                                        busy: _changingPlan == p.code,
                                        enabled: _changingPlan == null,
                                        onSelect: () => _changePlan(p),
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),
                        const SizedBox(height: 24),
                        _BillingHistoryCard(
                          transactions: _billing?.transactions ?? const [],
                          loading: _loadingBilling,
                          error: _billingError,
                          onRetry: _refresh,
                        ),
                        const SizedBox(height: 24),
                        const LegalLinks(),
                        const SizedBox(height: 8),
                        Text(
                          'API: ${AppConfig.apiBaseUrl}',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.outline),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaymentMethodCard extends StatelessWidget {
  const _PaymentMethodCard({
    required this.billing,
    required this.loading,
    required this.error,
    required this.saving,
    required this.onRetry,
    required this.onEdit,
  });

  final BillingInfo? billing;
  final bool loading;
  final String? error;
  final bool saving;
  final VoidCallback onRetry;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final pm = billing?.paymentMethod;
    return Card(
      key: const Key('billing-payment-method-card'),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionTitle(
              s.paymentMethodTitle,
              trailing: OutlinedButton.icon(
                key: const Key('billing-edit-card-btn'),
                onPressed: saving ? null : onEdit,
                icon: saving
                    ? const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : Icon(pm == null ? Icons.add_card_rounded : Icons.edit_outlined, size: 18),
                label: Text(pm == null ? s.addPaymentMethod : s.updatePaymentMethod),
              ),
            ),
            if (loading && billing == null)
              const LinearProgressIndicator()
            else if (error != null && billing == null)
              ErrorBanner(message: error!, onRetry: onRetry)
            else if (pm == null)
              Row(
                children: [
                  Icon(Icons.credit_card_off_outlined, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      s.noPaymentMethod,
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ),
                ],
              )
            else
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.credit_card_rounded, color: theme.colorScheme.onPrimaryContainer),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pm.maskedNumber,
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${pm.holderName} · ${s.expiresLabel(pm.expiryFormatted)}',
                          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _BillingHistoryCard extends StatelessWidget {
  const _BillingHistoryCard({
    required this.transactions,
    required this.loading,
    required this.error,
    required this.onRetry,
  });

  final List<BillingTransaction> transactions;
  final bool loading;
  final String? error;
  final VoidCallback onRetry;

  String _formatDate(BuildContext context, DateTime? dt) {
    if (dt == null) return '—';
    final local = dt.toLocal();
    return MaterialLocalizations.of(context).formatCompactDate(local);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      key: const Key('billing-history-card'),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionTitle(s.billingHistoryTitle),
            if (loading && transactions.isEmpty)
              const LinearProgressIndicator()
            else if (error != null && transactions.isEmpty)
              ErrorBanner(message: error!, onRetry: onRetry)
            else if (transactions.isEmpty)
              Text(
                s.noTransactions,
                style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
              )
            else
              for (final (i, tx) in transactions.indexed) ...[
                if (i > 0) const Divider(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.planPrefix(tx.planCode),
                            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            [
                              _formatDate(context, tx.createdAt),
                              if (tx.cardLast4.isNotEmpty)
                                '${tx.cardBrand.isNotEmpty ? '${tx.cardBrand} ' : ''}•••• ${tx.cardLast4}',
                            ].join(' · '),
                            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          formatSoles(tx.amountPen),
                          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        _TxStatusPill(status: tx.status),
                      ],
                    ),
                  ],
                ),
              ],
          ],
        ),
      ),
    );
  }
}

class _TxStatusPill extends StatelessWidget {
  const _TxStatusPill({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final upper = status.toUpperCase();
    final (label, bg, fg) = switch (upper) {
      'PAID' || 'SUCCEEDED' || 'COMPLETED' => (s.statusPaid, PlatterColors.huacatay.withValues(alpha: 0.14), PlatterColors.huacatayLight),
      'FAILED' || 'DECLINED' => (s.statusFailed, Theme.of(context).colorScheme.errorContainer, Theme.of(context).colorScheme.onErrorContainer),
      _ => (s.statusPending, const Color(0xFFFCE8BF), const Color(0xFF5A3D00)),
    };
    return Pill(label: label, background: bg, foreground: fg);
  }
}

class _PaymentMethodDialog extends StatefulWidget {
  const _PaymentMethodDialog({
    required this.title,
    required this.submitLabel,
    this.subtitle,
    this.initialHolderName = '',
  });

  final String title;
  final String submitLabel;
  final String? subtitle;
  final String initialHolderName;

  @override
  State<_PaymentMethodDialog> createState() => _PaymentMethodDialogState();
}

class _PaymentMethodDialogState extends State<_PaymentMethodDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _holder;
  final _cardNumber = TextEditingController();
  final _expiry = TextEditingController();
  String _brand = 'CARD';

  @override
  void initState() {
    super.initState();
    _holder = TextEditingController(text: widget.initialHolderName);
    _cardNumber.addListener(() {
      final detected = PaymentMethodInput.detectBrand(_cardNumber.text);
      if (detected != _brand) setState(() => _brand = detected);
    });
  }

  @override
  void dispose() {
    _holder.dispose();
    _cardNumber.dispose();
    _expiry.dispose();
    super.dispose();
  }

  (int, int)? _parseExpiry(String raw) {
    final m = RegExp(r'^(\d{2})\s*/\s*(\d{2}|\d{4})$').firstMatch(raw.trim());
    if (m == null) return null;
    final month = int.tryParse(m.group(1)!);
    var year = int.tryParse(m.group(2)!);
    if (month == null || year == null || month < 1 || month > 12) return null;
    if (year < 100) year += 2000;
    final now = DateTime.now();
    if (year < now.year || (year == now.year && month < now.month)) return null;
    return (month, year);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final digits = _cardNumber.text.replaceAll(RegExp(r'\D'), '');
    final parsedExp = _parseExpiry(_expiry.text)!;
    Navigator.pop(
      context,
      PaymentMethodInput(
        holderName: _holder.text.trim(),
        cardNumber: digits,
        brand: PaymentMethodInput.detectBrand(digits),
        expMonth: parsedExp.$1,
        expYear: parsedExp.$2,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 400,
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.subtitle != null) ...[
                  Text(widget.subtitle!, style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 16),
                ],
                TextFormField(
                  key: const Key('card-holder-field'),
                  controller: _holder,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: s.cardHolderLabel,
                    prefixIcon: const Icon(Icons.person_outline),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty) ? s.cardHolderRequired : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('card-number-field'),
                  controller: _cardNumber,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d\s]'))],
                  decoration: InputDecoration(
                    labelText: s.cardNumberLabel,
                    hintText: '4242 4242 4242 4242',
                    prefixIcon: const Icon(Icons.credit_card_rounded),
                    suffixText: _brand,
                  ),
                  validator: (v) {
                    final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
                    if (digits.length < 13 || digits.length > 19) return s.cardNumberInvalid;
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('card-expiry-field'),
                  controller: _expiry,
                  keyboardType: TextInputType.datetime,
                  decoration: InputDecoration(
                    labelText: s.cardExpiryLabel,
                    hintText: '12/28',
                    prefixIcon: const Icon(Icons.calendar_today_outlined),
                  ),
                  validator: (v) => _parseExpiry(v ?? '') == null ? s.cardExpiryInvalid : null,
                  onFieldSubmitted: (_) => _submit(),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(s.cancel)),
        FilledButton(
          key: const Key('card-submit-btn'),
          onPressed: _submit,
          child: Text(widget.submitLabel),
        ),
      ],
    );
  }
}

class _UsageBar extends StatelessWidget {
  const _UsageBar({required this.label, required this.used, required this.max});

  final String label;
  final int used;
  final int? max;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final limit = max;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
              ),
            ),
            Text(
              limit == null ? s.usageUnlimited(used) : s.usageOf(used, limit),
              style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.85)),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: limit == null || limit == 0 ? 0.04 : (used / limit).clamp(0, 1).toDouble(),
            minHeight: 8,
            color: Colors.white,
            backgroundColor: Colors.white.withValues(alpha: 0.22),
          ),
        ),
      ],
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.current,
    required this.busy,
    required this.enabled,
    required this.onSelect,
  });

  final Plan plan;
  final bool current;
  final bool busy;
  final bool enabled;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final features = [
      s.upToTables(plan.maxTables),
      s.upToDishes(plan.maxDishes),
      if (plan.aiAnalysis) s.brandFeatureAiTitle,
      s.arMenuFeature,
    ];
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: current ? scheme.primary : scheme.outlineVariant, width: current ? 2 : 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    plan.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                if (current) ...[
                  const SizedBox(width: 8),
                  Pill(label: s.yourPlanBadge, background: scheme.primaryContainer, foreground: scheme.onPrimaryContainer),
                ],
              ],
            ),
            const SizedBox(height: 6),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: formatSoles(plan.priceSoles),
                    style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(
                    text: ' ${s.perMonth}',
                    style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            for (final f in features)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    const Icon(Icons.check_rounded, size: 18, color: PlatterColors.huacatayLight),
                    const SizedBox(width: 8),
                    Expanded(child: Text(f, style: theme.textTheme.bodyMedium)),
                  ],
                ),
              ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: current
                  ? OutlinedButton(onPressed: null, child: Text(s.currentPlan))
                  : busy
                  ? const Center(
                      child: SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2)),
                    )
                  : FilledButton(onPressed: enabled ? onSelect : null, child: Text(s.switchToPlan(plan.name))),
            ),
          ],
        ),
      ),
    );
  }
}
