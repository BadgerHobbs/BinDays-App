// External Imports
import 'package:bindays_client/models/address.dart';
import 'package:bindays_client/models/bin.dart';
import 'package:bindays_client/models/bin_day.dart';
import 'package:bindays_client/models/collector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Internal Imports
import 'package:bindays_app/data/models/bin_group.dart';
import 'package:bindays_app/widgets/bin_days/bin_day_list_group.dart';
import 'package:bindays_app/widgets/bin_days/bin_group_list_item.dart';
import 'package:bindays_app/widgets/bin_days/holiday_warning_banner.dart';

const _bin = Bin(
  name: 'Garden Waste and Food Waste',
  colour: 'green',
  type: 'Bin',
  keys: ['garden'],
);

final _collector = Collector(
  name: 'North Tyneside Council',
  websiteUrl: Uri.parse('https://example.com'),
  govUkId: 'north-tyneside',
  govUkUrl: Uri.parse('https://gov.uk/north-tyneside'),
  version: 1,
);

/// Pumps [child] in a page. Wide, because the test font's square glyphs make
/// dates far wider than on a device.
Future<void> _pump(WidgetTester tester, Widget child) async {
  await tester.binding.setSurfaceSize(const Size(800, 800));
  addTearDown(() => tester.binding.setSurfaceSize(null));

  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Padding(padding: const EdgeInsets.all(25), child: child),
      ),
    ),
  );
}

void main() {
  testWidgets('a bin day on a holiday shows a badge naming it', (tester) async {
    await _pump(
      tester,
      BinDayListGroup(
        binDay: BinDay(
          date: DateTime.utc(2026, 12, 25),
          address: const Address(uid: 'uid-1'),
          bins: const [_bin],
          holiday: 'Christmas Day',
        ),
      ),
    );

    expect(find.text('Christmas Day'), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
  });

  testWidgets('a bin day on no holiday shows no badge', (tester) async {
    await _pump(
      tester,
      BinDayListGroup(
        binDay: BinDay(
          date: DateTime.utc(2026, 12, 18),
          address: const Address(uid: 'uid-1'),
          bins: const [_bin],
        ),
      ),
    );

    expect(find.byIcon(Icons.warning_amber_rounded), findsNothing);
  });

  testWidgets('a grouped bin next collected on a holiday shows a warning '
      'icon', (tester) async {
    await _pump(
      tester,
      BinGroupListItem(
        binGroup: BinGroup(
          bin: _bin,
          nextDate: DateTime.utc(2026, 12, 25),
          holiday: 'Christmas Day',
        ),
      ),
    );

    expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
  });

  testWidgets('the banner names the council and the holidays', (tester) async {
    await _pump(
      tester,
      HolidayWarningBanner(
        collector: _collector,
        holidays: const ['Christmas Day', "New Year's Day"],
      ),
    );

    expect(
      find.textContaining(
        "North Tyneside Council lists collections on Christmas Day and New "
        "Year's Day",
      ),
      findsOneWidget,
    );
    expect(find.text('Visit Council Website'), findsOneWidget);
  });
}
