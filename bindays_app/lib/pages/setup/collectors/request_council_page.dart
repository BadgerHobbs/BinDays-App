// External Imports
import 'dart:io';
import 'package:bindays_app/widgets/url_link.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher_string.dart';

// Internal Imports
import 'package:bindays_app/data/setup_state.dart';
import 'package:bindays_app/pages/safe_base_page.dart';
import 'package:bindays_app/widgets/primary_button.dart';
import 'package:bindays_app/widgets/scrollable_fill_column.dart';
import 'package:bindays_app/widgets/secondary_button.dart';

class RequestCouncilPage extends StatelessWidget {
  const RequestCouncilPage({super.key});

  String _getEmailUrl() {
    var subject = "BinDays Feedback";
    if (Platform.isIOS) {
      subject += " (iOS)";
    } else if (Platform.isAndroid) {
      subject += " (Android)";
    }
    final postcode = setupState.postcode ?? "Not set";
    final body =
        "[Please describe your issue or feedback here]\n\n---\n\nPostcode: $postcode";
    return "mailto:contact@bindays.app?subject=${Uri.encodeComponent(subject)}&body=${Uri.encodeComponent(body)}";
  }

  @override
  Widget build(BuildContext context) {
    return SafeBasePage(
      child: ScrollableFillColumn(
        children: [
          const Spacer(flex: 1),
          Flexible(
            flex: 2,
            child: Image.asset(
              'assets/illustrations/Construction_Worker_Two_Color.png',
            ),
          ),
          const SizedBox(height: 25),
          Text(
            "Request Council Support",
            style: TextStyle(
              fontSize: Theme.of(context).textTheme.headlineMedium!.fontSize,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              "Want your council added? Send its details using the form below.\n\nNew councils are added in spare time, so there's no set timeline.\n\nCode contributions are always welcome!",
              textAlign: TextAlign.left,
              style: TextStyle(
                fontSize: Theme.of(context).textTheme.bodyLarge!.fontSize,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const Spacer(flex: 1),
          Column(
            children: [
              UrlLink(
                text: "Send feedback to contact@bindays.app",
                url: _getEmailUrl(),
              ),
              const SizedBox(height: 10),
              PrimaryButton(
                text: "Request via Google Form",
                onPressed:
                    () =>
                        launchUrlString("https://forms.gle/vsr7rRadBDYDCRaT9"),
              ),
              const SizedBox(height: 10),
              SecondaryButton(
                text: "Request via GitHub",
                onPressed:
                    () => launchUrlString(
                      "https://github.com/BadgerHobbs/BinDays-API/issues/new?template=council-request.md",
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
