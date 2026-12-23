// External Imports
import 'package:flutter/material.dart';

// Internal Imports
import 'package:bindays_app/data/models/saved_location.dart';
import 'package:bindays_app/extensions/date_time_extension.dart';
import 'package:bindays_app/misc/issue_type.dart';
import 'package:bindays_app/misc/navigators.dart';
import 'package:bindays_app/pages/safe_base_page.dart';
import 'package:bindays_app/widgets/primary_button.dart';
import 'package:bindays_app/widgets/scrollable_fill_column.dart';
import 'package:bindays_app/widgets/url_link.dart';

/// Asks the user to help check the council for [location], which is in preview,
/// with its website to compare against and a way to report a problem.
class CollectorPreviewPage extends StatelessWidget {
  static const _introduction =
      "We've recently added this council and residents haven't checked it yet, so there could be mistakes.";

  final SavedLocation location;

  const CollectorPreviewPage({super.key, required this.location});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasBinDays =
        location.binDays?.any((binDay) => binDay.date.isTodayOrAfter()) ??
        false;

    return Scaffold(
      appBar: AppBar(title: const Text("Preview")),
      body: SafeBasePage(
        child: ScrollableFillColumn(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Help us get ${location.collector.name} right",
              style: TextStyle(
                fontSize: theme.textTheme.titleLarge!.fontSize,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              hasBinDays
                  ? "$_introduction\n\nPlease compare your bins, colours and dates with the council's website. If anything's different, let us know and we'll look into it.\n\nIf it all matches, there's nothing you need to do. The preview message will go away by itself."
                  : "$_introduction\n\nWe couldn't find any collections for your address. If the council's website shows some, let us know and we'll look into it.",
              style: TextStyle(
                fontSize: theme.textTheme.bodyLarge!.fontSize,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            Center(
              child: UrlLink(
                text: "Visit council website",
                url: location.collector.websiteUrl.toString(),
                fontSize: theme.textTheme.bodyLarge!.fontSize,
              ),
            ),
            const Spacer(),
            const SizedBox(height: 16),
            PrimaryButton(
              text: "Report a Problem",
              onPressed:
                  () => navigateToVerifyCouncilPage(
                    context,
                    issueType:
                        hasBinDays
                            ? IssueType.incorrectOrMissingBins
                            : IssueType.noBinCollectionsFound,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
