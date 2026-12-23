// External Imports
import 'package:flutter/material.dart';

// Internal Imports
import 'package:bindays_app/misc/council_check.dart';
import 'package:bindays_app/misc/issue_type.dart';
import 'package:bindays_app/misc/navigators.dart';
import 'package:bindays_app/pages/safe_base_page.dart';

class TroubleshootingPage extends StatelessWidget {
  /// Whether the user came from setup, so the council is the one being set up.
  final bool duringSetup;

  const TroubleshootingPage({super.key, this.duringSetup = false});

  @override
  Widget build(BuildContext context) {
    final council = troubleshootingCouncilName(
      duringSetup: duringSetup,
      sentenceStart: true,
    );

    return Scaffold(
      appBar: AppBar(title: const Text("Troubleshooting")),
      body: SafeBasePage(
        child: ListView(
          children: [
            Text(
              "What's the problem?",
              style: Theme.of(context).textTheme.titleMedium,
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text("Can't find my address"),
              subtitle: const Text(
                'No addresses appeared when searching your postcode.',
              ),
              onTap: () => navigateToVerifyCouncilPage(
                context,
                duringSetup: duringSetup,
                issueType: IssueType.addressNotFound,
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('No bin collections showing'),
              subtitle: const Text(
                'Address found, but no upcoming collections are listed.',
              ),
              onTap: () => navigateToVerifyCouncilPage(
                context,
                duringSetup: duringSetup,
                issueType: IssueType.noBinCollectionsFound,
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Missing bins or wrong dates'),
              subtitle: const Text(
                "A bin, date or colour isn't what you expect.",
              ),
              onTap: () => navigateToVerifyCouncilPage(
                context,
                duringSetup: duringSetup,
                issueType: IssueType.incorrectOrMissingBins,
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Missed collection or bin problem'),
              subtitle: const Text(
                'Bins not collected, or a bin is missing, broken or needed.',
              ),
              onTap: () => navigateToCouncilIssuePage(
                context,
                duringSetup: duringSetup,
                title: "Bin Problems",
                heading:
                    "Sorry to hear about your bins. $council handles collections, so they're the best people to contact.",
                message:
                    "BinDays isn't run by your council, so we can't arrange collections or new bins.",
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('What goes in which bin?'),
              subtitle: const Text('Check what you can put in each bin.'),
              onTap: () => navigateToCouncilIssuePage(
                context,
                duringSetup: duringSetup,
                title: "What Goes in Which Bin",
                heading:
                    "$council decides what goes in each bin, and their website has the full list.",
                message:
                    "We only show collection dates, so they're the best place to check.",
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Something else'),
              subtitle: const Text("My problem isn't listed here."),
              onTap: () => navigateToReportIssuePage(
                context,
                duringSetup: duringSetup,
                issueType: IssueType.somethingElse,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
