import 'package:material_ui/material_ui.dart';

import 'package:neos_finance/core/widgets/app_loading.dart';
import 'package:neos_finance/core/theme/app_colors_extension.dart';
import 'package:neos_finance/core/theme/app_spacing.dart';

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.isFullWidth = true,
    this.height = defaultHeight,
    this.borderRadius = AppRadius.sm,
    this.gradient,
    this.textStyle,
    this.padding = const EdgeInsets.symmetric(horizontal: AppSpacing.md),
    this.minWidth = 96,
    this.leading,
    this.trailing,
  });

  /// 52: the handoff's full-width action height.
  static const double defaultHeight = 52;

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isFullWidth;
  final double height;
  final double borderRadius;
  final Gradient? gradient;
  final TextStyle? textStyle;
  final EdgeInsetsGeometry padding;
  final double minWidth;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null && !isLoading;
    final hasGradient = gradient != null && onPressed != null;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(borderRadius),
    );

    return SizedBox(
      width: isFullWidth ? double.infinity : null,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: hasGradient ? gradient : null,
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow:
              hasGradient
                  ? Theme.of(
                    context,
                  ).extension<AppColorsExtension>()?.primaryGlow
                  : null,
        ),
        child: ElevatedButton(
          onPressed: isEnabled ? onPressed : null,
          style:
              hasGradient
                  ? ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    disabledBackgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    minimumSize: Size(minWidth, height),
                    padding: padding,
                    shape: shape,
                  )
                  : ElevatedButton.styleFrom(
                    minimumSize: Size(minWidth, height),
                    padding: padding,
                    shape: shape,
                  ),
          child:
              isLoading
                  ? AppLoading(
                    size: 22,
                    color: Theme.of(context).colorScheme.onPrimary,
                  )
                  : Row(
                    mainAxisSize:
                        isFullWidth ? MainAxisSize.max : MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: AppSpacing.sm,
                    children: [
                      if (leading != null) leading!,
                      // Large text shrinks to fit instead of overflowing.
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(label, style: textStyle),
                        ),
                      ),
                      if (trailing != null) trailing!,
                    ],
                  ),
        ),
      ),
    );
  }
}
