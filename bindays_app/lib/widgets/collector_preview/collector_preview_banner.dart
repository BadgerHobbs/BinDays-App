// External Imports
import 'package:flutter/material.dart';

// Internal Imports
import 'package:bindays_app/data/models/saved_location.dart';
import 'package:bindays_app/misc/navigators.dart';
import 'package:bindays_app/widgets/collector_preview/collector_preview_colours.dart';

/// A banner saying the council for [location] is in preview. Tapping it opens
/// the collector preview page.
class CollectorPreviewBanner extends StatelessWidget {
  final SavedLocation location;

  const CollectorPreviewBanner({super.key, required this.location});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground = CollectorPreviewColours.foreground(context);

    return Material(
      color: CollectorPreviewColours.background(context),
      borderRadius: BorderRadius.circular(10),
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: () => navigateToCollectorPreviewPage(context, location),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              spacing: 8,
              children: [
                Icon(Icons.info_outline, color: foreground, size: 20),
                Expanded(
                  child: Text(
                    "This council is in preview",
                    style: TextStyle(
                      fontSize: theme.textTheme.bodyMedium!.fontSize,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right, color: foreground),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
