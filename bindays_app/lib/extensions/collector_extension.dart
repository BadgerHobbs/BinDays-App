// External Imports
import 'package:bindays_client/models/collector.dart';

// Internal Imports
import 'package:bindays_app/extensions/date_time_extension.dart';

extension CollectorExtension on Collector {
  /// Returns true if this [Collector] is in preview: recently added, and not
  /// yet checked by residents.
  bool get isPreview => previewUntil?.isTodayOrAfter() ?? false;

  /// Returns a copy of this [Collector] in preview until [previewUntil], or
  /// not in preview if it is null.
  Collector withPreviewUntil(DateTime? previewUntil) => Collector(
    name: name,
    websiteUrl: websiteUrl,
    govUkId: govUkId,
    govUkUrl: govUkUrl,
    version: version,
    previewUntil: previewUntil,
  );
}
