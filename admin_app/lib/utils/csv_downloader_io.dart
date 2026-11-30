import 'package:flutter/services.dart';

/// Fallback on non-web platforms (desktop/mobile/VM tests): copies CSV to clipboard.
/// Returns `true` if a file download was triggered (web), `false` if copied to clipboard.
Future<bool> saveCsvFile(String fileName, String csvContent) async {
  Clipboard.setData(ClipboardData(text: csvContent)).then((_) {}, onError: (_) {});
  return false;
}
