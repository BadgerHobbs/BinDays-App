// External Imports
import 'package:flutter/material.dart';

/// A small badge naming the bank holiday a bin day falls on, so the user
/// knows to check the council's own arrangements for it.
class HolidayBadge extends StatelessWidget {
  final String holiday;

  const HolidayBadge({super.key, required this.holiday});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          Icon(
            Icons.warning_amber_rounded,
            size: 16,
            color: colorScheme.onErrorContainer,
          ),
          Text(
            holiday,
            style: TextStyle(
              fontSize: Theme.of(context).textTheme.bodySmall!.fontSize,
              color: colorScheme.onErrorContainer,
            ),
          ),
        ],
      ),
    );
  }
}
