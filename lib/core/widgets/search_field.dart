import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/theme/app_icons.dart';
import 'package:neos_finance/core/theme/app_spacing.dart';
import 'package:neos_finance/core/theme/custom_themes/app_text_styles.dart';
import 'package:neos_finance/core/utils/extensions/build_context_extensions.dart';

/// Search box of Lookup (D01) and lists: the app's field style (white,
/// radius 14, 2 px blue border when focused), a search icon in front and,
/// at the end, an optional muted note ("0.4 s") plus a clear button once
/// there is text.
///
/// [onChanged] is debounced ([debounce], 300 ms) so a list is not queried on
/// every key press; [onSubmitted] fires at once.
class SearchField extends StatefulWidget {
  const SearchField({
    required this.hintText,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.trailingText,
    this.autofocus = false,
    this.debounce = const Duration(milliseconds: 300),
    super.key,
  });

  final String hintText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// Small muted text at the end, e.g. how long the search took.
  final String? trailingText;
  final bool autofocus;
  final Duration debounce;

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  late final TextEditingController _controller =
      widget.controller ?? TextEditingController();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onText);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.removeListener(_onText);
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  void _onText() => setState(() {}); // shows / hides the clear button

  void _changed(String text) {
    _timer?.cancel();
    if (widget.onChanged == null) return;
    _timer = Timer(widget.debounce, () => widget.onChanged!(text));
  }

  void _clear() {
    _controller.clear();
    _timer?.cancel();
    widget.onChanged?.call('');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final hasText = _controller.text.isNotEmpty;
    final note = widget.trailingText;

    return TextField(
      controller: _controller,
      autofocus: widget.autofocus,
      textInputAction: TextInputAction.search,
      onChanged: _changed,
      onSubmitted: (v) {
        _timer?.cancel();
        widget.onSubmitted?.call(v);
      },
      style: AppTextStyles.bodyMedium.copyWith(color: context.colors.onSurface),
      decoration: InputDecoration(
        hintText: widget.hintText,
        prefixIcon: const Icon(AppIcons.lookup, size: AppSpacing.relaxed),
        suffixIcon:
            !hasText && note == null
                ? null
                : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (note != null)
                      Padding(
                        padding: EdgeInsetsDirectional.only(
                          end: hasText ? 0 : AppSpacing.md,
                        ),
                        child: Text(
                          note,
                          style: AppTextStyles.labelSmall
                              .withWeight(FontWeight.w400)
                              .copyWith(color: c.muted),
                        ),
                      ),
                    if (hasText)
                      IconButton(
                        onPressed: _clear,
                        tooltip:
                            MaterialLocalizations.of(
                              context,
                            ).deleteButtonTooltip,
                        icon: const Icon(
                          AppIcons.close,
                          size: AppSpacing.md + 2,
                        ),
                      ),
                  ],
                ),
      ),
    );
  }
}
