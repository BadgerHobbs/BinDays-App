// External Imports
import 'package:bindays_client/models/notice.dart';
import 'package:flutter/material.dart';

// Internal Imports
import 'package:bindays_app/data/council_notices.dart';
import 'package:bindays_app/widgets/bin_days/council_notice_sheet.dart';

/// Shows the start of a notice [councilName] publishes about its collections,
/// with buttons to open the council page it came from or dismiss it. Tapping
/// the text shows the whole notice.
class CouncilNoticeBanner extends StatelessWidget {
  final String councilName;
  final Notice notice;
  final VoidCallback onDismiss;

  /// Lines of notice text shown in the banner.
  static const int _maxLines = 2;

  const CouncilNoticeBanner({
    super.key,
    required this.councilName,
    required this.notice,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final buttonStyle = TextButton.styleFrom(
      foregroundColor: colorScheme.primary,
      minimumSize: const Size(0, 32),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
    );

    return SizedBox(
      width: double.infinity,
      child: Material(
        color: colorScheme.primary.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => showCouncilNoticeSheet(context, councilName, notice),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 4, 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Row(
                  spacing: 8,
                  children: [
                    Icon(
                      Icons.campaign_outlined,
                      color: colorScheme.primary,
                      size: 20,
                    ),
                    Expanded(
                      child: Text(
                        CouncilNotices.headsUpTitle(councilName),
                        style: TextStyle(
                          fontSize: theme.textTheme.bodyMedium!.fontSize,
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(
                    notice.text,
                    maxLines: _maxLines,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: theme.textTheme.bodySmall!.fontSize,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      style: buttonStyle,
                      onPressed: onDismiss,
                      child: const Text("Dismiss"),
                    ),
                    TextButton(
                      style: buttonStyle,
                      onPressed: () => openCouncilNoticePage(notice),
                      child: const Text(
                        "Open",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
