// External Imports
import 'package:bindays_client/models/address.dart';
import 'package:bindays_client/models/bin.dart';
import 'package:bindays_client/models/bin_day.dart';
import 'package:flutter_test/flutter_test.dart';

// Internal Imports
import 'package:bindays_app/data/holiday_warnings.dart';
import 'package:bindays_app/data/models/bin_group.dart';

const _bin = Bin(name: 'Recycling', colour: 'green', keys: ['recycling']);

BinDay _binDay(int year, int month, int day, [String? holiday]) {
  return BinDay(
    date: DateTime.utc(year, month, day),
    address: const Address(postcode: 'NE29 0AA', uid: 'uid-1'),
    bins: const [_bin],
    holiday: holiday,
  );
}

void main() {
  final binDays = [
    _binDay(2026, 12, 18),
    _binDay(2027, 1, 1, "New Year's Day"),
    _binDay(2026, 12, 25, 'Christmas Day'),
    _binDay(2027, 1, 8),
    _binDay(2027, 12, 31),
  ];

  group('join', () {
    test('joins holidays with commas and a final "and"', () {
      expect(HolidayWarnings.join(['Christmas Day']), 'Christmas Day');
      expect(
        HolidayWarnings.join(['Christmas Day', "New Year's Day"]),
        "Christmas Day and New Year's Day",
      );
      expect(
        HolidayWarnings.join(['Christmas Day', 'Boxing Day', "New Year's Day"]),
        "Christmas Day, Boxing Day and New Year's Day",
      );
    });
  });

  group('nextHeadsUp', () {
    test('is a week before the first holiday bin day and covers the festive '
        'period', () {
      final headsUp = HolidayWarnings.nextHeadsUp(
        binDays,
        DateTime(2026, 12, 1),
        18,
        30,
      );

      expect(headsUp!.dateTime, DateTime(2026, 12, 18, 18, 30));
      expect(headsUp.holidays, ['Christmas Day', "New Year's Day"]);
    });

    test('moves on to the next holiday bin day once a heads-up has passed', () {
      final headsUp = HolidayWarnings.nextHeadsUp(
        binDays,
        DateTime(2026, 12, 18, 19),
        18,
        30,
      );

      expect(headsUp!.dateTime, DateTime(2026, 12, 25, 18, 30));
      expect(headsUp.holidays, ["New Year's Day"]);
    });

    test('does not cover bank holiday bin days outside the holiday period', () {
      final headsUp = HolidayWarnings.nextHeadsUp(
        [
          _binDay(2026, 12, 25, 'Christmas Day'),
          _binDay(2027, 12, 25, 'Christmas Day'),
          _binDay(2028, 1, 1, "New Year's Day"),
        ],
        DateTime(2026, 12, 1),
        18,
        30,
      );

      expect(headsUp!.holidays, ['Christmas Day']);
    });

    test('is null when no future bin day is on a holiday', () {
      expect(
        HolidayWarnings.nextHeadsUp(binDays, DateTime(2026, 12, 26), 18, 30),
        isNull,
      );
      expect(
        HolidayWarnings.nextHeadsUp(
          [_binDay(2026, 12, 18)],
          DateTime(2026, 12, 1),
          18,
          30,
        ),
        isNull,
      );
    });
  });

  group('bannerHolidays', () {
    test('includes bank holiday bin days within the banner window', () {
      expect(HolidayWarnings.bannerHolidays(binDays, DateTime(2026, 12, 20)), [
        'Christmas Day',
        "New Year's Day",
      ]);
      expect(
        HolidayWarnings.bannerHolidays(binDays, DateTime(2026, 12, 26, 9)),
        ["New Year's Day"],
      );
    });

    test('leaves out bank holiday bin days too far ahead', () {
      expect(HolidayWarnings.bannerHolidays(binDays, DateTime(2026, 12, 15)), [
        'Christmas Day',
      ]);
      expect(
        HolidayWarnings.bannerHolidays(binDays, DateTime(2026, 12, 1)),
        isEmpty,
      );
    });
  });

  group('text', () {
    test('names the council and the holidays', () {
      expect(
        HolidayWarnings.reminderLine('North Tyneside Council', 'Christmas Day'),
        'North Tyneside Council lists this on Christmas Day, but councils '
        'often move bank holiday collections without updating their online '
        "calendar. Check the council's website.",
      );
      expect(
        HolidayWarnings.headsUpText('North Tyneside Council', 'Home', [
          'Christmas Day',
          "New Year's Day",
        ]),
        "North Tyneside Council lists collections at Home on Christmas Day "
        "and New Year's Day, but councils often move bank holiday collections "
        "without updating their online calendar. Tap to check the council's "
        "website.",
      );
    });
  });

  group('BinGroup', () {
    test('carries the holiday of the next date', () {
      final binGroups = BinGroup.fromBinDays([
        _binDay(2027, 1, 1, "New Year's Day"),
        _binDay(2026, 12, 25, 'Christmas Day'),
      ]);

      expect(binGroups.single.holiday, 'Christmas Day');
    });
  });
}
