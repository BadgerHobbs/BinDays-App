// External Imports
import 'package:flutter/material.dart';

// Internal Imports
import 'package:bindays_app/data/models/bin_group.dart';
import 'package:bindays_app/extensions/bin_extension.dart';
import 'package:bindays_app/extensions/date_time_extension.dart';
import 'package:bindays_app/widgets/bin_days/bin_icon.dart';

class BinGroupListItem extends StatelessWidget {
  final BinGroup binGroup;

  const BinGroupListItem({super.key, required this.binGroup});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ListTile(
      dense: true,
      visualDensity: VisualDensity.compact,
      contentPadding: EdgeInsets.zero,
      leading: BinIcon(bin: binGroup.bin),
      title: Text(
        binGroup.bin.name,
        style: TextStyle(
          fontSize: Theme.of(context).textTheme.bodyLarge!.fontSize,
        ),
      ),
      subtitle: Text(
        binGroup.bin.toTypeString(),
        style: TextStyle(
          fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              // The bin days screen's banner explains the holiday warning.
              if (binGroup.holiday != null)
                Icon(
                  Icons.warning_amber_rounded,
                  size: 16,
                  color: colorScheme.error,
                  semanticLabel: binGroup.holiday,
                ),
              Text(
                binGroup.nextDate.toShortDateString(),
                textAlign: TextAlign.end,
                style: TextStyle(
                  fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Text(
            binGroup.nextDate.daysUntilString(),
            style: TextStyle(
              fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
