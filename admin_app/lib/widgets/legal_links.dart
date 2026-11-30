import 'package:flutter/material.dart';

import '../config.dart';
import '../l10n/app_strings.dart';
import '../utils/launch.dart';

/// Clickable Terms of Service (`terminos.html`) & Privacy Policy (`privacidad.html`) links.
class LegalLinks extends StatelessWidget {
  const LegalLinks({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      decoration: TextDecoration.underline,
    );
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      children: [
        TextButton(
          key: const Key('legal-terms'),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          onPressed: () => openExternal(context, AppConfig.termsUri),
          child: Text(s.termsOfService, style: style),
        ),
        Text('·', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline)),
        TextButton(
          key: const Key('legal-privacy'),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          onPressed: () => openExternal(context, AppConfig.privacyUri),
          child: Text(s.privacyPolicy, style: style),
        ),
      ],
    );
  }
}
