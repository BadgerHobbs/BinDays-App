// External Imports
import 'package:bindays_client/models/collector.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher_string.dart';

// Internal Imports
import 'package:bindays_app/data/holiday_warnings.dart';

/// Warns that the council lists collections on [holidays], which councils
/// often move without updating their online calendar, and links to the
/// council's website.
class HolidayWarningBanner extends StatelessWidget {
  final Collector collector;
  final List<String> holidays;

  const HolidayWarningBanner({
    super.key,
    required this.collector,
    required this.holidays,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(15, 15, 15, 5),
      decoration: BoxDecoration(
        color: colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 5,
        children: [
          Row(
            spacing: 8,
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: colorScheme.onErrorContainer,
              ),
              Expanded(
                child: Text(
                  "Check Your Bank Holiday Bin Days",
                  style: TextStyle(
                    fontSize: Theme.of(context).textTheme.bodyLarge!.fontSize,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onErrorContainer,
                  ),
                ),
              ),
            ],
          ),
          Text(
            HolidayWarnings.bannerText(collector.name, holidays),
            style: TextStyle(
              fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize,
              color: colorScheme.onErrorContainer,
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed:
                  () => launchUrlString(
                    collector.websiteUrl.toString(),
                    mode: LaunchMode.externalApplication,
                  ),
              child: Text(
                "Visit Council Website",
                style: TextStyle(
                  color: colorScheme.onErrorContainer,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
