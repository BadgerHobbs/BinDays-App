// External Imports
import 'package:bindays_client/models/bin_day.dart';
import 'package:bindays_client/models/notice.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// Internal Imports
import 'package:bindays_app/notifiers/global_notifiers.dart';
import 'package:bindays_app/widgets/bin_days/bin_day_groups.dart';
import 'package:bindays_app/widgets/bin_days/bin_day_header.dart';
import 'package:bindays_app/widgets/bin_days/bin_groups.dart';
import 'package:bindays_app/widgets/bin_days/council_notice_banner.dart';

class BinDaysFound extends StatelessWidget {
  final List<BinDay> _binDays;
  final DateTime _lastRefresh;
  final String _councilName;
  final List<Notice> _notices;
  final List<Notice> _bannerNotices;
  final void Function(Notice notice) _onDismissNotice;

  /// Shows [binDays], marking those [notices] cover, with a banner for each
  /// of [bannerNotices] (the notices not dismissed with [onDismissNotice]).
  const BinDaysFound({
    super.key,
    required List<BinDay> binDays,
    required DateTime lastRefresh,
    required String councilName,
    List<Notice> notices = const [],
    List<Notice> bannerNotices = const [],
    required void Function(Notice notice) onDismissNotice,
  }) : _lastRefresh = lastRefresh,
       _binDays = binDays,
       _councilName = councilName,
       _notices = notices,
       _bannerNotices = bannerNotices,
       _onDismissNotice = onDismissNotice;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 25),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final notice in _bannerNotices) ...[
            CouncilNoticeBanner(
              councilName: _councilName,
              notice: notice,
              onDismiss: () => _onDismissNotice(notice),
            ),
            const SizedBox(height: 25),
          ],
          BinDayHeader(binDay: _binDays.first),
          const SizedBox(height: 25),
          globalStateNotifier.groupByBin
              ? BinGroups(
                binDays: _binDays,
                notices: _notices,
                councilName: _councilName,
              )
              : BinDayGroups(
                binDays: _binDays,
                notices: _notices,
                councilName: _councilName,
              ),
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
