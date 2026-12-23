// Setup can run while an address is already saved, either to add another or to
// re-select one whose council has changed. It must use the council being set
// up as it is now, not the saved one.

// External Imports
import 'package:bindays_client/client.dart';
import 'package:bindays_client/models/address.dart';
import 'package:bindays_client/models/bin_days_result.dart';
import 'package:bindays_client/models/collector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications_platform_interface/flutter_local_notifications_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Internal Imports
import 'package:bindays_app/client/bindays_client.dart';
import 'package:bindays_app/client/client_with_retry.dart';
import 'package:bindays_app/data/models/saved_location.dart';
import 'package:bindays_app/data/setup_state.dart';
import 'package:bindays_app/data/shared_preferences_manager.dart';
import 'package:bindays_app/notifiers/global_notifiers.dart';
import 'package:bindays_app/pages/setup/addresses/addresses_not_found_page.dart';
import 'package:bindays_app/pages/troubleshooting_page.dart';
import 'package:bindays_app/widgets/bin_days/collector_outdated_body.dart';
import 'large_text_setup_pages_test.dart' show loadRoboto, pumpPage;

Collector _collector(String name, {int version = 1}) => Collector(
  name: name,
  websiteUrl: Uri.parse('https://www.example.gov.uk'),
  govUkId: name.toLowerCase(),
  govUkUrl: Uri.parse('https://www.gov.uk'),
  version: version,
);

Address _address(String uid) => Address(
  property: '12',
  street: 'Oak Street',
  postcode: 'LS1 1AA',
  uid: uid,
);

/// An API whose Leeds collector is now version 2.
class _FakeClient extends ClientWithRetry {
  _FakeClient() : super(Client(Uri.parse('https://api.example')));

  @override
  Future<List<Collector>> getCollectors({int retryCount = 1}) async => [
    _collector('Stroud'),
    _collector('Leeds', version: 2),
  ];

  @override
  Future<List<Address>> getAddresses(
    Collector collector,
    String postcode, {
    int retryCount = 1,
  }) async => [_address('new-uid')];

  @override
  Future<BinDaysResult> getBinDaysResult(
    Collector collector,
    Address address, {
    int retryCount = 1,
  }) async => const BinDaysResult(binDays: []);
}

/// Notifications platform that does nothing, as tests have no real plugin.
class _FakeNotificationsPlatform extends FlutterLocalNotificationsPlatform
    with MockPlatformInterfaceMixin {
  @override
  Future<List<PendingNotificationRequest>> pendingNotificationRequests() async {
    return <PendingNotificationRequest>[];
  }

  @override
  Future<void> cancel(int id) async {}

  @override
  Future<void> cancelAll() async {}
}

void main() {
  late SavedLocation saved;

  setUpAll(() async {
    FlutterLocalNotificationsPlatform.instance = _FakeNotificationsPlatform();
    binDaysClient = _FakeClient();
    await loadRoboto();
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SharedPreferencesManager.loadSharedPreferences();
    globalStateNotifier.reload();
    for (final location in globalStateNotifier.locations) {
      await globalStateNotifier.removeLocation(location.id);
    }
    saved = SavedLocation(
      collector: _collector('Leeds'),
      address: _address('old-uid'),
    );
    await globalStateNotifier.addLocation(saved);
  });

  testWidgets('re-selecting an address saves the current collector version', (
    tester,
  ) async {
    await pumpPage(
      tester,
      Scaffold(body: CollectorOutdatedBody(location: saved)),
      size: const Size(393, 852),
      textScale: 1.0,
    );

    await tester.tap(find.text('Re-select Address'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ListTile));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm Selection'));
    await tester.pumpAndSettle();

    final location = SharedPreferencesManager.getLocations()!.single;
    expect(location.id, saved.id);
    expect(location.address.uid, 'new-uid');
    expect(location.collector.name, 'Leeds');
    expect(location.collector.version, 2);
  });

  for (final (description, page, council, otherCouncil, detail) in [
    (
      'during setup names the council being set up',
      const AddressesNotFoundPage(),
      'Stroud',
      'Leeds',
      'Postcode entered: GL5 1AA',
    ),
    (
      'after abandoning setup names the saved council',
      const TroubleshootingPage(),
      'Leeds',
      'Stroud',
      'LS1 1AA',
    ),
  ]) {
    testWidgets('a report $description', (tester) async {
      String? url;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/url_launcher'),
        (call) async {
          url = (call.arguments as Map)['url'] as String;
          return true;
        },
      );
      setupState.reset();
      setupState.collector = _collector('Stroud');
      setupState.postcode = 'GL5 1AA';
      await pumpPage(tester, page, size: const Size(393, 852), textScale: 1.0);

      final troubleshootingLink = find.textContaining('Having trouble?');
      if (page is AddressesNotFoundPage) {
        await tester.tap(troubleshootingLink);
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text("Can't find my address"));
      await tester.pumpAndSettle();
      expect(
        find.textContaining("your address is on $council's website"),
        findsOneWidget,
      );
      await tester.tap(find.text("Yes, it's there"));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'It is number 12');
      await tester.pump();
      await tester.tap(find.text('Send an Email'));
      await tester.pump();

      final email = Uri.decodeComponent(url!);
      expect(email, contains('Collector: $council\n'));
      expect(email, contains(detail));
      expect(email, isNot(contains(otherCouncil)));
    });
  }
}
