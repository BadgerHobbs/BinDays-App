// External Imports
import 'package:flutter/material.dart';

// Internal Imports
import 'package:bindays_app/extensions/collector_extension.dart';
import 'package:bindays_app/misc/council_check.dart';
import 'package:bindays_app/misc/issue_type.dart';
import 'package:bindays_app/misc/navigators.dart';
import 'package:bindays_app/pages/safe_base_page.dart';
import 'package:bindays_app/widgets/scrollable_fill_column.dart';
import 'package:bindays_app/widgets/secondary_button.dart';
import 'package:bindays_app/widgets/url_link.dart';

/// Asks the user to compare their council's website with BinDays before
/// reporting, so problems only the council can fix go to the council.
class VerifyCouncilPage extends StatelessWidget {
  final IssueType issueType;

  /// Whether the user came from setup, so the council is the one being set up.
  final bool duringSetup;

  const VerifyCouncilPage({
    super.key,
    required this.issueType,
    this.duringSetup = false,
  });

  @override
  Widget build(BuildContext context) {
    final collector = troubleshootingCollector(duringSetup: duringSetup);
    final websiteUrl = collector?.websiteUrl;
    final council = troubleshootingCouncilName(duringSetup: duringSetup);
    final isPreview = collector?.isPreview ?? false;

    // Each question is a plain yes/no, and [yesMeansSame] records whether
    // "yes" means the council's website shows the same as BinDays.
    final q = switch (issueType) {
      IssueType.addressNotFound => (
        question:
            "Could you check whether your address is on $council's website?",
        yes: "Yes, it's there",
        no: "No, it's missing there too",
        yesMeansSame: false,
        sameHeading:
            "Thanks for checking. It looks like $council hasn't listed your address yet.",
        sameMessage:
            "We use their address list, so it's best to ask them to add it.",
      ),
      IssueType.noBinCollectionsFound => (
        question:
            "Could you check whether $council's website shows collection dates for your address?",
        yes: "Yes, it shows dates",
        no: "No dates there either",
        yesMeansSame: false,
        sameHeading:
            "Thanks for checking. It looks like $council isn't showing dates for your address yet.",
        sameMessage:
            "We show what's on their website, so your dates will appear once they add them.",
      ),
      // Until residents have checked a council, a wrong bin name or colour is
      // likely to be ours, so don't send them to the council.
      IssueType.incorrectOrMissingBins when isPreview => (
        question:
            "Could you check $council's website? Does it show the same bins and dates as BinDays?",
        yes: "Yes, the same",
        no: "No, it's different",
        yesMeansSame: true,
        sameHeading:
            "Thanks for checking. It's good to know BinDays matches $council's website.",
        sameMessage:
            "If a bin's name or colour doesn't look right, please let us know. If the dates are wrong, it's best to ask the council, as we get them from their website.",
      ),
      IssueType.incorrectOrMissingBins || IssueType.somethingElse => (
        question:
            "Could you check $council's website? Does it show the same bins and dates as BinDays?",
        yes: "Yes, the same",
        no: "No, it's different",
        yesMeansSame: true,
        sameHeading:
            "Thanks for checking. It looks like $council needs to fix this one.",
        sameMessage:
            "We show exactly what's on their website, so it'll update automatically once they do.",
      ),
    };

    void showCouncilPage(
      String heading,
      String message,
      CouncilCheck councilCheck, {
      String title = "Contact Your Council",
      String? reportButtonText,
    }) => navigateToCouncilIssuePage(
      context,
      duringSetup: duringSetup,
      title: title,
      heading: heading,
      message: message,
      reportIssueType: issueType,
      reportButtonText: reportButtonText,
      councilCheck: councilCheck,
    );

    void answer(bool same) {
      if (!same) {
        navigateToReportIssuePage(
          context,
          duringSetup: duringSetup,
          issueType: issueType,
          councilCheck: CouncilCheck.different,
        );
      } else if (isPreview && issueType == IssueType.incorrectOrMissingBins) {
        showCouncilPage(
          q.sameHeading,
          q.sameMessage,
          CouncilCheck.same,
          title: "Thanks for Checking",
          reportButtonText: "Report to BinDays",
        );
      } else {
        showCouncilPage(q.sameHeading, q.sameMessage, CouncilCheck.same);
      }
    }

    final answers = [
      (q.yes, () => answer(q.yesMeansSame)),
      (q.no, () => answer(!q.yesMeansSame)),
      (
        "It won't load or shows an error",
        () => showCouncilPage(
          "Sorry, it looks like $council's website isn't working at the moment.",
          "We get your dates from there, so it should start working again once they've fixed it.",
          CouncilCheck.notWorking,
        ),
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text("Before You Report")),
      body: SafeBasePage(
        child: ScrollableFillColumn(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              q.question,
              style: TextStyle(
                fontSize: Theme.of(context).textTheme.bodyLarge!.fontSize,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            if (websiteUrl != null) ...[
              Center(
                child: UrlLink(
                  text: troubleshootingWebsiteLinkText(
                    duringSetup: duringSetup,
                  ),
                  url: websiteUrl.toString(),
                  fontSize: Theme.of(context).textTheme.bodyLarge!.fontSize,
                ),
              ),
            ],
            const Spacer(),
            const SizedBox(height: 16),
            // All answers share the same style so none reads as the default:
            // users who tap the prominent button without checking the
            // council's website make the answer useless.
            for (final (index, (text, onPressed)) in answers.indexed) ...[
              if (index > 0) const SizedBox(height: 10),
              SecondaryButton(text: text, onPressed: onPressed),
            ],
          ],
        ),
      ),
    );
  }
}
