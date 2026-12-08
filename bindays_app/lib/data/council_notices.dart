// External Imports
import 'package:bindays_client/models/notice.dart';

/// A notice and the name of the council that published it.
typedef CouncilNotice = ({String councilName, Notice notice});

/// Helpers for the notices councils publish about their collections, such as
/// Christmas and New Year changes their address lookup doesn't show.
class CouncilNotices {
  /// How long before a notice's first date its heads-up is sent.
  static const Duration headsUpBefore = Duration(days: 7);

  /// Gets the calendar day of [dateTime], ignoring its time and time zone.
  static DateTime _day(DateTime dateTime) =>
      DateTime(dateTime.year, dateTime.month, dateTime.day);

  /// Gets the [notices] still current on [now]: those whose last date is
  /// today or later.
  static List<Notice> current(List<Notice> notices, DateTime now) {
    final today = _day(now);
    return notices
        .where((notice) => !_day(notice.until).isBefore(today))
        .toList();
  }

  /// Gets the [notices] still current on [now] whose [key] isn't in
  /// [hiddenKeys].
  static List<Notice> shown(
    List<Notice> notices,
    Set<String> hiddenKeys,
    DateTime now,
  ) {
    return current(
      notices,
      now,
    ).where((notice) => !hiddenKeys.contains(key(notice))).toList();
  }

  /// Gets the [notices] still current on [now] whose [key] is in
  /// [hiddenKeys].
  static List<Notice> hidden(
    List<Notice> notices,
    Set<String> hiddenKeys,
    DateTime now,
  ) {
    return current(
      notices,
      now,
    ).where((notice) => hiddenKeys.contains(key(notice))).toList();
  }

  /// Gets [notices] without repeats, keeping the first of each [key], since
  /// saved addresses with the same council get the same notices.
  static List<CouncilNotice> unique(Iterable<CouncilNotice> notices) {
    final keys = <String>{};
    return notices
        .where((councilNotice) => keys.add(key(councilNotice.notice)))
        .toList();
  }

  /// Gets the first of [notices] that covers [date], or null if none does.
  /// Only notices with a first date cover a day, because without one the
  /// council hasn't said which collections it affects.
  static Notice? noticeCovering(List<Notice> notices, DateTime date) {
    final day = _day(date);
    for (final notice in notices) {
      final from = notice.from;
      if (from != null &&
          !day.isBefore(_day(from)) &&
          !day.isAfter(_day(notice.until))) {
        return notice;
      }
    }
    return null;
  }

  /// Gets whether any of [notices] covers [date].
  static bool coversDate(List<Notice> notices, DateTime date) =>
      noticeCovering(notices, date) != null;

  /// Gets the line added to a bin collection reminder for a date a notice
  /// from [councilName] covers.
  static String reminderLine(String councilName) {
    return "$councilName has a notice about collections around this date. "
        "Open BinDays to read it.";
  }

  /// Gets the line on the bin days screen saying [councilName] has [count]
  /// notices.
  static String bannerText(String councilName, int count) {
    return count == 1
        ? "$councilName has a notice"
        : "$councilName has $count notices";
  }

  /// Gets the title of a notice from [councilName], as its page and heads-up
  /// show it.
  static String headsUpTitle(String councilName) => "$councilName Notice";

  /// Gets the body of the heads-up for a notice from [councilName] about
  /// [locationName]. It doesn't quote the notice, which is shown in the app.
  static String headsUpText(String councilName, String locationName) {
    return "$councilName has a notice about collections at $locationName. "
        "Tap to read it.";
  }

  /// Gets the key that identifies [notice], so hiding it hides only it, at
  /// every address. It includes a hash of the text because one council page
  /// can carry several notices with the same dates, so a notice the council
  /// rewrites counts as new.
  static String key(Notice notice) {
    return '${notice.url}|${_textHash(notice.text)}|'
        '${notice.until.toIso8601String()}';
  }

  /// Gets the key that identifies the heads-up for [notice] at the location
  /// [locationId], so it is only sent once.
  static String headsUpKey(String locationId, Notice notice) =>
      '$locationId|${key(notice)}';

  /// Gets a hash of [text] that stays the same between app runs, unlike
  /// [String.hashCode].
  static int _textHash(String text) {
    var hash = 0;
    for (final unit in text.codeUnits) {
      hash = (hash * 31 + unit) & 0x7FFFFFFF;
    }
    return hash;
  }

  /// Gets whether the notice a [key] or [headsUpKey] identifies ended before
  /// [now].
  static bool hasKeyEnded(String key, DateTime now) {
    final until = DateTime.parse(key.substring(key.lastIndexOf('|') + 1));
    return _day(until).isBefore(_day(now));
  }

  /// Gets when to send the heads-up for [notice], first seen at [firstSeen],
  /// at the reminder time [hour]:[minute].
  ///
  /// It is sent [headsUpBefore] the notice's first date, but never before the
  /// first reminder time after the notice was first seen, so a notice that
  /// starts soon (or has no first date) is sent at the next reminder time
  /// rather than straight away, and only once.
  static DateTime headsUpTime(
    Notice notice,
    DateTime firstSeen,
    int hour,
    int minute,
  ) {
    var firstSlot = DateTime(
      firstSeen.year,
      firstSeen.month,
      firstSeen.day,
      hour,
      minute,
    );
    if (!firstSlot.isAfter(firstSeen)) {
      firstSlot = DateTime(
        firstSeen.year,
        firstSeen.month,
        firstSeen.day + 1,
        hour,
        minute,
      );
    }

    final from = notice.from;
    if (from == null) {
      return firstSlot;
    }

    final beforeFromSlot = DateTime(
      from.year,
      from.month,
      from.day - headsUpBefore.inDays,
      hour,
      minute,
    );

    return beforeFromSlot.isAfter(firstSlot) ? beforeFromSlot : firstSlot;
  }
}
