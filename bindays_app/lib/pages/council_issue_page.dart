// External Imports
import 'package:flutter/material.dart';

// Internal Imports
import 'package:bindays_app/misc/council_check.dart';
import 'package:bindays_app/misc/issue_type.dart';
import 'package:bindays_app/misc/navigators.dart';
import 'package:bindays_app/pages/safe_base_page.dart';
import 'package:bindays_app/widgets/scrollable_fill_column.dart';
import 'package:bindays_app/widgets/secondary_button.dart';
import 'package:bindays_app/widgets/url_link.dart';

/// Points the user at their council for a problem only the council can fix.
class CouncilIssuePage extends StatelessWidget {
  final String title;
  final String heading;
  final String message;

  /// The issue to report if the user still wants to contact BinDays, or null
  /// to hide the button.
  final IssueType? reportIssueType;

  /// The report button's text, if it shouldn't suggest the council is the
  /// better contact.
  final String? reportButtonText;
  final CouncilCheck? councilCheck;

  /// Whether the user came from setup, so the council is the one being set up.
  final bool duringSetup;

  const CouncilIssuePage({
    super.key,
    required this.title,
    required this.heading,
    required this.message,
    this.reportIssueType,
    this.reportButtonText,
    this.councilCheck,
    this.duringSetup = false,
  });

  @override
  Widget build(BuildContext context) {
    final collector = troubleshootingCollector(duringSetup: duringSetup);
    final websiteUrl = collector?.websiteUrl;
    final reportIssueType = this.reportIssueType;

    final bodyStyle = TextStyle(
      fontSize: Theme.of(context).textTheme.bodyLarge?.fontSize,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeBasePage(
        child: ScrollableFillColumn(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(heading, style: bodyStyle),
            const SizedBox(height: 12),
            Text(message, style: bodyStyle),
            if (websiteUrl != null) ...[
              Center(
                child: UrlLink(
                  text: troubleshootingWebsiteLinkText(
                    duringSetup: duringSetup,
                  ),
                  url: websiteUrl.toString(),
                  fontSize: Theme.of(context).textTheme.bodyLarge?.fontSize,
                ),
              ),
            ],
            const Spacer(),
            if (reportIssueType != null) ...[
              const SizedBox(height: 16),
              SecondaryButton(
                text: reportButtonText ?? "Report to BinDays Anyway",
                onPressed: () => navigateToReportIssuePage(
                  context,
                  issueType: reportIssueType,
                  councilCheck: councilCheck,
                  duringSetup: duringSetup,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
