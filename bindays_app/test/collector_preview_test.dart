// Councils in preview must say so during setup and on the bin days screen, and
// stop once the preview ends. Councils saved before previews existed, or sent
// by an API without them, must keep working and not show as in preview.

// External Imports
import 'dart:convert';
import 'package:bindays_client/client.dart';
import 'package:bindays_client/models/address.dart';
import 'package:bindays_client/models/bin.dart';
import 'package:bindays_client/models/bin_day.dart';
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
import 'package:bindays_app/data/location_refresh_service.dart';
import 'package:bindays_app/data/models/saved_location.dart';
import 'package:bindays_app/data/setup_state.dart';
import 'package:bindays_app/data/shared_preferences_manager.dart';
import 'package:bindays_app/extensions/collector_extension.dart';
import 'package:bindays_app/misc/issue_type.dart';
import 'package:bindays_app/notifiers/global_notifiers.dart';
import 'package:bindays_app/pages/collector_preview_page.dart';
import 'package:bindays_app/pages/report_issue_page.dart';
import 'package:bindays_app/pages/setup/addresses/select_address_page.dart';
import 'package:bindays_app/pages/setup/collectors/confirm_collector_page.dart';
import 'package:bindays_app/pages/setup/collectors/select_collector_page.dart';
import 'package:bindays_app/pages/verify_council_page.dart';
import 'package:bindays_app/widgets/bin_days/location_bin_days_view.dart';
import 'package:bindays_app/widgets/collector_preview/collector_preview_banner.dart';
import 'package:bindays_app/widgets/collector_preview/collector_preview_message.dart';
import 'package:bindays_app/widgets/primary_button.dart';
import 'package:bindays_app/widgets/secondary_button.dart';
import 'package:bindays_app/widgets/select_collector/select_collector_list.dart';
import 'package:bindays_app/widgets/url_link.dart';
import 'large_text_setup_pages_test.dart'
    show loadRoboto, pumpPage, smallScreens, textScales;

/// Gets the date [days] from today as the client parses it, at UTC midnight.
DateTime _daysFromToday(int days) {
  final now = DateTime.now();
  return DateTime.utc(now.year, now.month, now.day + days);
}

Collector _collector({DateTime? previewUntil}) => Collector(
  name: 'Royal Borough of Windsor and Maidenhead',
  websiteUrl: Uri.parse('https://www.example.gov.uk'),
  govUkId: 'example',
  govUkUrl: Uri.parse('https://www.gov.uk'),
  // Not the default, so losing it when the collector is copied fails a test.
  version: 3,
  previewUntil: previewUntil,
);

const _address = Address(
  property: '12',
  street: 'Oak Street',
  postcode: 'AB1 2CD',
  uid: '1',
);

SavedLocation _location({DateTime? previewUntil, bool hasBinDays = true}) =>
    SavedLocation(
      id: 'loc-1',
      collector: _collector(previewUntil: previewUntil),
      address: _address,
      binDays: [
        if (hasBinDays)
          BinDay(
            date: _daysFromToday(2),
            address: _address,
            bins: const [
              Bin(name: 'General Waste', colour: 'Black', keys: ['Black Bin']),
            ],
          ),
      ],
      lastRefresh: DateTime.now(),
    );

/// Returns [result] without calling the API.
class _FakeClient extends ClientWithRetry {
  BinDaysResult result = const BinDaysResult(binDays: []);

  _FakeClient() : super(Client(Uri.parse('https://api.example')));

  @override
  Future<BinDaysResult> getBinDaysResult(
    Collector collector,
    Address address, {
    int retryCount = 1,
  }) async => result;

  @override
  Future<List<Collector>> getCollectors({int retryCount = 1}) async => [
    _collector(previewUntil: _daysFromToday(30)),
    Collector(
      name: 'Hull City Council',
      websiteUrl: Uri.parse('https://www.example.gov.uk'),
      govUkId: 'hull',
      govUkUrl: Uri.parse('https://www.gov.uk'),
    ),
  ];

