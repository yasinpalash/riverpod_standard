import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/theme/app_colors_extension.dart';
import 'package:neos_finance/core/theme/app_spacing.dart';
import 'package:neos_finance/core/theme/custom_themes/app_text_styles.dart';
import 'package:neos_finance/core/utils/extensions/build_context_extensions.dart';

/// Color family of a badge. Rule from the handoff: amber = waiting on someone,
/// purple = back with the creator, green = done, blue = in progress,
/// red = refused, grey = ended (DRAFT is a lighter grey).
enum StatusTone { warning, returned, success, info, danger, draft, ended }

/// Size of a badge, measured from the handoff.
enum StatusBadgeSize {
  /// 24 high, 10 px side padding, 12 px / 600 text (component board).
  regular,

  /// 20 high, 8 px side padding, 11 px / 600 text (inside document cards, P01).
  small,
}

/// Document status pill: tinted background, dark text of the same hue,
/// radius 6. The text is always the status word, never color alone.
///
/// ```dart
/// StatusBadge.fromStatus('PENDING_APPROVAL')   // amber, "PENDING APPROVAL"
/// StatusBadge(label: 'L2 of 3', tone: StatusTone.warning, size: StatusBadgeSize.small)
/// ```
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    required this.label,
    required this.tone,
    this.size = StatusBadgeSize.regular,
    super.key,
  });

  /// A badge for a backend document state (`APPROVED`, `pending_approval`,
  /// `In transit`...). The label is the state word in capitals; unknown
  /// states are grey.
  factory StatusBadge.fromStatus(
    String status, {
    StatusBadgeSize size = StatusBadgeSize.regular,
    Key? key,
  }) {
    final word =
        status.trim().replaceAll(RegExp(r'[_\-\s]+'), ' ').toUpperCase();
    return StatusBadge(label: word, tone: toneOf(word), size: size, key: key);
  }

  final String label;
  final StatusTone tone;
  final StatusBadgeSize size;

  /// Every state on the handoff's status-badge board.
  static const Map<String, StatusTone> knownStatuses = {
    'DRAFT': StatusTone.draft,
    'PENDING': StatusTone.warning,
    'PENDING APPROVAL': StatusTone.warning,
    'IN TRANSIT': StatusTone.info,
    'RETURNED': StatusTone.returned,
    'APPROVED': StatusTone.success,
    'POSTED': StatusTone.success,
    'RECEIVED': StatusTone.success,
    'PAID': StatusTone.success,
    'PARTIALLY RECEIVED': StatusTone.info,
    'CONFIRMED': StatusTone.info,
    'REJECTED': StatusTone.danger,
    'BLACKLISTED': StatusTone.danger,
    'CANCELLED': StatusTone.ended,
    'CLOSED': StatusTone.ended,
    'REVERSED': StatusTone.ended,
  };

  static StatusTone toneOf(String status) =>
      knownStatuses[status
          .trim()
          .replaceAll(RegExp(r'[_\-\s]+'), ' ')
          .toUpperCase()] ??
      StatusTone.ended;

  /// (background, text) for [tone].
  static (Color, Color) colorsOf(
    StatusTone tone,
    ColorScheme s,
    AppColorsExtension c,
  ) => switch (tone) {
    StatusTone.warning => (c.warningContainer, c.onWarningContainer),
    StatusTone.returned => (c.returnedContainer, c.onReturnedContainer),
    StatusTone.success => (c.successContainer, c.onSuccessContainer),
    StatusTone.info => (c.infoContainer, c.onInfoContainer),
    StatusTone.danger => (s.errorContainer, s.onErrorContainer),
    StatusTone.draft => (c.neutralContainer, c.onNeutralContainer),
    StatusTone.ended => (c.endedContainer, c.onNeutralContainer),
  };

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = colorsOf(
      tone,
      Theme.of(context).colorScheme,
      context.appColors,
    );
    final small = size == StatusBadgeSize.small;
    final style = (small ? AppTextStyles.navLabel : AppTextStyles.labelSmall)
        // Semibold: compared side by side with the board and P01.
        .withWeight(FontWeight.w600)
        .copyWith(color: fg, height: 1);

    final height = small ? AppSpacing.relaxed : AppSpacing.lg;

    return Semantics(
      label: label,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppRadius.badge),
        ),
        child: Padding(
          // Text at line height 1, centred: 24 (regular) / 20 (small) high.
          padding: EdgeInsets.symmetric(
            horizontal:
                small ? AppSpacing.sm : AppSpacing.sm + AppSpacing.xs / 2,
            vertical: (height - style.fontSize!) / 2,
          ),
          child: Text(label, style: style, maxLines: 1, softWrap: false),
        ),
      ),
    );
  }
}
