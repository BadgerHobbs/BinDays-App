// External Imports
import 'package:bindays_client/models/notice.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher_string.dart';

/// Shows a notice [councilName] publishes about its collections, in the
/// council's own words, with a link to the council page it came from.
class CouncilNoticeBanner extends StatefulWidget {
  final String councilName;
  final Notice notice;

  const CouncilNoticeBanner({
    super.key,
    required this.councilName,
    required this.notice,
  });

  @override
  State<CouncilNoticeBanner> createState() => _CouncilNoticeBannerState();
}

class _CouncilNoticeBannerState extends State<CouncilNoticeBanner> {
  /// Lines of notice text shown before "Show more".
  static const int _collapsedLines = 6;

  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textStyle = TextStyle(
      fontSize: theme.textTheme.bodyMedium!.fontSize,
      color: colorScheme.onTertiaryContainer,
    );
    final linkStyle = TextStyle(
      color: colorScheme.onTertiaryContainer,
      fontWeight: FontWeight.bold,
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(15, 15, 15, 5),
      decoration: BoxDecoration(
        color: colorScheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 5,
        children: [
          Row(
            spacing: 8,
            children: [
              Icon(
                Icons.campaign_outlined,
                color: colorScheme.onTertiaryContainer,
              ),
              Expanded(
                child: Text(
                  "${widget.councilName} says:",
                  style: TextStyle(
                    fontSize: theme.textTheme.bodyLarge!.fontSize,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onTertiaryContainer,
                  ),
                ),
              ),
            ],
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final painter = TextPainter(
                text: TextSpan(text: widget.notice.text, style: textStyle),
                maxLines: _collapsedLines,
                textDirection: Directionality.of(context),
                textScaler: MediaQuery.textScalerOf(context),
              )..layout(maxWidth: constraints.maxWidth);
              final isLong = painter.didExceedMaxLines;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.notice.text,
                    style: textStyle,
                    maxLines: _expanded || !isLong ? null : _collapsedLines,
                    overflow:
                        _expanded || !isLong
                            ? TextOverflow.visible
                            : TextOverflow.ellipsis,
                  ),
                  if (isLong)
                    TextButton(
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 36),
                      ),
                      onPressed: () => setState(() => _expanded = !_expanded),
                      child: Text(
                        _expanded ? "Show less" : "Show more",
                        style: linkStyle,
                      ),
                    ),
                ],
              );
            },
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed:
                  () => launchUrlString(
                    widget.notice.url,
                    mode: LaunchMode.externalApplication,
                  ),
              child: Text("Open council page", style: linkStyle),
            ),
          ),
        ],
      ),
    );
  }
}
