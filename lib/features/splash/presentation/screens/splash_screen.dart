import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/config/app_config_provider.dart';
import 'package:neos_finance/core/constants/route_constants.dart';
import 'package:neos_finance/core/theme/app_brand.dart';
import 'package:neos_finance/core/theme/app_motion.dart';
import 'package:neos_finance/core/theme/app_spacing.dart';
import 'package:neos_finance/core/theme/custom_themes/app_text_styles.dart';
import 'package:neos_finance/core/widgets/app_logo.dart';
import 'package:neos_finance/l10n/l10n.dart';
import 'package:neos_finance/shared/providers/service_providers.dart';

/// A00 Splash: the brand launch screen shown while the session is checked.
///
/// Navy gradient with a soft glow top right, the app mark (96, radius 24,
/// blue halo), the app name 26 / 800, the tagline, three loading dots and
/// "company · version" at the bottom. The logo rises from the native splash
/// position (see [_Content]), so the hand-over has no jump.
///
/// No navigation here: the router guard (app/router/auth_redirect.dart)
/// leaves the splash as soon as the session check finishes.
class SplashScreen extends ConsumerWidget {
  static const String routeName = RouteConstants.splash;
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final appName = ref.watch(appConfigProvider).appName;
    final version = ref.watch(appVersionProvider).value;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: SizedBox.expand(
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppBrand.splashTop, AppBrand.splashBottom],
              ),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.6, -0.8),
                  radius: 0.9,
                  colors: [
                    AppBrand.splashGlow.withValues(alpha: 0.35),
                    AppBrand.splashGlow.withValues(alpha: 0),
                  ],
                ),
              ),
              child: _Content(
                appName: appName,
                tagline: l10n.splashTagline,
                loadingLabel: l10n.splashLoading,
                footer:
                    version == null
                        ? l10n.companyName
                        : l10n.splashFooter(l10n.companyName, version),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The logo starts exactly where the OS splash draws it (96 dp tile in the
/// centre of the screen), then rises to the A00 position (top at 35 % of
/// the height) while the name, tagline, dots and footer fade in. So the
/// OS → Flutter hand-over shows no jump. With reduced motion everything is
/// in place at once.
class _Content extends StatefulWidget {
  const _Content({
    required this.appName,
    required this.tagline,
    required this.loadingLabel,
    required this.footer,
  });

  final String appName;
  final String tagline;
  final String loadingLabel;
  final String footer;

  @override
  State<_Content> createState() => _ContentState();
}

class _ContentState extends State<_Content>
    with SingleTickerProviderStateMixin {
  static const double _logo = 96;

  /// A00: logo top at 295 of 844.
  static const double _restTop = 0.35;

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: AppMotion.entrance + AppMotion.push,
  );
  late final Animation<double> _rise = CurvedAnimation(
    parent: _c,
    curve: const Interval(0, 0.6, curve: AppMotion.easeStandard),
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.4, 1, curve: Curves.easeOut),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduceMotion(context)) {
      _c.value = 1;
    } else if (_c.isDismissed) {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final h = box.maxHeight;
        final startTop = (h - _logo) / 2; // the OS splash position
        final restTop = h * _restTop;
        return Stack(
          children: [
            AnimatedBuilder(
              animation: _c,
              builder:
                  (context, child) => Positioned(
                    top: startTop + (restTop - startTop) * _rise.value,
                    left: 0,
                    right: 0,
                    child: child!,
                  ),
              child: Column(
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(
                        AppSpacing.lg, // 24 on 96, like the board
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppBrand.badge.withValues(alpha: 0.45),
                          blurRadius: AppSpacing.lg,
                          offset: const Offset(0, AppSpacing.sm),
                        ),
                      ],
                    ),
                    child: AppLogo(semanticsLabel: widget.appName),
                  ),
                  FadeTransition(
                    opacity: _fade,
                    child: Column(
                      children: [
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          widget.appName,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.brand.copyWith(
                            color: AppBrand.white,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          widget.tagline,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppBrand.splashTagline,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg + AppSpacing.xs),
                        Semantics(
                          label: widget.loadingLabel,
                          child: const _LoadingDots(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: FadeTransition(
                opacity: _fade,
                child: SafeArea(
                  top: false,
                  minimum: const EdgeInsets.only(bottom: AppSpacing.lg),
                  child: Text(
                    widget.footer,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.labelSmall
                        .withWeight(FontWeight.w400)
                        .copyWith(color: AppBrand.splashFooter),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Three 8 px dots; the bright one steps along every 400 ms. Still (first
/// dot lit) with reduced motion.
class _LoadingDots extends StatefulWidget {
  const _LoadingDots();

  @override
  State<_LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<_LoadingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: AppMotion.shimmer,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduceMotion(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final lit = (_c.value * 3).floor() % 3;
        return Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.sm,
          children: [
            for (var i = 0; i < 3; i++)
              Container(
                width: AppSpacing.sm,
                height: AppSpacing.sm,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color:
                      i == lit
                          ? AppBrand.docLines.withValues(alpha: 0.85)
                          : AppBrand.white.withValues(alpha: 0.2),
                ),
              ),
          ],
        );
      },
    );
  }
}
