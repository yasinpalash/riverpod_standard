import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/theme/app_icons.dart';
import 'package:neos_finance/core/theme/app_spacing.dart';
import 'package:neos_finance/core/theme/custom_themes/app_text_styles.dart';
import 'package:neos_finance/core/utils/extensions/build_context_extensions.dart';

/// The offline banner (handoff "App gates" / NF-06): a full-width amber
/// strip at the top of every screen, in the board's "Offline" colors (pale
/// amber fill, amber outline, amber wifi-off icon).
///
/// "You're offline. Showing the inbox from 09:14." / "Decisions need a
/// connection." Screens also disable Approve / Reject / Return / Save while
/// offline; this widget only informs. It is a live region, so screen
/// readers announce it when it appears.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({required this.title, this.message, super.key});

  final String title;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.warningSurface,
          border: Border(bottom: BorderSide(color: c.warningOutline)),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm + 2,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  AppIcons.offline,
                  size: AppSpacing.relaxed,
                  color: c.warning,
                ),
                const SizedBox(width: AppSpacing.compact),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTextStyles.labelLarge.copyWith(
                          color: c.onWarningContainer,
                        ),
                      ),
                      if (message != null)
                        Text(
                          message!,
                          style: AppTextStyles.labelSmall
                              .withWeight(FontWeight.w400)
                              .copyWith(color: c.onWarningContainer),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
