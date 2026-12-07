// External Imports
import 'package:bindays_client/models/notice.dart';

/// Helpers for the notices councils publish about their collections, such as
/// Christmas and New Year changes their address lookup doesn't show.
class CouncilNotices {
  /// How long before a notice's first date its heads-up is sent.
  static const Duration headsUpBefore = Duration(days: 7);

  /// Longest notice text a heads-up shows before it is cut short.
  static const int _maxHeadsUpTextLength = 300;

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

  /// Gets whether any of [notices] covers [date]. Only notices with a first
  /// date cover a day, because without one the council hasn't said which
  /// collections it affects.
  static bool coversDate(List<Notice> notices, DateTime date) {
    final day = _day(date);
    return notices.any((notice) {
      final from = notice.from;
      return from != null &&
          !day.isBefore(_day(from)) &&
          !day.isAfter(_day(notice.until));
    });
  }

  /// Gets the line added to a bin collection reminder for a date a notice
  /// from [councilName] covers.
  static String reminderLine(String councilName) {
    return "$councilName has a notice about collections around this date. "
        "Open BinDays to read it.";
  }

  /// Gets the title of the heads-up for a notice from [councilName].
  static String headsUpTitle(String councilName) => "$councilName Notice";

  /// Gets the body of the heads-up for [notice] at [locationName], cut short
  /// so it fits a notification.
  static String headsUpText(Notice notice, String locationName) {
    final text = notice.text.replaceAll(RegExp(r'\s*\n\s*'), ' ').trim();
    if (text.length <= _maxHeadsUpTextLength) {
      return "For $locationName: $text";
    }

    final lastSpace = text.lastIndexOf(' ', _maxHeadsUpTextLength);
    final cut = lastSpace > 0 ? lastSpace : _maxHeadsUpTextLength;
    return "For $locationName: ${text.substring(0, cut)}…";
  }

  /// Gets the key that identifies [notice] at the location [locationId], so
  /// its heads-up is only sent once.
  static String headsUpKey(String locationId, Notice notice) {
    return '$locationId|${notice.url}|${notice.until.toIso8601String()}';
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
