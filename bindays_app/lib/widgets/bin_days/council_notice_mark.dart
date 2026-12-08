// External Imports
import 'package:bindays_client/models/notice.dart';
import 'package:flutter/material.dart';

// Internal Imports
import 'package:bindays_app/data/council_notices.dart';
import 'package:bindays_app/misc/navigators.dart';

/// Marks a bin day that a council notice covers. Tapping it shows the
/// notice on the council notices page.
class CouncilNoticeMark extends StatelessWidget {
  final String locationId;
  final Notice notice;

  /// Whether to show only the icon, for compact places.
  final bool iconOnly;

  const CouncilNoticeMark({
    super.key,
    required this.locationId,
    required this.notice,
    this.iconOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.primary;
    final icon = Icon(
      Icons.campaign_outlined,
      size: theme.textTheme.bodyMedium!.fontSize! * 1.2,
      color: color,
      semanticLabel: iconOnly ? "See the council notice" : null,
    );

    return InkWell(
      borderRadius: BorderRadius.circular(5),
      onTap: () => navigateToCouncilNoticesPage(
        context,
        locationId: locationId,
        noticeKey: CouncilNotices.key(locationId, notice),
      ),
      child:
          iconOnly
              ? icon
              : Row(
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
              ),
    );
  }
}
