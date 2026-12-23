// External Imports
import 'package:flutter/material.dart';

// Internal Imports
import 'package:bindays_app/data/models/saved_location.dart';
import 'package:bindays_app/misc/council_check.dart';
import 'package:bindays_app/misc/issue_type.dart';
import 'package:bindays_app/pages/bin_days_page.dart';
import 'package:bindays_app/pages/collector_preview_page.dart';
import 'package:bindays_app/pages/council_issue_page.dart';
import 'package:bindays_app/pages/council_notices_page.dart';
import 'package:bindays_app/pages/report_issue_page.dart';
import 'package:bindays_app/pages/troubleshooting_page.dart';
import 'package:bindays_app/pages/setup/addresses/addresses_not_found_page.dart';
import 'package:bindays_app/pages/setup/addresses/finding_addresses_page.dart';
import 'package:bindays_app/pages/setup/addresses/select_address_page.dart';
import 'package:bindays_app/pages/setup/collectors/collector_not_found_page.dart';
import 'package:bindays_app/pages/setup/collectors/collector_unsupported_page.dart';
import 'package:bindays_app/pages/setup/collectors/confirm_collector_page.dart';
import 'package:bindays_app/pages/setup/collectors/finding_collector_page.dart';
import 'package:bindays_app/pages/setup/collectors/request_council_page.dart';
import 'package:bindays_app/pages/setup/collectors/select_collector_page.dart';
import 'package:bindays_app/pages/setup/enter_postcode_page.dart';
import 'package:bindays_app/pages/setup/how_it_works_page.dart';
import 'package:bindays_app/pages/settings_page.dart';
import 'package:bindays_app/pages/manage_addresses_page.dart';
import 'package:bindays_app/pages/notifications_page.dart';
import 'package:bindays_app/pages/verify_council_page.dart';

/// Global navigator key so non-widget code (e.g. notification taps) can drive
/// navigation.
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

/// Navigates to the HowItWorksPage.
void navigateToHowItWorksPage(BuildContext context) {
  _navigateToPage(context, const HowItWorksPage());
}

/// Navigates to the EnterPostcodePage.
void navigateToEnterPostcodePage(BuildContext context) {
  _navigateToPage(context, const EnterPostcodePage());
}

/// Navigates to the FindingCollectorPage.
void navigateToFindingCollectorPage(BuildContext context) {
  _navigateToPage(context, const FindingCollectorPage());
}

/// Navigates to the ConfirmCollectorPage.
void navigateToConfirmCollectorPage(
  BuildContext context, {
  bool pushReplacement = false,
  bool pickedFromList = false,
}) {
  _navigateToPage(
    context,
    ConfirmCollectorPage(pickedFromList: pickedFromList),
    pushReplacement: pushReplacement,
  );
}

/// Navigates to the SelectCollectorPage.
void navigateToSelectCollectorPage(BuildContext context) {
  _navigateToPage(context, const SelectCollectorPage());
}

/// Navigates to the CollectorNotFoundPage.
void navigateToCollectorNotFoundPage(
  BuildContext context, {
  bool pushReplacement = false,
}) {
  _navigateToPage(
    context,
    const CollectorNotFoundPage(),
    pushReplacement: pushReplacement,
  );
}

/// Navigates to the RequestCouncilPage.
void navigateToRequestCouncilPage(BuildContext context) {
  _navigateToPage(context, const RequestCouncilPage());
}

/// Navigates to the CollectorUnsupportedPage.
void navigateToCollectorUnsupportedPage(
  BuildContext context, {
  bool pushReplacement = false,
  String? collectorName,
}) {
  _navigateToPage(
    context,
    CollectorUnsupportedPage(collectorName: collectorName),
    pushReplacement: pushReplacement,
  );
}

/// Navigates to the FindingAddressesPage.
void navigateToFindingAddressesPage(BuildContext context) {
  _navigateToPage(context, const FindingAddressesPage());
}

/// Navigates to the SelectAddressPage.
void navigateToSelectAdressPage(
  BuildContext context, {
  bool pushReplacement = false,
}) {
  _navigateToPage(
    context,
    const SelectAddressPage(),
    pushReplacement: pushReplacement,
  );
}

/// Navigates to the AddressesNotFoundPage.
void navigateToAddressNotFoundPage(
  BuildContext context, {
  bool pushReplacement = false,
}) {
  _navigateToPage(
    context,
    const AddressesNotFoundPage(),
    pushReplacement: pushReplacement,
  );
}

/// Navigates to the BinDaysPage, clearing the setup/navigation stack so
/// returning from an add or edit flow lands on a single BinDaysPage root.
void navigateToBinDaysPage(BuildContext context) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const BinDaysPage()),
    (route) => false,
  );
}

/// Navigate to SettingsPage.
void navigateToSettingsPage(BuildContext context) {
  _navigateToPage(context, const SettingsPage());
}

/// Navigate to NotificationsPage.
void navigateToNotificationsPage(BuildContext context) {
  _navigateToPage(context, const NotificationsPage());
}

/// Navigate to ManageAddressesPage.
void navigateToManageAddressesPage(BuildContext context) {
  _navigateToPage(context, const ManageAddressesPage());
}

/// Navigate to TroubleshootingPage.
void navigateToTroubleshootingPage(
  BuildContext context, {
  bool duringSetup = false,
}) {
  _navigateToPage(context, TroubleshootingPage(duringSetup: duringSetup));
}

/// Navigate to CouncilIssuePage.
void navigateToCouncilIssuePage(
  BuildContext context, {
  required String title,
  required String heading,
  required String message,
  IssueType? reportIssueType,
  String? reportButtonText,
  CouncilCheck? councilCheck,
  bool duringSetup = false,
}) {
  _navigateToPage(
    context,
    CouncilIssuePage(
      title: title,
      heading: heading,
      message: message,
      reportIssueType: reportIssueType,
      reportButtonText: reportButtonText,
      councilCheck: councilCheck,
      duringSetup: duringSetup,
    ),
  );
}

/// Navigate to VerifyCouncilPage.
void navigateToVerifyCouncilPage(
  BuildContext context, {
  required IssueType issueType,
  bool duringSetup = false,
}) {
  _navigateToPage(
    context,
    VerifyCouncilPage(issueType: issueType, duringSetup: duringSetup),
  );
}

/// Navigate to ReportIssuePage.
void navigateToReportIssuePage(
  BuildContext context, {
  required IssueType issueType,
  CouncilCheck? councilCheck,
  bool duringSetup = false,
}) {
  _navigateToPage(
    context,
    ReportIssuePage(
      issueType: issueType,
      councilCheck: councilCheck,
      duringSetup: duringSetup,
    ),
  );
}

/// Navigate to CouncilNoticesPage, scrolled to the notice [noticeKey] if one
/// is given.
void navigateToCouncilNoticesPage(BuildContext context, {String? noticeKey}) {
  _navigateToPage(context, CouncilNoticesPage(noticeKey: noticeKey));
}

/// Navigate to CollectorPreviewPage for [location].
void navigateToCollectorPreviewPage(
  BuildContext context,
  SavedLocation location,
) {
  _navigateToPage(context, CollectorPreviewPage(location: location));
}

/// Navigates to a specified page.
void _navigateToPage(
  BuildContext context,
  Widget page, {
  bool pushReplacement = false,
}) {
  if (pushReplacement) {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation1, animation2) => page,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
  } else {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }
}