  @override
  Future<List<Address>> getAddresses(
    Collector collector,
    String postcode, {
    int retryCount = 1,
  }) async => [_address];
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

Future<void> _showBinDays(WidgetTester tester, SavedLocation location) async {
  SharedPreferences.setMockInitialValues({});
  await SharedPreferencesManager.loadSharedPreferences();
  globalStateNotifier.reload();
  for (final saved in globalStateNotifier.locations) {
    await globalStateNotifier.removeLocation(saved.id);
  }
  await globalStateNotifier.addLocation(location);
  await pumpPage(
    tester,
    LocationBinDaysView(locationId: location.id),
    size: smallScreens.values.first,
    textScale: 2.0,
  );
  await tester.pumpAndSettle();
}

void main() {
  final client = _FakeClient();

  setUpAll(() async {
    FlutterLocalNotificationsPlatform.instance = _FakeNotificationsPlatform();
    binDaysClient = client;
    await loadRoboto();
  });

  group('isPreview', () {
    test('ends after the last day', () {
      expect(_collector(previewUntil: _daysFromToday(1)).isPreview, isTrue);
      expect(_collector(previewUntil: _daysFromToday(0)).isPreview, isTrue);
      expect(_collector(previewUntil: _daysFromToday(-1)).isPreview, isFalse);
    });

    test('is false without a preview date', () {
      expect(_collector().isPreview, isFalse);
    });
  });

  group('SavedLocation', () {
    test('keeps the preview date', () {
      final restored = SavedLocation.fromJson(
        jsonDecode(
          jsonEncode(_location(previewUntil: _daysFromToday(30)).toJson()),
        ),
      );

      expect(restored.collector.previewUntil, _daysFromToday(30));
    });

    test('loads an address saved before previews existed', () {
      final json = jsonDecode(jsonEncode(_location().toJson()));
      (json['collector'] as Map<String, dynamic>).remove('previewUntil');

      final restored = SavedLocation.fromJson(json);

      expect(restored.collector.isPreview, isFalse);
      expect(restored.binDays, hasLength(1));
    });
  });

  group('refresh', () {
    // The last case is also what an API without previews returns.
    for (final (description, saved, returned, expected) in [
      ('starts a preview', null, _daysFromToday(30), true),
      ('extends a preview', _daysFromToday(-1), _daysFromToday(30), true),
      ('ends a preview early', _daysFromToday(30), _daysFromToday(-1), false),
      ('ends a preview without a date', _daysFromToday(30), null, false),
    ]) {
      testWidgets('$description on a saved address', (tester) async {
        final location = _location(previewUntil: saved);
        await _showBinDays(tester, location);
        client.result = BinDaysResult(
          binDays: location.binDays!,
          previewUntil: returned,
        );

        await LocationRefreshService.refreshLocation(location);
        await tester.pumpAndSettle();

        expect(
          find.byType(CollectorPreviewBanner),
          expected ? findsOneWidget : findsNothing,
        );
        final persisted = SharedPreferencesManager.getLocations()!.single;
        expect(persisted.collector.previewUntil, returned);
        expect(
          persisted.collector.toJson()..remove('previewUntil'),
          _collector().toJson()..remove('previewUntil'),
        );
      });
    }

    testWidgets('keeps the preview when it fails', (tester) async {
      final location = _location(previewUntil: _daysFromToday(30));
      await _showBinDays(tester, location);

      await globalStateNotifier.applyRefreshResult(
        location.id,
        status: LocationStatus.outdated,
      );

      expect(globalStateNotifier.collector!.isPreview, isTrue);
    });
  });

  group('confirm council page', () {
    for (final (previewUntil, matcher) in [
      (_daysFromToday(30), findsOneWidget),
      (_daysFromToday(-1), findsNothing),
      (null, findsNothing),
    ]) {
      testWidgets('with preview date $previewUntil', (tester) async {
        setupState.collector = _collector(previewUntil: previewUntil);
        await pumpPage(
          tester,
          const ConfirmCollectorPage(),
          size: const Size(393, 852),
          textScale: 1.0,
        );

        expect(find.byType(CollectorPreviewMessage), matcher);
      });
    }
  });

  testWidgets('council list labels only councils in preview', (tester) async {
    await pumpPage(
      tester,
      Scaffold(
        body: SelectCollectorList(
          collectors: [
            _collector(previewUntil: _daysFromToday(30)),
            _collector(previewUntil: _daysFromToday(-1)),
            _collector(),
          ],
          selectedCollector: null,
          onCollectorSelected: (_) {},
        ),
      ),
      size: smallScreens.values.first,
      textScale: 2.0,
    );

    expect(find.byType(ListTile), findsNWidgets(3));
    expect(find.text('Preview'), findsOneWidget);
  });

  for (final (council, isPreview) in [
    ('Royal Borough of Windsor and Maidenhead', true),
    ('Hull City Council', false),
  ]) {
    testWidgets('picking $council from the list', (tester) async {
      setupState.postcode = 'AB1 2CD';
      await pumpPage(
        tester,
        const SelectCollectorPage(),
        size: const Size(393, 852),
        textScale: 1.0,
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text(council));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm Selection'));
      await tester.pumpAndSettle();

      expect(
        find.byType(CollectorPreviewMessage),
        isPreview ? findsOneWidget : findsNothing,
      );
      if (isPreview) {
        expect(find.textContaining('You picked $council.'), findsOneWidget);
        await tester.tap(find.text('Pick Another Council'));
        await tester.pumpAndSettle();
        expect(find.text('Confirm Selection'), findsOneWidget);
        await tester.tap(find.text('Confirm Selection'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();
      }
      expect(find.byType(SelectAddressPage), findsOneWidget);
    });
  }

  for (final (previewUntil, title, button) in [
    (_daysFromToday(30), 'Thanks for Checking', 'Report to BinDays'),
    (_daysFromToday(-1), 'Contact Your Council', 'Report to BinDays Anyway'),
  ]) {
    testWidgets('matching the website leads to "$title"', (tester) async {
      await _showBinDays(tester, _location(previewUntil: previewUntil));
      await pumpPage(
        tester,
        const VerifyCouncilPage(issueType: IssueType.incorrectOrMissingBins),
        size: smallScreens.values.first,
        textScale: 2.0,
      );

      await tester.ensureVisible(find.text('Yes, the same'));
      await tester.tap(find.text('Yes, the same'));
      await tester.pumpAndSettle();

      expect(find.text(title), findsOneWidget);
      expect(find.text(button), findsOneWidget);
      expect(
        find.textContaining('needs to fix this one'),
        title == 'Contact Your Council' ? findsOneWidget : findsNothing,
      );
    });
  }

  for (final (previewUntil, expected) in [
    (_daysFromToday(30), 'Preview: Yes'),
    (null, 'Preview: No'),
  ]) {
    testWidgets('report email says "$expected"', (tester) async {
      String? url;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/url_launcher'),
        (call) async {
          url = (call.arguments as Map)['url'] as String;
          return true;
        },
      );
      await _showBinDays(tester, _location(previewUntil: previewUntil));
      await pumpPage(
        tester,
        const ReportIssuePage(issueType: IssueType.incorrectOrMissingBins),
        size: const Size(393, 852),
        textScale: 1.0,
      );

      await tester.enterText(find.byType(TextField), 'The caddy is brown');
      await tester.pump();
      await tester.tap(find.text('Send an Email'));
      await tester.pump();

      expect(Uri.decodeComponent(url!), contains('\n$expected\n'));
    });
  }

  for (final (previewUntil, matcher) in [
    (_daysFromToday(30), isNot(contains('requestReview'))),
    (_daysFromToday(-1), contains('requestReview')),
  ]) {
    testWidgets('store review with preview date $previewUntil', (tester) async {
      final calls = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('dev.britannio.in_app_review'),
        (call) async {
          calls.add(call.method);
          return true;
        },
      );
      await _showBinDays(tester, _location(previewUntil: previewUntil));
      await SharedPreferencesManager.setRequestReviewAfter(DateTime(2020));

      // Reopening the screen checks whether a review is due
      await tester.pumpWidget(const SizedBox());
      await pumpPage(
        tester,
        const LocationBinDaysView(locationId: 'loc-1'),
        size: const Size(393, 852),
        textScale: 1.0,
      );
      await tester.pumpAndSettle();

      expect(calls, matcher);
    });
  }

  testWidgets('preview page only asks to compare bins if there are some', (
    tester,
  ) async {
    for (final hasBinDays in [true, false]) {
      await pumpPage(
        tester,
        CollectorPreviewPage(
          location: _location(
            previewUntil: _daysFromToday(30),
            hasBinDays: hasBinDays,
          ),
        ),
        size: const Size(393, 852),
        textScale: 1.0,
      );

      expect(find.textContaining('there could be mistakes'), findsOneWidget);
      expect(
        find.textContaining('If it all matches'),
        hasBinDays ? findsOneWidget : findsNothing,
      );
      expect(
        find.textContaining("We couldn't find any collections"),
        hasBinDays ? findsNothing : findsOneWidget,
      );
    }
  });

  testWidgets('banner and website link are usable with a screen reader', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final location = _location(previewUntil: _daysFromToday(30));
    await _showBinDays(tester, location);
    expect(
      tester.getSemantics(find.text('This council is in preview')),
      isSemantics(
        label: 'This council is in preview',
        isButton: true,
        hasTapAction: true,
      ),
    );

    await pumpPage(
      tester,
      CollectorPreviewPage(location: location),
      size: const Size(393, 852),
      textScale: 1.0,
    );
    expect(
      tester.getSemantics(find.text('Visit council website')),
      isSemantics(
        label: 'Visit council website',
        isLink: true,
        hasTapAction: true,
      ),
    );
    expect(tester.getSize(find.byType(UrlLink)).height, 48);
    semantics.dispose();
  });

