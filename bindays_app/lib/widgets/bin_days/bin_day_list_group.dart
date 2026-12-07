// External Imports
import 'package:bindays_client/models/bin_day.dart';
import 'package:flutter/material.dart';

// Internal Imports
import 'package:bindays_app/extensions/date_time_extension.dart';
import 'package:bindays_app/widgets/bin_days/bin_day_list_item.dart';
import 'package:bindays_app/widgets/bin_days/council_notice_mark.dart';

class BinDayListGroup extends StatelessWidget {
  final BinDay binDay;

  /// Whether a council notice covers this bin day.
  final bool hasNotice;

  const BinDayListGroup({
    super.key,
    required this.binDay,
    this.hasNotice = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              binDay.date.toLongDateString(),
              style: TextStyle(
                fontSize: Theme.of(context).textTheme.bodyLarge!.fontSize,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              binDay.date.daysUntilString(),
              style: TextStyle(
                fontSize: Theme.of(context).textTheme.bodyLarge!.fontSize,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        if (hasNotice)
          const Align(
            alignment: Alignment.centerLeft,
            child: CouncilNoticeMark(),
          ),
        Column(
          children: binDay.bins.map((bin) => BinDayListItem(bin: bin)).toList(),
        ),
      ],
    );
  }
}
