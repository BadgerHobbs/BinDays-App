// External Imports
import 'package:bindays_client/models/notice.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher_string.dart';

// Internal Imports
import 'package:bindays_app/data/council_notices.dart';
import 'package:bindays_app/widgets/primary_button.dart';
import 'package:bindays_app/widgets/secondary_button.dart';

/// Opens the council page [notice] was taken from.
Future<void> openCouncilNoticePage(Notice notice) async {
  await launchUrlString(notice.url, mode: LaunchMode.externalApplication);
}

/// Shows the whole of a notice [councilName] publishes, in the council's own
/// words, with a button to open the council page it came from, and one to
/// dismiss its banner when [onDismiss] is given.
Future<void> showCouncilNoticeSheet(
  BuildContext context,
  String councilName,
  Notice notice, {
  VoidCallback? onDismiss,
}) {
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
                Column(
                  spacing: 10,
                  children: [
                    PrimaryButton(
                      text: "Open Council Website",
                      onPressed: () => openCouncilNoticePage(notice),
                    ),
                    if (onDismiss != null)
                      SecondaryButton(
                        text: "Dismiss",
                        onPressed: () {
                          Navigator.of(context).pop();
                          onDismiss();
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
