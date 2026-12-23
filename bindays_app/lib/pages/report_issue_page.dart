// External Imports
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher_string.dart';

// Internal Imports
import 'package:bindays_app/data/setup_state.dart';
import 'package:bindays_app/extensions/address_extension.dart';
import 'package:bindays_app/extensions/collector_extension.dart';
import 'package:bindays_app/misc/council_check.dart';
import 'package:bindays_app/misc/issue_type.dart';
import 'package:bindays_app/notifiers/global_notifiers.dart';
import 'package:bindays_app/pages/safe_base_page.dart';
import 'package:bindays_app/widgets/primary_button.dart';
import 'package:bindays_app/widgets/secondary_button.dart';
import 'package:bindays_app/widgets/text_input.dart';

class ReportIssuePage extends StatefulWidget {
  final IssueType issueType;

  /// What the user saw on their council's website, or null if they weren't
  /// asked.
  final CouncilCheck? councilCheck;

  const ReportIssuePage({
    super.key,
    required this.issueType,
    this.councilCheck,
  });

  @override
  State<ReportIssuePage> createState() => _ReportIssuePageState();
}

class _ReportIssuePageState extends State<ReportIssuePage> {
  final TextEditingController _descriptionController = TextEditingController();

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  String _getEmailUrl(BuildContext context, String description) {
    var subject = "BinDays Issue Report";
    final platform = Theme.of(context).platform;
    if (platform == TargetPlatform.iOS) {
      subject += " (iOS)";
    } else if (platform == TargetPlatform.android) {
      subject += " (Android)";
    }
    final issue = widget.issueType.displayName;
    final collector = troubleshootingCollector;
    final address = globalStateNotifier.address?.toFormattedString();
    final collectionsShown = globalStateNotifier.binDays?.length ?? 0;
    final lastRefresh = globalStateNotifier.lastRefresh;
    final lastRefreshed = lastRefresh != null
        ? DateFormat("dd/MM/yyyy HH:mm").format(lastRefresh)
        : "Never";
    final body =
        "${description.trim()}\n\n---\n\n"
        "Issue: $issue\n"
        "Council website: ${widget.councilCheck?.displayName ?? "N/A"}\n"
        "Collector: ${collector?.name ?? "Not set"}\n"
        "Collector version: ${collector?.version ?? "Not set"}\n"
        "Preview: ${collector?.isPreview ?? false ? "Yes" : "No"}\n"
        "Address: ${address ?? "Not set"}\n"
        // Without an address, the postcode from setup is the only clue to
        // where the user lives.
        "${address == null ? "Postcode entered: ${setupState.postcode ?? "Not set"}\n" : ""}"
        "Collections shown: $collectionsShown\n"
        "Last refreshed: $lastRefreshed";
    return "mailto:contact@bindays.app?subject=${Uri.encodeComponent(subject)}&body=${Uri.encodeComponent(body)}";
  }

  Future<void> _launchUrl(BuildContext context, String urlString) async {
    try {
      final launched = await launchUrlString(urlString);
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open link')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open link')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Report an Issue")),
      body: SafeBasePage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextInput(
                      controller: _descriptionController,
                      hintText: widget.issueType == IssueType.somethingElse
                          ? "Describe what's wrong."
                          : "Describe what's wrong, and what ${troubleshootingCouncilName()}'s website shows.",
                      keyboardType: TextInputType.multiline,
                      textCapitalization: TextCapitalization.sentences,
                      textAlign: TextAlign.start,
                      minLines: 6,
                      maxLines: 12,
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              text: "Send an Email",
              enabled: _descriptionController.text.trim().isNotEmpty,
              onPressed: () => _launchUrl(
                context,
                _getEmailUrl(context, _descriptionController.text),
              ),
            ),
            const SizedBox(height: 10),
            SecondaryButton(
              text: "Open a GitHub Issue",
              onPressed: () => _launchUrl(
                context,
                "https://github.com/BadgerHobbs/BinDays-App/issues/new",
              ),
            ),
          ],
        ),
      ),
    );
  }
}
