// External Imports
import 'package:flutter/material.dart';

// Internal Imports
import 'package:bindays_app/client/bindays_client.dart';
import 'package:bindays_app/data/setup_state.dart';
import 'package:bindays_app/misc/navigators.dart';
import 'package:bindays_app/pages/setup/generics/loading_page.dart';

class FindingAddressesPage extends StatelessWidget {
  const FindingAddressesPage({super.key});

  Future<void> _getAddresses(BuildContext context) async {
    try {
      // A saved address's council may be an outdated version, which would be
      // rejected again if it was saved with the new address.
      if (setupState.editingLocationId != null) {
        final govUkId = setupState.collector!.govUkId;
        final collectors = await binDaysClient.getCollectors();
        setupState.collector = collectors.firstWhere(
          (collector) => collector.govUkId == govUkId,
        );
      }

      setupState.addresses = await binDaysClient.getAddresses(
        setupState.collector!,
        setupState.postcode!,
      );
      if (context.mounted) {
        navigateToSelectAdressPage(context, pushReplacement: true);
      }
    } catch (e) {
      if (context.mounted) {
        navigateToAddressNotFoundPage(context, pushReplacement: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    _getAddresses(context);

    return const LoadingPage(
      titleText: "Finding Addresses",
      descriptionText:
          "Checking your council's addresses for your postcode. This may take a few seconds.",
    );
  }
}
