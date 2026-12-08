// External Imports
import 'package:bindays_client/models/notice.dart';
import 'package:flutter/material.dart';

// Internal Imports
import 'package:bindays_app/data/council_notices.dart';
import 'package:bindays_app/widgets/url_link.dart';

/// Shows the whole of a notice [councilName] publishes, in the council's own
/// words, with a link to the council page it came from.
Future<void> showCouncilNoticeSheet(
  BuildContext context,
  String councilName,
  Notice notice,
) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) {
      final theme = Theme.of(context);

      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.8,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(25, 0, 25, 25),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 15,
              children: [
                Text(
                  CouncilNotices.headsUpTitle(councilName),
                  style: TextStyle(
                    fontSize: theme.textTheme.titleMedium!.fontSize,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    child: Text(
                      notice.text,
                      style: TextStyle(
                        fontSize: theme.textTheme.bodyLarge!.fontSize,
                      ),
                    ),
                  ),
                ),
                Center(
                  child: UrlLink(
                    text: "Visit $councilName website",
                    url: notice.url,
                    fontSize: theme.textTheme.bodyLarge!.fontSize,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
