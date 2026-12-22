import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/theme/app_motion.dart';
import 'package:neos_finance/core/theme/app_spacing.dart';
import 'package:neos_finance/core/utils/extensions/build_context_extensions.dart';

/// Loading placeholders from the handoff: "skeleton rows, no spinner on
/// lists", shimmer loop 1.2 s. Wrap a whole list in one [Skeleton] so every
/// bar shimmers in step; bars are [SkeletonBox]es (or the ready-made
/// [SkeletonLines] / [DocCardSkeleton]).
///
/// ```dart
/// if (state.isLoading) return Skeleton(
///   semanticsLabel: context.l10n.splashLoading,
///   child: const SkeletonList(),
/// );
/// ```
///
/// With reduced motion the bars are still (no shimmer).
class Skeleton extends StatefulWidget {
  const Skeleton({required this.child, this.semanticsLabel, super.key});

  final Widget child;

  /// Read by screen readers instead of the empty bars ("Loading").
  final String? semanticsLabel;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.shimmer,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduceMotion(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final child = Semantics(
      label: widget.semanticsLabel,
      excludeSemantics: true,
      child: widget.child,
    );
    if (!_controller.isAnimating) return child;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        // A highlight band sweeps left to right across the base color.
        final t = _controller.value * 3 - 1; // -1 → 2
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback:
              (bounds) => LinearGradient(
                colors: [c.skeletonBase, c.skeletonHighlight, c.skeletonBase],
                stops:
                    [
                      t - 0.3,
                      t,
                      t + 0.3,
                    ].map((v) => v.clamp(0.0, 1.0)).toList(),
              ).createShader(bounds),
          child: child,
        );
      },
      child: child,
    );
  }
}

/// One placeholder bar: `skeletonBase` fill, radius 6.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    this.width,
    this.height = AppSpacing.compact,
    this.widthFactor,
    this.radius = AppRadius.badge,
    super.key,
  });

  final double? width;
  final double height;

  /// Fraction of the available width (overrides [width]).
  final double? widthFactor;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final bar = Container(
      width: widthFactor == null ? width : double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: context.appColors.skeletonBase,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
    if (widthFactor == null) return bar;
    return FractionallySizedBox(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: widthFactor,
      child: bar,
    );
  }
}

/// The board's "Loading" block: three bars, 14 / 12 / 12 high, 10 apart, at
/// 61 %, 78 % and 44 % of the width.
class SkeletonLines extends StatelessWidget {
  const SkeletonLines({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        SkeletonBox(widthFactor: 0.61, height: AppSpacing.compact + 2),
        SizedBox(height: AppSpacing.sm + 2),
        SkeletonBox(widthFactor: 0.78),
        SizedBox(height: AppSpacing.sm + 2),
        SkeletonBox(widthFactor: 0.44),
      ],
    );
  }
}

/// Placeholder with the exact frame of a `DocCard` (92 high), so content
/// replaces it without a jump.
class DocCardSkeleton extends StatelessWidget {
  const DocCardSkeleton({super.key});

  static const double _border = 1;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final c = context.appColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: s.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: c.divider),
      ),
      child: Padding(
        padding:
            const EdgeInsets.symmetric(
              horizontal: AppSpacing.cardInset,
              vertical: AppSpacing.compact,
            ) +
            const EdgeInsets.all(_border),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Same row heights as DocCard: 20 · 2 · 22 · 4 · 18.
            SizedBox(
              height: AppSpacing.relaxed,
              child: Row(
                children: [
                  Expanded(child: SkeletonBox(widthFactor: 0.4)),
                  SkeletonBox(
                    width: AppSpacing.xxl,
                    height: AppSpacing.relaxed,
                  ),
                ],
              ),
            ),
            SizedBox(height: AppSpacing.xs / 2),
            SizedBox(
              height: AppSpacing.lg - 2,
              child: Row(
                children: [
                  Expanded(
                    child: SkeletonBox(
                      widthFactor: 0.55,
                      height: AppSpacing.md,
                    ),
                  ),
                  SkeletonBox(width: AppSpacing.xxl * 2, height: AppSpacing.md),
                ],
              ),
            ),
            SizedBox(height: AppSpacing.xs),
            SizedBox(
              height: AppSpacing.md + 2,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: SkeletonBox(widthFactor: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A column of [DocCardSkeleton]s with the inbox spacing; enough to fill a
/// phone screen. Put it inside a [Skeleton].
class SkeletonList extends StatelessWidget {
  const SkeletonList({this.count = 5, this.padding, super.key});

  final int count;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: padding ?? const EdgeInsets.all(AppSpacing.md),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: count,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.compact),
      itemBuilder: (_, _) => const DocCardSkeleton(),
    );
  }
}
