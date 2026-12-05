// External Imports
import 'package:bindays_client/models/bin_day.dart';

/// Builds the warnings for bin days that fall on a bank holiday (e.g.
/// Christmas Day). The API marks these from the GOV.UK bank holidays list,
/// because councils often move bank holiday collections without updating
/// their online calendar.
class HolidayWarnings {
  /// How long before a bank holiday bin day the heads-up notification is
  /// shown. A week, because some councils bring collections forward.
  static const headsUpBefore = Duration(days: 7);

  /// How far ahead a bank holiday bin day can be for the bin days screen to
  /// show the warning banner.
  static const bannerWindow = Duration(days: 14);

  /// The longest gap between bank holiday bin days that one heads-up covers,
  /// so Christmas and New Year (substitute days included) share one.
  static const _holidayPeriod = Duration(days: 14);

  static const _explanation =
      "councils often move bank holiday collections without updating their "
      "online calendar";

  /// Gets the distinct holidays of [binDays], in date order.
  static List<String> holidaysOf(Iterable<BinDay> binDays) {
    final holidayBinDays =
        binDays.where((binDay) => binDay.holiday != null).toList()
          ..sort((a, b) => a.date.compareTo(b.date));

    return holidayBinDays.map((binDay) => binDay.holiday!).toSet().toList();
  }

  /// Joins [holidays] into a phrase, e.g. "Christmas Day and New Year's Day".
  static String join(List<String> holidays) {
    if (holidays.length == 1) {
      return holidays.single;
    }

    final allButLast = holidays.sublist(0, holidays.length - 1).join(', ');
    return '$allButLast and ${holidays.last}';
  }

  /// Gets the line added to a bin collection reminder for a bin day on
  /// [holiday].
  static String reminderLine(String councilName, String holiday) {
    return "$councilName lists this on $holiday, but $_explanation. "
        "Check the council's website.";
  }

  /// Gets the holidays to warn about on the bin days screen: those of the
  /// [binDays] within [bannerWindow] of [now].
  static List<String> bannerHolidays(List<BinDay> binDays, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final until = today.add(bannerWindow);

    return holidaysOf(
      binDays.where((binDay) {
        final date = DateTime(
          binDay.date.year,
          binDay.date.month,
          binDay.date.day,
        );
        return !date.isBefore(today) && !date.isAfter(until);
      }),
    );
  }

  /// Gets the banner text for bin days on [holidays].
  static String bannerText(String councilName, List<String> holidays) {
    return "$councilName lists collections on ${join(holidays)}, but "
        "$_explanation. Check the council's website before putting your "
        "bins out.";
  }

  /// Gets the heads-up notification text for bin days at [locationName] on
  /// [holidays].
  static String headsUpText(
    String councilName,
    String locationName,
    List<String> holidays,
  ) {
    return "$councilName lists collections at $locationName on "
        "${join(holidays)}, but $_explanation. Tap to check the council's "
        "website.";
  }

  /// Gets the next heads-up for [binDays]: [headsUpBefore] the earliest
  /// bank holiday bin day whose heads-up, at [hour]:[minute], is still after
  /// [now]. It covers the bank holidays from that bin day to the end of
  /// [_holidayPeriod], so Christmas and New Year share one heads-up.
  static ({DateTime dateTime, List<String> holidays})? nextHeadsUp(
    List<BinDay> binDays,
    DateTime now,
    int hour,
    int minute,
  ) {
    final holidayBinDays =
        binDays.where((binDay) => binDay.holiday != null).toList()
          ..sort((a, b) => a.date.compareTo(b.date));

    for (final first in holidayBinDays) {
      final headsUpDate = first.date.subtract(headsUpBefore);
      final dateTime = DateTime(
        headsUpDate.year,
        headsUpDate.month,
        headsUpDate.day,
        hour,
        minute,
      );

      if (!dateTime.isAfter(now)) {
        continue;
      }

      final holidayPeriodEnd = first.date.add(_holidayPeriod);
      final holidays = holidaysOf(
        holidayBinDays.where(
          (binDay) =>
              !binDay.date.isBefore(first.date) &&
              !binDay.date.isAfter(holidayPeriodEnd),
        ),
      );

      return (dateTime: dateTime, holidays: holidays);
    }

    return null;
  }
}
