// External Imports
import 'package:flutter/material.dart';

// Internal Imports
import 'package:bindays_app/data/council_notices.dart';
import 'package:bindays_app/misc/navigators.dart';

/// A one-line banner saying the council has notices about its collections at
/// the location [locationId]. Tapping it opens the council notices page.
class CouncilNoticeBanner extends StatelessWidget {
  final String locationId;
  final String councilName;

  /// How many notices the user hasn't hidden.
  final int count;

  const CouncilNoticeBanner({
    super.key,
    required this.locationId,
    required this.councilName,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SizedBox(
      width: double.infinity,
      child: Material(
        color: colorScheme.primary.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () =>
              navigateToCouncilNoticesPage(context, locationId: locationId),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              spacing: 8,
              children: [
                Icon(
                  Icons.campaign_outlined,
                  color: colorScheme.primary,
                  size: 20,
                ),
                Expanded(
                  child: Text(
                    CouncilNotices.bannerText(councilName, count),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: theme.textTheme.bodyMedium!.fontSize,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right, color: colorScheme.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
