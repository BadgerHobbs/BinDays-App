// External Imports
import 'package:bindays_client/models/notice.dart';
import 'package:flutter/material.dart';

// Internal Imports
import 'package:bindays_app/data/council_notices.dart';
import 'package:bindays_app/notifiers/global_notifiers.dart';
import 'package:bindays_app/pages/safe_base_page.dart';
import 'package:bindays_app/widgets/url_link.dart';

/// Shows the notices the councils of every saved address publish about
/// their collections, in the councils' own words. Each can be hidden once
/// read, which also stops its marks on bin days and its notifications.
class CouncilNoticesPage extends StatefulWidget {
  /// The [CouncilNotices.key] of the notice to scroll to, if any.
  final String? noticeKey;

  const CouncilNoticesPage({super.key, this.noticeKey});

  @override
  State<CouncilNoticesPage> createState() => _CouncilNoticesPageState();
}

class _CouncilNoticesPageState extends State<CouncilNoticesPage> {
  final Map<String, GlobalKey> _noticeWidgetKeys = {};
  bool _showHidden = false;

  @override
  void initState() {
    super.initState();

    // Show hidden notices straight away when the notice asked for is one of
    // them. They are also shown whenever no others are left.
    _showHidden = globalStateNotifier.allHiddenNotices.any(
      (councilNotice) =>
          CouncilNotices.key(councilNotice.notice) == widget.noticeKey,
    );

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

  /// Scrolls to the notice the page was opened for.
  void _scrollToNotice() {
    final context = _noticeWidgetKeys[widget.noticeKey]?.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(context, alignment: 0.1);
    }
  }

  /// Hides [notice], going back to the bin days screen once no notices are
  /// left to read, with the chance to undo it.
  Future<void> _hideNotice(Notice notice) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    await globalStateNotifier.setNoticeHidden(notice, true);

    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: const Text("Notice hidden"),
        persist: false,
        action: SnackBarAction(
          label: "Undo",
          onPressed: () => globalStateNotifier.setNoticeHidden(notice, false),
        ),
      ),
    );

    if (globalStateNotifier.allShownNotices.isEmpty &&
        navigator.canPop()) {
      navigator.pop();
    }
  }

  Widget _buildNotice(CouncilNotice councilNotice, bool hidden) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final (:councilName, :notice) = councilNotice;

    return Padding(
      key: _noticeWidgetKeys.putIfAbsent(
        CouncilNotices.key(notice),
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
                          notice,
                          false,
                        )
                        : () => _hideNotice(notice),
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
    final theme = Theme.of(context);
    final shown = globalStateNotifier.allShownNotices;
    final hidden = globalStateNotifier.allHiddenNotices;
    final showHidden = _showHidden || shown.isEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text("Council Notices")),
      body: SafeBasePage(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (shown.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    hidden.isEmpty
                        ? "Your councils have no notices about collections "
                              "right now."
                        : "You've read all your council notices.",
                    style: TextStyle(
                      fontSize: theme.textTheme.bodyLarge!.fontSize,
                    ),
                  ),
                ),
              for (final councilNotice in shown)
                _buildNotice(councilNotice, false),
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
                for (final councilNotice in hidden)
                  _buildNotice(councilNotice, true),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
