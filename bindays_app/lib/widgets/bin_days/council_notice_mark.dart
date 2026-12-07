// External Imports
import 'package:bindays_client/models/notice.dart';
import 'package:flutter/material.dart';

// Internal Imports
import 'package:bindays_app/widgets/bin_days/council_notice_sheet.dart';

/// Marks a bin day that a council notice covers. Tapping it shows the notice,
/// even if its banner has been dismissed.
class CouncilNoticeMark extends StatelessWidget {
  final String councilName;
  final Notice notice;

  /// Whether to show only the icon, for compact places.
  final bool iconOnly;

  const CouncilNoticeMark({
    super.key,
    required this.councilName,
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
      onTap: () => showCouncilNoticeSheet(context, councilName, notice),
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