  group('bin days screen', () {
    testWidgets('shows the banner until the preview ends', (tester) async {
      await _showBinDays(tester, _location(previewUntil: _daysFromToday(0)));
      expect(find.byType(CollectorPreviewBanner), findsOneWidget);

      await _showBinDays(tester, _location(previewUntil: _daysFromToday(-1)));
      expect(find.byType(CollectorPreviewBanner), findsNothing);

      await _showBinDays(tester, _location());
      expect(find.byType(CollectorPreviewBanner), findsNothing);
    });

    for (final (hasBinDays, issueType) in [
      (true, IssueType.incorrectOrMissingBins),
      (false, IssueType.noBinCollectionsFound),
    ]) {
      testWidgets('reports ${issueType.name} from the banner', (tester) async {
        client.result = BinDaysResult(
          binDays: const [],
          previewUntil: _daysFromToday(30),
        );
        await _showBinDays(
          tester,
          _location(previewUntil: _daysFromToday(30), hasBinDays: hasBinDays),
        );

        await tester.tap(find.byType(CollectorPreviewBanner));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text("Report a Problem"));
        await tester.tap(find.text("Report a Problem"));
        await tester.pumpAndSettle();

        final page = tester.widget<VerifyCouncilPage>(
          find.byType(VerifyCouncilPage),
        );
        expect(page.issueType, issueType);
      });
    }
  });

  for (final page
      in {
        'Confirm collector': () => const ConfirmCollectorPage(),
        'Confirm picked collector':
            () => const ConfirmCollectorPage(pickedFromList: true),
        'Preview':
            () => CollectorPreviewPage(
              location: _location(previewUntil: _daysFromToday(30)),
            ),
      }.entries) {
    for (final screen in smallScreens.entries) {
      for (final textScale in textScales) {
        testWidgets(
          '${page.key} buttons are reachable on ${screen.key} at ${textScale}x text',
          (tester) async {
            setupState.collector = _collector(previewUntil: _daysFromToday(30));
            await pumpPage(
              tester,
              page.value(),
              size: screen.value,
              textScale: textScale,
            );

            final buttons = find.byWidgetPredicate(
              (widget) => widget is PrimaryButton || widget is SecondaryButton,
            );
            expect(buttons, findsWidgets);
            for (final button in buttons.evaluate().toList()) {
              final finder = find.byWidget(button.widget);
              await tester.ensureVisible(finder);
              await tester.pump();
              final rect = tester.getRect(finder);
              expect(rect.top, greaterThanOrEqualTo(0));
              expect(rect.bottom, lessThanOrEqualTo(screen.value.height));
            }
          },
        );
      }
    }
  }
}
