// External Imports
import 'package:bindays_client/models/notice.dart';
import 'package:flutter/material.dart';

// Internal Imports
import 'package:bindays_app/data/council_notices.dart';
import 'package:bindays_app/data/models/saved_location.dart';
import 'package:bindays_app/notifiers/global_notifiers.dart';
import 'package:bindays_app/pages/safe_base_page.dart';
import 'package:bindays_app/widgets/url_link.dart';

/// Shows the notices a location's council publishes about its collections,
/// in the council's own words. Each can be hidden once read, which also
/// stops its marks on bin days and its notifications.
class CouncilNoticesPage extends StatefulWidget {
  final String locationId;

  /// The [CouncilNotices.key] of the notice to scroll to, if any.
  final String? noticeKey;

  const CouncilNoticesPage({
    super.key,
    required this.locationId,
    this.noticeKey,
  });

  @override
  State<CouncilNoticesPage> createState() => _CouncilNoticesPageState();
}

class _CouncilNoticesPageState extends State<CouncilNoticesPage> {
  final Map<String, GlobalKey> _noticeWidgetKeys = {};
  bool _showHidden = false;

  /// The location whose notices this page shows.
  SavedLocation? get _location {
    for (final location in globalStateNotifier.locations) {
      if (location.id == widget.locationId) return location;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();

    // Show hidden notices straight away when the notice asked for is one of
    // them. They are also shown whenever no others are left.
    final location = _location;
    if (location != null) {
      _showHidden = globalStateNotifier
          .hiddenNotices(location)
          .any((notice) => _key(location, notice) == widget.noticeKey);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToNotice());
    globalStateNotifier.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    globalStateNotifier.removeListener(_onStateChanged);
    super.dispose();
  }

  void _onStateChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  String _key(SavedLocation location, Notice notice) =>
      CouncilNotices.key(location.id, notice);

  /// Scrolls to the notice the page was opened for.
  void _scrollToNotice() {
    final context = _noticeWidgetKeys[widget.noticeKey]?.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(context, alignment: 0.1);
    }
  }

  /// Hides [notice], going back to the bin days screen once no notices are
  /// left to read, with the chance to undo it.
  Future<void> _hideNotice(SavedLocation location, Notice notice) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    await globalStateNotifier.setNoticeHidden(location.id, notice, true);

    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: const Text("Notice hidden"),
        persist: false,
        action: SnackBarAction(
          label: "Undo",
          onPressed: () =>
              globalStateNotifier.setNoticeHidden(location.id, notice, false),
        ),
      ),
    );

    if (globalStateNotifier.shownNotices(location).isEmpty &&
        navigator.canPop()) {
      navigator.pop();
    }
  }

  Widget _buildNotice(SavedLocation location, Notice notice, bool hidden) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final councilName = location.collector.name;

    return Padding(
      key: _noticeWidgetKeys.putIfAbsent(
        _key(location, notice),
        () => GlobalKey(),
      ),
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: hidden
            ? colorScheme.surfaceContainerHighest
            : colorScheme.primary.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Row(
                  spacing: 8,
                  children: [
                    Icon(
                      Icons.campaign_outlined,
                      color: hidden
                          ? colorScheme.onSurfaceVariant
                          : colorScheme.primary,
                      size: 20,
                    ),
                    Expanded(
                      child: Text(
                        CouncilNotices.headsUpTitle(councilName),
                        style: TextStyle(
                          fontSize: theme.textTheme.bodyLarge!.fontSize,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text(
                  notice.text,
                  style: TextStyle(
                    fontSize: theme.textTheme.bodyLarge!.fontSize,
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: UrlLink(
                        text: "Visit council website",
                        url: notice.url,
                      ),
                    ),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: colorScheme.primary,
                    ),
                    onPressed: hidden
                        ? () => globalStateNotifier.setNoticeHidden(
                          location.id,
                          notice,
                          false,
                        )
                        : () => _hideNotice(location, notice),
                    child: Text(
                      hidden ? "Show again" : "Got it",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final location = _location;
    if (location == null) {
      return const SizedBox();
    }

    final theme = Theme.of(context);
    final shown = globalStateNotifier.shownNotices(location);
    final hidden = globalStateNotifier.hiddenNotices(location);
    final showHidden = _showHidden || shown.isEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text("Council Notices")),
      body: SafeBasePage(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                location.displayName,
                style: TextStyle(
                  fontSize: theme.textTheme.bodyLarge!.fontSize,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              if (shown.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    "You've read all the notices from "
                    "${location.collector.name}.",
                    style: TextStyle(
                      fontSize: theme.textTheme.bodyLarge!.fontSize,
                    ),
                  ),
                ),
              for (final notice in shown)
                _buildNotice(location, notice, false),
              if (hidden.isNotEmpty && !showHidden)
                Center(
                  child: TextButton(
                    onPressed: () => setState(() => _showHidden = true),
                    child: Text(
                      hidden.length == 1
                          ? "Show 1 hidden notice"
                          : "Show ${hidden.length} hidden notices",
                    ),
                  ),
                ),
              if (hidden.isNotEmpty && showHidden) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 12),
                  child: Text(
                    "Hidden",
                    style: TextStyle(
                      fontSize: theme.textTheme.titleSmall!.fontSize,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                for (final notice in hidden)
                  _buildNotice(location, notice, true),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
