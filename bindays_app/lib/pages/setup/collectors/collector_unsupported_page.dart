// External Imports
import 'package:flutter/material.dart';

// Internal Imports
import 'package:bindays_app/data/setup_state.dart';
import 'package:bindays_app/misc/navigators.dart';
import 'package:bindays_app/pages/setup/generics/not_found_page.dart';
import 'package:bindays_app/widgets/primary_button.dart';
import 'package:bindays_app/widgets/secondary_button.dart';

class CollectorUnsupportedPage extends StatelessWidget {
  final String? collectorName;

  const CollectorUnsupportedPage({super.key, this.collectorName});

  @override
  Widget build(BuildContext context) {
    final postcode = setupState.postcode?.toUpperCase() ?? "";
    final message = _buildMessage(postcode);

    return NotFoundPage(
      headline: "Council Not Supported",
      message: message,
      button: SecondaryButton(
        text: "Pick Council From List",
        onPressed: () => navigateToSelectCollectorPage(context),
      ),
      extraButton: PrimaryButton(
        text: "Request Council Support",
        onPressed: () => navigateToRequestCouncilPage(context),
      ),
    );
  }

  String _buildMessage(String postcode) {
    final formattedPostcode =
        postcode.isEmpty ? "your postcode" : "postcode '$postcode'";

    final collectorIdentifier =
        (collectorName != null && collectorName!.trim().isNotEmpty)
            ? "'${collectorName!}'"
            : "your council";

    return "We found $collectorIdentifier for $formattedPostcode, which we don't support yet.\n\n"
        "If that's the wrong council, pick yours from the list.\n\n"
        "Otherwise, you can request it below.";
  }
}
