// External Imports
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher_string.dart';

// Internal Imports
import 'package:bindays_app/extensions/address_extension.dart';
import 'package:bindays_app/misc/navigators.dart';
import 'package:bindays_app/pages/safe_base_page.dart';
import 'package:bindays_app/notifiers/global_notifiers.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  void initState() {
    super.initState();
    globalStateNotifier.addListener(() {
      setState(() {});
    });
  }

  @override
  void setState(fn) {
    if (mounted) {
      super.setState(fn);
    }
  }

  String _getEmailUrl() {
    var subject = "BinDays Feedback";
    if (Platform.isIOS) {
      subject += " (iOS)";
    } else if (Platform.isAndroid) {
      subject += " (Android)";
    }
    final collector = globalStateNotifier.collector?.name ?? "Not set";
    final address =
        globalStateNotifier.address?.toFormattedString() ?? "Not set";
    final body =
        "[Please describe your issue or feedback here]\n\n---\n\nCollector: $collector\nAddress: $address";
    return "mailto:contact@bindays.app?subject=${Uri.encodeComponent(subject)}&body=${Uri.encodeComponent(body)}";
  }

  /// Gets how many council notices the user hasn't read yet.
  String _getUnreadNoticesText() {
    final count = globalStateNotifier.allShownNotices.length;
    return switch (count) {
      0 => "You have none to read.",
      1 => "You have 1 to read.",
      _ => "You have $count to read.",
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Settings")),
      body: SafeBasePage(
        child: ListView(
          children: [
            Text('General', style: Theme.of(context).textTheme.titleMedium),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Manage Addresses'),
              subtitle: Text(
                "Add, rename, remove, and switch between your saved addresses. "
                "You have ${globalStateNotifier.locations.length} saved.",
              ),
              onTap: () => navigateToManageAddressesPage(context),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Manage Notifications'),
              subtitle: const Text(
                'Configure notifications for upcoming bin collections. The '
                'schedule applies to all of your saved addresses.',
              ),
              onTap: () => navigateToNotificationsPage(context),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Council Notices'),
              subtitle: Text(
                'Read what your councils say about collection changes, such '
                'as at Christmas. ${_getUnreadNoticesText()}',
              ),
              onTap: () => navigateToCouncilNoticesPage(context),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: globalStateNotifier.isDarkMode,
              onChanged: (val) => globalStateNotifier.setIsDarkMode(val),
              title: const Text('Dark Mode'),
              subtitle: const Text(
                'Enable a dark theme across the application.',
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: globalStateNotifier.showBinTypeIcons,
              onChanged: (val) => globalStateNotifier.setShowBinTypeIcons(val),
              title: const Text('Show Bin Type Icons'),
              subtitle: const Text(
                'Show bin type icons instead of the default icon.',
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: globalStateNotifier.groupByBin,
              onChanged: (val) => globalStateNotifier.setGroupByBin(val),
              title: const Text('Group by Bin'),
              subtitle: const Text(
                'Show each bin\'s next collection date, when only one date '
                'per bin is shown.',
              ),
            ),
            const SizedBox(height: 20),
            Text('Source Code', style: Theme.of(context).textTheme.titleMedium),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('App Source Code'),
              subtitle: const Text(
                'Explore the Flutter app code on GitHub. Report app bugs or suggest features here.',
              ),
              onTap:
                  () => launchUrlString(
                    "https://github.com/BadgerHobbs/BinDays-App",
                  ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('API Source Code'),
              subtitle: const Text(
                'View the back-end API code on GitHub. This service fetches bin collection data from councils/collectors.',
              ),
              onTap:
                  () => launchUrlString(
                    "https://github.com/BadgerHobbs/BinDays-API",
                  ),
            ),
            const SizedBox(height: 20),
            Text(
              'Help & Support',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Troubleshoot an Issue'),
              subtitle: const Text(
                'Find answers to common problems or get in touch.',
              ),
              onTap: () => navigateToTroubleshootingPage(context),
            ),
            const SizedBox(height: 20),
            Text(
              'Feedback',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Leave a Tip'),
              subtitle: const Text(
                'Enjoying the app? Leave a tip if you\'d like to support development.',
              ),
              onTap:
                  () => launchUrlString(
                    "https://www.buymeacoffee.com/badgerhobbs",
                    mode: LaunchMode.externalApplication,
                  ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Rate This App'),
              subtitle: const Text(
                'Enjoying the app? Take a moment to rate it on the store.',
              ),
              onTap:
                  () => launchUrlString(
                    Platform.isIOS
                        ? "https://apps.apple.com/gb/app/bindays/id1602874224?platform=iphone"
                        : "https://play.google.com/store/apps/details?id=com.bindays.app.release",
                  ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Send Feedback'),
              subtitle: const Text(
                'Have other feedback or questions? Send us an email directly at contact@bindays.app.',
              ),
              onTap: () => launchUrlString(_getEmailUrl()),
            ),
            const SizedBox(height: 20),
            Text(
              'Legal & Policies',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Privacy Policy'),
              subtitle: const Text('View the app\'s privacy policy.'),
              onTap:
                  () => launchUrlString(
                    "https://bindays.app/privacy-policy.html",
                  ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Terms & Conditions'),
              subtitle: const Text('View the app\'s terms and conditions.'),
              onTap:
                  () => launchUrlString(
                    Platform.isIOS
                        ? "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/"
                        : "https://bindays.app/terms-and-conditions.html",
                  ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
