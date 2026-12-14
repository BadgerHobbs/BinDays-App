// Setup pages must stay usable with large text and on small screens (an
// iPhone SE with Display Zoom gives the app 320x568). Before they could scroll,
// their buttons were pushed off the bottom and users got stuck.

// External Imports
import 'dart:io';
import 'package:bindays_client/models/collector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// Internal Imports
import 'package:bindays_app/data/setup_state.dart';
import 'package:bindays_app/pages/setup/addresses/addresses_not_found_page.dart';
import 'package:bindays_app/pages/setup/collectors/collector_not_found_page.dart';
import 'package:bindays_app/pages/setup/collectors/collector_unsupported_page.dart';
import 'package:bindays_app/pages/setup/collectors/confirm_collector_page.dart';
import 'package:bindays_app/pages/setup/collectors/request_council_page.dart';
import 'package:bindays_app/pages/setup/enter_postcode_page.dart';
import 'package:bindays_app/pages/setup/how_it_works_page.dart';
import 'package:bindays_app/pages/setup/welcome_page.dart';
import 'package:bindays_app/widgets/primary_button.dart';
import 'package:bindays_app/widgets/secondary_button.dart';

final pages = <String, Widget Function()>{
  'Welcome': () => const WelcomePage(),
  'How it works': () => const HowItWorksPage(),
  'Enter postcode': () => const EnterPostcodePage(),
  'Confirm collector': () => const ConfirmCollectorPage(),
  'Collector not found': () => const CollectorNotFoundPage(),
  'Collector unsupported':
      () => const CollectorUnsupportedPage(
        collectorName: 'Royal Borough of Windsor and Maidenhead',
      ),
  'Request council': () => const RequestCouncilPage(),
  'Addresses not found': () => const AddressesNotFoundPage(),
};

const smallScreens = {
  'iPhone SE (Display Zoom)': Size(320, 568),
  'iPhone SE': Size(375, 667),
};

// Default, the largest standard iOS size, and the app's 2x cap.
const textScales = [1.0, 1.35, 2.0];

Future<void> pumpPage(
  WidgetTester tester,
  Widget page, {
  required Size size,
  required double textScale,
}) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = size;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(MaterialApp(home: page));
  await tester.pump(const Duration(milliseconds: 100));
}

// Tests render text in a placeholder font that is much wider than the real one,
// so load Roboto from the Flutter SDK to lay pages out as they are on Android.
Future<void> loadRoboto() async {
  final fonts =
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
  final loader = FontLoader('Roboto');
  for (final name in ['regular', 'medium', 'bold']) {
    final bytes = File('$fonts/roboto-$name.ttf').readAsBytes();
    loader.addFont(bytes.then(ByteData.sublistView));
  }
  await loader.load();
}

void main() {
  setUpAll(() async {
    await loadRoboto();

    setupState.postcode = 'SL6 1RF';
    setupState.collector = Collector(
      name: 'Royal Borough of Windsor and Maidenhead',
      websiteUrl: Uri.parse('https://www.rbwm.gov.uk'),
      govUkId: 'windsor-and-maidenhead',
      govUkUrl: Uri.parse('https://www.gov.uk'),
      version: 1,
    );
  });

  // Load the illustrations so they take their real size, as on a device.
  Future<void> precacheIllustrations(WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    final context = tester.element(find.byType(SizedBox));
    await tester.runAsync(() async {
      for (final file in Directory('assets/illustrations').listSync()) {
        await precacheImage(
          AssetImage(file.path.replaceAll('\\', '/')),
          context,
        );
      }
    });
  }

  for (final page in pages.entries) {
    for (final screen in smallScreens.entries) {
      for (final textScale in textScales) {
        testWidgets(
          '${page.key} buttons are reachable on ${screen.key} at ${textScale}x text',
          (tester) async {
            await precacheIllustrations(tester);
            await pumpPage(
              tester,
              page.value(),
              size: screen.value,
              textScale: textScale,
            );

            // Overflow errors fail the test on their own; check each button
            // (or the postcode field) can also be scrolled into view.
            final buttons = find.byWidgetPredicate(
              (widget) =>
                  widget is PrimaryButton ||
                  widget is SecondaryButton ||
                  widget is TextField,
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

  testWidgets('setup pages do not scroll at default text on a large phone', (
    tester,
  ) async {
    await precacheIllustrations(tester);
    for (final page in pages.entries) {
      await pumpPage(
        tester,
        page.value(),
        size: const Size(393, 852),
        textScale: 1.0,
      );

      final scrollable = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      expect(
        scrollable.position.maxScrollExtent,
        0,
        reason: '${page.key} should fit without scrolling',
      );
    }
  });
}
