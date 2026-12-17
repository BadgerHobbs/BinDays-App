// External Imports
import 'package:bindays_client/models/collector.dart';

// Internal Imports
import 'package:bindays_app/data/setup_state.dart';
import 'package:bindays_app/notifiers/global_notifiers.dart';

/// What the user saw when they checked their council's website before
/// reporting an issue.
enum CouncilCheck {
  /// The council's website shows the same as BinDays.
  same,

  /// The council's website shows something different to BinDays.
  different,

  /// The council's website won't load or shows an error.
  notWorking;

  String get displayName {
    switch (this) {
      case CouncilCheck.same:
        return 'Same as BinDays';
      case CouncilCheck.different:
        return 'Different to BinDays';
      case CouncilCheck.notWorking:
        return 'Not working';
    }
  }
}

/// Council names longer than this read badly in a sentence, so a generic
/// word is used instead.
const _maxCouncilNameLength = 45;

/// The council the user is troubleshooting: their selected address's council,
/// or the one picked during setup if they haven't finished it.
Collector? get troubleshootingCollector =>
    globalStateNotifier.collector ?? setupState.collector;

/// The council's full name, or "your council" if it isn't known or is too
/// long. Pass [sentenceStart] to capitalise the fallback.
String troubleshootingCouncilName({bool sentenceStart = false}) {
  final name = troubleshootingCollector?.name;
  if (name != null && name.length <= _maxCouncilNameLength) {
    return name;
  }
  return sentenceStart ? 'Your council' : 'your council';
}

/// Link text for the council's website, naming the council if it fits.
String get troubleshootingWebsiteLinkText {
  final name = troubleshootingCollector?.name;
  if (name != null && name.length <= _maxCouncilNameLength) {
    return "Visit $name website";
  }
  return "Visit council website";
}
