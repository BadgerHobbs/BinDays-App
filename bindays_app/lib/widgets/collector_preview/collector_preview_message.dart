// External Imports
import 'package:flutter/material.dart';

// Internal Imports
import 'package:bindays_app/widgets/collector_preview/collector_preview_colours.dart';

/// A box shown during setup, explaining that the council is in preview.
class CollectorPreviewMessage extends StatelessWidget {
  const CollectorPreviewMessage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: CollectorPreviewColours.background(context),
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Row(
              spacing: 8,
              children: [
                Icon(
                  Icons.info_outline,
                  color: CollectorPreviewColours.foreground(context),
                  size: 20,
                ),
                Expanded(
                  child: Text(
                    "This council is in preview",
                    style: TextStyle(
                      fontSize: theme.textTheme.bodyLarge!.fontSize,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              "It's new to BinDays, so some details may not be right yet. Once you're set up, please compare your bins and dates with the council's website.",
              style: TextStyle(fontSize: theme.textTheme.bodyMedium!.fontSize),
            ),
          ],
        ),
      ),
    );
  }
}
