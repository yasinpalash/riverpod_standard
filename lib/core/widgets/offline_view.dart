import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/theme/app_icons.dart';
import 'package:neos_finance/core/theme/app_spacing.dart';
import 'package:neos_finance/core/theme/custom_themes/app_text_styles.dart';
import 'package:neos_finance/core/utils/extensions/build_context_extensions.dart';
import 'package:neos_finance/core/widgets/app_button.dart';

/// X01 Offline, measured on the handoff: a pale sky wash at the top, a
/// 120 px soft blue disc with a 48 px wifi-off icon, title 24 / 700, body 15
/// text-2 centred; at the bottom (28 from the sides) the gradient
/// "Try again" button (52 high), an outlined "View cached inbox
/// (read-only)" and a 12 px muted note.
///
/// Pure UI: [OfflineGate] (shared) decides when to show it. [onViewCached]
/// null hides the second button (nothing cached).
class OfflineView extends StatelessWidget {
  const OfflineView({
    required this.title,
    required this.message,
    required this.retryLabel,
    required this.onRetry,
    this.isRetrying = false,
    this.viewCachedLabel,
    this.onViewCached,
    this.footnote,
    super.key,
  });

  final String title;
  final String message;
  final String retryLabel;
  final VoidCallback onRetry;
  final bool isRetrying;
  final String? viewCachedLabel;
  final VoidCallback? onViewCached;
  final String? footnote;

  static const double _disc = 120;
  static const double _icon = 48;
  static const double _side = AppSpacing.lg + AppSpacing.xs; // 28

  /// Sky wash and disc tint (#DCEAFD on the page, measured).
  static const double _wash = 0.12;

  @override
  Widget build(BuildContext context) {
    final s = context.colors;
    final c = context.appColors;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: const Alignment(0, -0.5),
          colors: [
            s.primaryContainer,
            Theme.of(context).scaffoldBackgroundColor,
          ],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(_side, 0, _side, AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                // Upper third, like X01 (not dead centre).
                child: Align(
                  alignment: const Alignment(0, -0.3),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ExcludeSemantics(
                          child: Container(
                            width: _disc,
                            height: _disc,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              // A soft glow that fades into the page.
                              gradient: RadialGradient(
                                colors: [
                                  s.primary.withValues(alpha: _wash),
                                  s.primary.withValues(alpha: _wash * 0.7),
                                  s.primary.withValues(alpha: 0),
                                ],
                                stops: const [0, 0.6, 1],
                              ),
                            ),
                            child: Icon(
                              AppIcons.offline,
                              size: _icon,
                              color: s.primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Semantics(
                          header: true,
                          child: Text(
                            title,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.stateTitle.copyWith(
                              color: s.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.compact),
                        Text(
                          message,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: s.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              AppButton(
                label: retryLabel,
                isLoading: isRetrying,
                gradient: c.primaryGradient,
                onPressed: onRetry,
              ),
              if (onViewCached != null && viewCachedLabel != null) ...[
                const SizedBox(height: AppSpacing.compact),
                SizedBox(
                  height: AppButton.defaultHeight,
                  child: OutlinedButton(
                    onPressed: onViewCached,
                    child: Text(viewCachedLabel!),
                  ),
                ),
              ],
              if (footnote != null) ...[
                const SizedBox(height: AppSpacing.compact),
                Text(
                  footnote!,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.labelSmall
                      .withWeight(FontWeight.w400)
                      .copyWith(color: c.muted),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
