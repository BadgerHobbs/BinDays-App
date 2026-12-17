// External Imports
import 'package:bindays_app/widgets/primary_button.dart';
import 'package:flutter/material.dart';

// Internal Imports
import 'package:bindays_app/data/setup_state.dart';
import 'package:bindays_app/misc/navigators.dart';
import 'package:bindays_app/pages/setup/generics/not_found_page.dart';
import 'package:bindays_app/widgets/secondary_button.dart';

class CollectorNotFoundPage extends StatelessWidget {
  const CollectorNotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
    final postcode = setupState.postcode!;

    return NotFoundPage(
      headline: "Council Not Found",
      message:
          "We couldn't find a supported council for postcode '${postcode.toUpperCase()}'.\n\nThis may be a temporary issue. Pick your council from the list or try again later.\n\nIf your council isn't listed, you can request it below.",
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
}
