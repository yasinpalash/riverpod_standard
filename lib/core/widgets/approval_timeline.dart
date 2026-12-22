import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/theme/app_icons.dart';
import 'package:neos_finance/core/theme/app_spacing.dart';
import 'package:neos_finance/core/theme/custom_themes/app_text_styles.dart';
import 'package:neos_finance/core/utils/extensions/build_context_extensions.dart';
import 'package:neos_finance/core/widgets/status_badge.dart';

/// State of one step of an approval history; sets the node's look.
enum TimelineState {
  /// Grey disc with "+": the document was submitted.
  submitted,

  /// Grey disc with a turn arrow: submitted again after a return.
  resubmitted,

  /// Blue disc with a check.
  approved,

  /// Purple disc with a back arrow.
  returned,

  /// Red disc with a cross (refused).
  rejected,

  /// Amber ring on a pale amber disc; the subtitle is amber too.
  waiting,

  /// Grey ring; title and subtitle in text-2.
  notStarted,
}

/// One step of an [ApprovalTimeline].
class TimelineEntry {
  const TimelineEntry({
    required this.state,
    required this.title,
    this.subtitle,
    this.channel,
    this.remark,
  });

  final TimelineState state;

  /// "Level 1 approved · Accounts".
  final String title;

  /// Who and when: "Muntasir A. · 14 Dec, 10:12".
  final String? subtitle;

  /// "WEB" / "MOBILE": shown as a grey badge.
  final String? channel;

  /// The approver's remark, shown in quotes.
  final String? remark;
}

/// Approval history (P08), measured from the handoff: 24 px nodes on a 2 px
/// `#E2E8F0` line (4 px clear of each node), text 12 px to the right; title
/// 15 / 700 ink, subtitle 13 text-2, channel as a small grey badge, remark
/// in quotes; 20 px between steps.
///
/// Each step is one screen-reader sentence, so the history can be read in
/// order without the visual line.
class ApprovalTimeline extends StatelessWidget {
  const ApprovalTimeline({required this.entries, super.key});

  final List<TimelineEntry> entries;

  static const double _node = 24;
  static const double _column = 32;
  static const double _lineWidth = 2;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < entries.length; i++)
          _Step(entry: entries[i], last: i == entries.length - 1),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.entry, required this.last});

  final TimelineEntry entry;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final s = context.colors;
    final c = context.appColors;
    final e = entry;
    final muted = e.state == TimelineState.notStarted;

    final title = AppTextStyles.titleSmall
        .withWeight(FontWeight.w700)
        .copyWith(color: muted ? s.onSurfaceVariant : s.onSurface);
    final subtitle = AppTextStyles.bodySmall.copyWith(
      color:
          e.state == TimelineState.waiting
              ? c.onWarningContainer
              : s.onSurfaceVariant,
    );

    return MergeSemantics(
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: ApprovalTimeline._column,
              child: Column(
                children: [
                  _Node(state: e.state),
                  if (!last)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.xs,
                        ),
                        child: Container(
                          width: ApprovalTimeline._lineWidth,
                          color: s.outlineVariant,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.compact),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: last ? 0 : AppSpacing.relaxed),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(e.title, style: title),
                    if (e.subtitle != null) ...[
                      const SizedBox(height: AppSpacing.xs / 2),
                      Text(e.subtitle!, style: subtitle),
                    ],
                    if (e.channel != null) ...[
                      const SizedBox(height: AppSpacing.xs + 2),
                      StatusBadge(
                        label: e.channel!,
                        tone: StatusTone.draft,
                        size: StatusBadgeSize.small,
                      ),
                    ],
                    if (e.remark != null) ...[
                      const SizedBox(height: AppSpacing.compact),
                      // A faint quote box, as on P08 (a little stronger
                      // here so it reads on both the page and white cards).
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: c.skeletonHighlight,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.compact,
                            vertical: AppSpacing.xs,
                          ),
                          child: Text(
                            '"${e.remark}"',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: c.onNeutralContainer,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Node extends StatelessWidget {
  const _Node({required this.state});

  final TimelineState state;

  @override
  Widget build(BuildContext context) {
    final s = context.colors;
    final c = context.appColors;
    final (
      Color fill,
      Color? ring,
      IconData? icon,
      Color iconColor,
    ) = switch (state) {
      TimelineState.submitted => (
        c.surfaceMuted,
        null,
        AppIcons.add,
        s.onSurfaceVariant,
      ),
      TimelineState.resubmitted => (
        c.surfaceMuted,
        null,
        AppIcons.resubmitted,
        s.onSurfaceVariant,
      ),
      TimelineState.approved => (s.primary, null, AppIcons.check, s.onPrimary),
      TimelineState.returned => (
        c.returned,
        null,
        AppIcons.returned,
        c.onReturned,
      ),
      TimelineState.rejected => (s.error, null, AppIcons.close, s.onError),
      TimelineState.waiting => (c.warningContainer, c.warning, null, c.warning),
      TimelineState.notStarted => (s.surface, c.borderStrong, null, c.muted),
    };
    return Container(
      width: ApprovalTimeline._node,
      height: ApprovalTimeline._node,
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        border:
            ring == null
                ? null
                : Border.all(color: ring, width: ApprovalTimeline._lineWidth),
      ),
      child:
          icon == null
              ? null
              : Icon(icon, size: AppSpacing.compact + 2, color: iconColor),
    );
  }
}
