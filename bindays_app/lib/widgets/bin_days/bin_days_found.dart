// External Imports
import 'package:bindays_client/models/bin_day.dart';
import 'package:bindays_client/models/notice.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// Internal Imports
import 'package:bindays_app/misc/navigators.dart';
import 'package:bindays_app/notifiers/global_notifiers.dart';
import 'package:bindays_app/widgets/bin_days/bin_day_groups.dart';
import 'package:bindays_app/widgets/bin_days/bin_day_header.dart';
import 'package:bindays_app/widgets/bin_days/bin_groups.dart';
import 'package:bindays_app/widgets/bin_days/council_notice_banner.dart';

class BinDaysFound extends StatelessWidget {
  final List<BinDay> _binDays;
  final DateTime _lastRefresh;
  final String _locationId;
  final String _councilName;
  final List<Notice> _notices;
  final int _hiddenNoticeCount;

  /// Shows [binDays] at the location [locationId], with a banner for the
  /// council's [notices] that marks the days they cover, and a link to the
  /// [hiddenNoticeCount] notices the user has hidden.
  const BinDaysFound({
    super.key,
    required List<BinDay> binDays,
    required DateTime lastRefresh,
    required String locationId,
    required String councilName,
    List<Notice> notices = const [],
    int hiddenNoticeCount = 0,
  }) : _lastRefresh = lastRefresh,
       _binDays = binDays,
       _locationId = locationId,
       _councilName = councilName,
       _notices = notices,
       _hiddenNoticeCount = hiddenNoticeCount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 25),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_notices.isNotEmpty) ...[
            CouncilNoticeBanner(
              locationId: _locationId,
              councilName: _councilName,
              count: _notices.length,
            ),
            const SizedBox(height: 25),
          ],
          BinDayHeader(binDay: _binDays.first),
          const SizedBox(height: 25),
          globalStateNotifier.groupByBin
              ? BinGroups(
                binDays: _binDays,
                notices: _notices,
                locationId: _locationId,
              )
              : BinDayGroups(
                binDays: _binDays,
                notices: _notices,
                locationId: _locationId,
              ),
          const SizedBox(height: 25),
          Text(
            "Refreshed on ${DateFormat("dd/MM/yyyy").format(_lastRefresh)} at ${DateFormat("HH:mm").format(_lastRefresh)}",
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          if (_hiddenNoticeCount > 0)
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              onPressed: () =>
                  navigateToCouncilNoticesPage(context, locationId: _locationId),
              child: Text(
                _hiddenNoticeCount == 1
                    ? "1 hidden council notice"
                    : "$_hiddenNoticeCount hidden council notices",
                style: const TextStyle(decoration: TextDecoration.underline),
              ),
            ),
        ],
      ),
    );
  }
}
