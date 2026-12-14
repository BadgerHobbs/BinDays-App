// External Imports
import 'package:bindays_client/models/bin_day.dart';
import 'package:bindays_client/models/notice.dart';
import 'package:flutter/material.dart';

// Internal Imports
import 'package:bindays_app/extensions/date_time_extension.dart';
import 'package:bindays_app/widgets/bin_days/bin_day_list_item.dart';
import 'package:bindays_app/widgets/bin_days/council_notice_mark.dart';

class BinDayListGroup extends StatelessWidget {
  final BinDay binDay;

  /// The council notice that covers this bin day, if any.
  final Notice? notice;

  const BinDayListGroup({super.key, required this.binDay, this.notice});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // The date takes the space the countdown leaves and wraps if
            // needed, so large fonts never push the countdown off the right
            // edge. The countdown keeps its natural width, so it stays flush
            // right and short words like "Tomorrow" never break mid-word.
            Expanded(
              child: Text(
                binDay.date.toLongDateString(),
                style: TextStyle(
                  fontSize: Theme.of(context).textTheme.bodyLarge!.fontSize,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              binDay.date.daysUntilString(),
              style: TextStyle(
                fontSize: Theme.of(context).textTheme.bodyLarge!.fontSize,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        if (notice != null)
          Align(
            alignment: Alignment.centerLeft,
            child: CouncilNoticeMark(notice: notice!),
          ),
        Column(
          children: binDay.bins.map((bin) => BinDayListItem(bin: bin)).toList(),
        ),
      ],
    );
  }
}
