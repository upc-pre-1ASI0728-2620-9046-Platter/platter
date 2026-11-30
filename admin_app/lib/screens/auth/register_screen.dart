import 'package:flutter/material.dart';

import '../../api/api_exception.dart';
import '../../api/error_messages.dart';
import '../../l10n/app_strings.dart';
import '../../state/session.dart';
import '../../widgets/legal_links.dart';
import 'auth_layout.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ownerName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _restaurantName = TextEditingController();
  final _address = TextEditingController();
  bool _loading = false;
  String? _error;
  Map<String, String> _fieldErrors = const {};

  @override
  void dispose() {
    for (final c in [_ownerName, _email, _password, _restaurantName, _address]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _fieldErrors = const {});
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await SessionScope.read(context).register(
        ownerName: _ownerName.text.trim(),
        email: _email.text.trim(),
        password: _password.text,
        restaurantName: _restaurantName.text.trim(),
        address: _address.text.trim(),
      );
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = friendlyErrorLocalized(context, e);
        if (e is ApiException) _fieldErrors = e.fieldErrors;
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String? _required(String? v, String msg) => (v == null || v.trim().isEmpty) ? msg : null;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return AuthLayout(
      title: s.registerTitle,
      subtitle: s.registerSubtitle,
      leading: TextButton.icon(
        onPressed: () => Navigator.of(context).maybePop(),
        icon: const Icon(Icons.arrow_back_rounded),
        label: Text(s.back),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _ownerName,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: s.ownerNameLabel,
                prefixIcon: const Icon(Icons.person_outline),
                errorText: _fieldErrors['ownerName'],
              ),
              validator: (v) => _required(v, s.ownerNameRequired),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: s.emailLabel,
                prefixIcon: const Icon(Icons.email_outlined),
                errorText: _fieldErrors['email'],
              ),
              validator: (v) => validateEmail(v, s),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _password,
              obscureText: true,
              decoration: InputDecoration(
                labelText: s.passwordLabel,
                helperText: s.passwordMinHelper,
                prefixIcon: const Icon(Icons.lock_outline),
                errorText: _fieldErrors['password'],
              ),
              validator: (v) => (v == null || v.length < 8) ? s.passwordMinHelper : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _restaurantName,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: s.restaurantNameLabel,
                prefixIcon: const Icon(Icons.storefront_outlined),
                errorText: _fieldErrors['restaurantName'],
              ),
              validator: (v) => _required(v, s.restaurantNameRequired),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _address,
              decoration: InputDecoration(
                labelText: s.addressOptionalLabel,
                prefixIcon: const Icon(Icons.place_outlined),
                errorText: _fieldErrors['address'],
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            const SizedBox(height: 24),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              onPressed: _loading ? null : _submit,
              child: _loading
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : Text(s.createAccount),
            ),
            const SizedBox(height: 16),
            const LegalLinks(),
          ],
        ),
      ),
    );
  }
}
