// The issue report pages put their answer buttons below a scrolling area, so
// they must still fit on small screens with large text, and must name the
// council without breaking on very long council names.

// External Imports
import 'package:bindays_client/models/collector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Internal Imports
import 'package:bindays_app/data/setup_state.dart';
import 'package:bindays_app/misc/council_check.dart';
import 'package:bindays_app/misc/issue_type.dart';
import 'package:bindays_app/pages/council_issue_page.dart';
import 'package:bindays_app/pages/report_issue_page.dart';
import 'package:bindays_app/pages/troubleshooting_page.dart';
import 'package:bindays_app/pages/verify_council_page.dart';
import 'package:bindays_app/widgets/primary_button.dart';
import 'package:bindays_app/widgets/secondary_button.dart';
import 'large_text_setup_pages_test.dart'
    show loadRoboto, pumpPage, smallScreens, textScales;

Collector collectorNamed(String name) => Collector(
  name: name,
  websiteUrl: Uri.parse('https://www.example.gov.uk'),
  govUkId: 'example',
  govUkUrl: Uri.parse('https://www.gov.uk'),
  version: 1,
);

final pages = <String, Widget Function()>{
  'Troubleshooting': () => const TroubleshootingPage(),
  for (final issueType in [
    IssueType.addressNotFound,
    IssueType.noBinCollectionsFound,
    IssueType.incorrectOrMissingBins,
  ])
    'Before You Report (${issueType.name})': () =>
        VerifyCouncilPage(issueType: issueType),
  'Contact Your Council': () => const CouncilIssuePage(
    title: 'Contact Your Council',
    heading:
        "Thanks for checking. It looks like Royal Borough of Windsor and Maidenhead needs to fix this one.",
    message:
        "We show exactly what's on their website, so it'll update automatically once they do.",
    reportIssueType: IssueType.incorrectOrMissingBins,
    councilCheck: CouncilCheck.same,
  ),
  'Report an Issue': () => const ReportIssuePage(
    issueType: IssueType.incorrectOrMissingBins,
    councilCheck: CouncilCheck.different,
  ),
};

void main() {
  setUpAll(loadRoboto);

  setUp(() {
    setupState.collector = collectorNamed(
      'Royal Borough of Windsor and Maidenhead',
    );
  });

  for (final page in pages.entries) {
    for (final screen in smallScreens.entries) {
      for (final textScale in textScales) {
        testWidgets(
          '${page.key} buttons are reachable on ${screen.key} at ${textScale}x text',
          (tester) async {
            await pumpPage(
              tester,
              page.value(),
              size: screen.value,
              textScale: textScale,
            );

            // Overflow errors fail the test on their own; check each button
            // (or list item) can also be scrolled into view.
            final targets = find.byWidgetPredicate(
              (widget) =>
                  widget is PrimaryButton ||
                  widget is SecondaryButton ||
                  widget is ListTile,
            );
            expect(targets, findsWidgets);
            for (final target in targets.evaluate().toList()) {
              final finder = find.byWidget(target.widget);
              await tester.ensureVisible(finder);
              await tester.pump();
              final rect = tester.getRect(finder);
              expect(rect.top, greaterThanOrEqualTo(0));
              expect(rect.bottom, lessThanOrEqualTo(screen.value.height));
            }
          },
        );
      }
    }
  }

  test('names the council when the name fits', () {
    expect(
      troubleshootingCouncilName(),
      'Royal Borough of Windsor and Maidenhead',
    );
    expect(
      troubleshootingWebsiteLinkText(),
      'Visit Royal Borough of Windsor and Maidenhead website',
    );
  });

  test('falls back to "your council" for very long names', () {
    setupState.collector = collectorNamed(
      'Armagh City, Banbridge and Craigavon Borough Council',
    );
    expect(troubleshootingCouncilName(), 'your council');
    expect(troubleshootingCouncilName(sentenceStart: true), 'Your council');
    expect(troubleshootingWebsiteLinkText(), 'Visit council website');
  });

  test('falls back to "your council" when no council is set', () {
    setupState.collector = null;
    expect(troubleshootingCouncilName(), 'your council');
    expect(troubleshootingWebsiteLinkText(), 'Visit council website');
  });
}
