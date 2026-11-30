import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../theme/platter_theme.dart';

/// Compact `EN | ES` language toggle that updates [LocaleScope] reactively.
class LanguageSwitcher extends StatelessWidget {
  const LanguageSwitcher({super.key, this.onDark = false});

  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final controller = LocaleScope.maybeOf(context);
    final isEs = (controller?.isSpanish) ?? AppStrings.of(context).isEs;
    final theme = Theme.of(context);
    final borderColor = onDark
        ? Colors.white.withValues(alpha: 0.22)
        : theme.colorScheme.outlineVariant;
    final bgColor = onDark
        ? Colors.white.withValues(alpha: 0.08)
        : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6);

    Widget btn(String label, bool selected, Locale target, Key key) {
      final activeBg = onDark ? PlatterColors.aji : theme.colorScheme.primary;
      final activeFg = onDark ? PlatterColors.ink : theme.colorScheme.onPrimary;
      final inactiveFg = onDark
          ? PlatterColors.cream.withValues(alpha: 0.78)
          : theme.colorScheme.onSurfaceVariant;
      return InkWell(
        key: key,
        borderRadius: BorderRadius.circular(8),
        onTap: controller == null ? null : () => controller.setLocale(target),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? activeBg : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: selected ? activeFg : inactiveFg,
            ),
          ),
        ),
      );
    }

    return Semantics(
      label: AppStrings.of(context).language,
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            btn('EN', !isEs, LocaleController.enUS, const Key('lang-en')),
            btn('ES', isEs, LocaleController.es419, const Key('lang-es')),
          ],
        ),
      ),
    );
  }
}
