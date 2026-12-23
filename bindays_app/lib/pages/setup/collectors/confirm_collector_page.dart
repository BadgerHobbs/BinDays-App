// External Imports
import 'package:flutter/material.dart';

// Internal Imports
import 'package:bindays_app/data/setup_state.dart';
import 'package:bindays_app/extensions/collector_extension.dart';
import 'package:bindays_app/misc/navigators.dart';
import 'package:bindays_app/pages/safe_base_page.dart';
import 'package:bindays_app/widgets/collector_preview/collector_preview_message.dart';
import 'package:bindays_app/widgets/primary_button.dart';
import 'package:bindays_app/widgets/scrollable_fill_column.dart';
import 'package:bindays_app/widgets/secondary_button.dart';

class ConfirmCollectorPage extends StatelessWidget {
  /// Whether the user picked the council themselves, rather than it being
  /// identified from their postcode.
  final bool pickedFromList;

  const ConfirmCollectorPage({super.key, this.pickedFromList = false});

  @override
  Widget build(BuildContext context) {
    final collector = setupState.collector!;

    return SafeBasePage(
      child: ScrollableFillColumn(
        children: [
          const Spacer(flex: 1),
          Flexible(
            flex: 2,
            child: Image.asset('assets/illustrations/Navigation_Two_Color.png'),
          ),
          const SizedBox(height: 50),
          Column(
            children: [
              Text(
                collector.name,
                style: TextStyle(
                  fontSize:
                      Theme.of(context).textTheme.headlineMedium!.fontSize,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                pickedFromList
                    ? "You picked ${collector.name}. If that's wrong, pick another."
                    : "Your council was identified as ${collector.name}. If that's wrong, pick another.",
                style: TextStyle(
                  fontSize: Theme.of(context).textTheme.bodyLarge!.fontSize,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              if (collector.isPreview) ...[
                const SizedBox(height: 25),
                const CollectorPreviewMessage(),
                const SizedBox(height: 16),
              ],
            ],
          ),
          const Spacer(flex: 1),
          Column(
            children: [
              PrimaryButton(
                text: "Continue",
                onPressed: () => navigateToFindingAddressesPage(context),
              ),
              const SizedBox(height: 10),
              SecondaryButton(
                text: "Pick Another Council",
                onPressed:
                    () =>
                        pickedFromList
                            ? Navigator.of(context).pop()
                            : navigateToSelectCollectorPage(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
