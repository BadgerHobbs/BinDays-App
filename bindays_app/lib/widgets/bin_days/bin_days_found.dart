// External Imports
import 'package:bindays_client/models/bin_day.dart';
import 'package:bindays_client/models/collector.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// Internal Imports
import 'package:bindays_app/data/holiday_warnings.dart';
import 'package:bindays_app/notifiers/global_notifiers.dart';
import 'package:bindays_app/widgets/bin_days/bin_day_groups.dart';
import 'package:bindays_app/widgets/bin_days/bin_day_header.dart';
import 'package:bindays_app/widgets/bin_days/bin_groups.dart';
import 'package:bindays_app/widgets/bin_days/holiday_warning_banner.dart';

class BinDaysFound extends StatelessWidget {
  final List<BinDay> _binDays;
  final DateTime _lastRefresh;
  final Collector _collector;

  const BinDaysFound({
    super.key,
    required List<BinDay> binDays,
    required DateTime lastRefresh,
    required Collector collector,
  }) : _lastRefresh = lastRefresh,
       _binDays = binDays,
       _collector = collector;

  @override
  Widget build(BuildContext context) {
    final holidays = HolidayWarnings.bannerHolidays(_binDays, DateTime.now());

    return Padding(
      padding: const EdgeInsets.only(bottom: 25),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BinDayHeader(binDay: _binDays.first),
          const SizedBox(height: 25),
          if (holidays.isNotEmpty) ...[
            HolidayWarningBanner(collector: _collector, holidays: holidays),
            const SizedBox(height: 25),
          ],
          globalStateNotifier.groupByBin
              ? BinGroups(binDays: _binDays)
              : BinDayGroups(binDays: _binDays),
          const SizedBox(height: 25),
          Text(
            "Refreshed on ${DateFormat("dd/MM/yyyy").format(_lastRefresh)} at ${DateFormat("HH:mm").format(_lastRefresh)}",
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
