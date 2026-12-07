// External Imports
import 'package:flutter/material.dart';

/// Marks a bin day that a council notice covers, pointing the user to the
/// notice at the top of the screen.
class CouncilNoticeMark extends StatelessWidget {
  /// Whether to show only the icon, for compact places.
  final bool iconOnly;

  const CouncilNoticeMark({super.key, this.iconOnly = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.tertiary;
    final icon = Icon(
      Icons.campaign_outlined,
      size: theme.textTheme.bodyMedium!.fontSize! * 1.2,
      color: color,
      semanticLabel: iconOnly ? "See the council notice" : null,
    );

    if (iconOnly) {
      return icon;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        icon,
        Text(
          "See the council notice",
          style: TextStyle(
            fontSize: theme.textTheme.bodyMedium!.fontSize,
            color: color,
          ),
        ),
      ],
    );
  }
}
