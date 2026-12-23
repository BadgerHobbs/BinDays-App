// External Imports
import 'package:flutter/material.dart';

/// The yellow used in the app's illustrations.
const _yellow = Color.fromRGBO(255, 210, 0, 1);

/// Yellow text is unreadable on a light background, so a dark amber is used.
const _darkAmber = Color.fromRGBO(122, 88, 0, 1);

/// Colours that set a council being in preview apart from council notices.
class CollectorPreviewColours {
  /// The background of the preview banner and message.
  static Color background(BuildContext context) =>
      _yellow.withValues(alpha: _isDark(context) ? 0.18 : 0.3);

  /// The colour of preview icons and labels.
  static Color foreground(BuildContext context) =>
      _isDark(context) ? _yellow : _darkAmber;

  static bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;
}
