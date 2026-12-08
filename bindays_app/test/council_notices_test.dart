// External Imports
import 'dart:convert';
import 'package:bindays_client/models/address.dart';
import 'package:bindays_client/models/collector.dart';
import 'package:bindays_client/models/notice.dart';
import 'package:flutter_test/flutter_test.dart';

// Internal Imports
import 'package:bindays_app/data/council_notices.dart';
import 'package:bindays_app/data/models/saved_location.dart';

/// Parses a date the way the client does, as UTC midnight.
DateTime _date(String date) => DateTime.parse('${date}T00:00:00Z');

Notice _notice({String? from, String until = '2027-01-04', String? text}) {
  return Notice(
    text: text ?? 'Christmas collections are a day later.',
    url: 'https://example.gov.uk/christmas',
    from: from == null ? null : _date(from),
    until: _date(until),
  );
}

void main() {
  group('current', () {
    test('keeps a notice on its last day and drops it the day after', () {
      final notice = _notice();

      expect(CouncilNotices.current([notice], DateTime(2027, 1, 4, 23, 59)), [
        notice,
      ]);
      expect(CouncilNotices.current([notice], DateTime(2027, 1, 5)), isEmpty);
    });
  });

  group('shown and hidden', () {
    test('splits current notices by whether their key is hidden', () {
      final hiddenNotice = _notice(text: 'Garden waste stops for Christmas.');
      final shownNotice = _notice(text: 'Collections are a day later.');
      final endedNotice = _notice(until: '2026-12-01');
      final notices = [hiddenNotice, shownNotice, endedNotice];
      final hiddenKeys = {CouncilNotices.key(hiddenNotice)};
      final now = DateTime(2026, 12, 8);

      expect(CouncilNotices.shown(notices, hiddenKeys, now), [shownNotice]);
      expect(CouncilNotices.hidden(notices, hiddenKeys, now), [hiddenNotice]);
    });
  });

  group('key', () {
    test('tells apart notices from one page with the same dates', () {
      final garden = _notice(text: 'Garden waste stops for Christmas.');
      final festive = _notice(text: 'Collections are a day later.');

      expect(CouncilNotices.key(garden), isNot(CouncilNotices.key(festive)));
    });

    test('gives a heads-up key per address that ends with the notice', () {
      final notice = _notice();
      final headsUpKey = CouncilNotices.headsUpKey('home', notice);

      expect(headsUpKey, isNot(CouncilNotices.headsUpKey('work', notice)));
      expect(
        CouncilNotices.hasKeyEnded(headsUpKey, DateTime(2027, 1, 4)),
        isFalse,
      );
      expect(
        CouncilNotices.hasKeyEnded(headsUpKey, DateTime(2027, 1, 5)),
        isTrue,
      );
    });
  });

  group('unique', () {
    test('lists a notice two addresses share once', () {
      final notice = _notice();
      final other = _notice(text: 'Garden waste stops for Christmas.');

      final notices = CouncilNotices.unique([
        (councilName: 'Rochford District Council', notice: notice),
        (councilName: 'Rochford District Council', notice: notice),
        (councilName: 'Rochford District Council', notice: other),
      ]);

      expect(notices.map((councilNotice) => councilNotice.notice), [
        notice,
        other,
      ]);
    });
  });

  group('bannerText', () {
    test('counts the notices', () {
      expect(
        CouncilNotices.bannerText('Rochford District Council', 1),
        'Rochford District Council has a notice',
      );
      expect(
        CouncilNotices.bannerText('South Ayrshire Council', 2),
        'South Ayrshire Council has 2 notices',
      );
    });
  });

  group('coversDate', () {
    test('covers the days from the first date to the last date', () {
      final notices = [_notice(from: '2026-12-25')];

      expect(CouncilNotices.coversDate(notices, _date('2026-12-24')), isFalse);
      expect(CouncilNotices.coversDate(notices, _date('2026-12-25')), isTrue);
      expect(CouncilNotices.coversDate(notices, _date('2027-01-04')), isTrue);
      expect(CouncilNotices.coversDate(notices, _date('2027-01-05')), isFalse);
    });

    test('covers no day without a first date', () {
      final notices = [_notice()];

      expect(CouncilNotices.coversDate(notices, _date('2026-12-25')), isFalse);
    });
  });

  group('headsUpTime', () {
    test('is a week before the first date at the reminder time', () {
      final time = CouncilNotices.headsUpTime(
        _notice(from: '2026-12-25'),
        DateTime(2026, 12, 1, 10),
        18,
        30,
      );

      expect(time, DateTime(2026, 12, 18, 18, 30));
    });

    test('is the next reminder time when the first date is under a week', () {
      final notice = _notice(from: '2026-12-25');

      expect(
        CouncilNotices.headsUpTime(notice, DateTime(2026, 12, 20, 10), 18, 0),
        DateTime(2026, 12, 20, 18),
      );
      expect(
        CouncilNotices.headsUpTime(notice, DateTime(2026, 12, 20, 19), 18, 0),
        DateTime(2026, 12, 21, 18),
      );
    });

    test('is the next reminder time without a first date', () {
      final time = CouncilNotices.headsUpTime(
        _notice(),
        DateTime(2026, 12, 7, 20),
        18,
        0,
      );

      expect(time, DateTime(2026, 12, 8, 18));
    });
  });

  group('headsUpText', () {
    test('names the council and location without quoting the notice', () {
      expect(
        CouncilNotices.headsUpText('Test Council', '12 Oak Street'),
        'Test Council has a notice about collections at 12 Oak Street. '
        'Tap to read it.',
      );
    });
  });

  group('SavedLocation', () {
    SavedLocation location({List<Notice> notices = const []}) {
      return SavedLocation(
        id: 'location-1',
        collector: Collector(
          name: 'Test Council',
          websiteUrl: Uri.parse('https://example.gov.uk'),
          govUkId: 'test',
          govUkUrl: Uri.parse('https://gov.uk/test'),
          version: 1,
        ),
        address: const Address(postcode: 'LS1 1AA', uid: 'uid-1'),
        notices: notices,
      );
    }

    test('round-trips notices through JSON', () {
      final json = jsonEncode(
        location(notices: [_notice(from: '2026-12-25')]).toJson(),
      );
      final restored = SavedLocation.fromJson(jsonDecode(json));

      expect(restored.notices, hasLength(1));
      expect(restored.notices.single.from, _date('2026-12-25'));
      expect(restored.notices.single.until, _date('2027-01-04'));
    });

    test('reads a location saved before notices as having none', () {
      final json =
          jsonDecode(jsonEncode(location().toJson())) as Map<String, dynamic>
            ..remove('notices');

      expect(SavedLocation.fromJson(json).notices, isEmpty);
    });
  });
}
