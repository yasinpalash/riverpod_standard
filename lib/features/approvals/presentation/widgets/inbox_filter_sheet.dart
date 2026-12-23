import 'dart:async';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/theme/app_icons.dart';
import 'package:neos_finance/core/theme/app_spacing.dart';
import 'package:neos_finance/core/theme/custom_themes/app_text_styles.dart';
import 'package:neos_finance/core/utils/extensions/build_context_extensions.dart';
import 'package:neos_finance/core/widgets/app_button.dart';
import 'package:neos_finance/core/widgets/app_segmented_control.dart';
import 'package:neos_finance/features/approvals/domain/entities/inbox.dart';
import 'package:neos_finance/features/approvals/domain/entities/inbox_query.dart';
import 'package:neos_finance/l10n/l10n.dart';

/// P02 Inbox filter. Returns the new query, or null when dismissed.
Future<InboxQuery?> showInboxFilterSheet(
  BuildContext context, {
  required Inbox inbox,
  required InboxQuery query,
}) => showModalBottomSheet<InboxQuery>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  // Above the tab bar, as on P02.
  useRootNavigator: true,
  constraints: const BoxConstraints(maxWidth: AppLayout.formMaxWidth),
  builder: (_) => InboxFilterSheet(inbox: inbox, initial: query),
);

/// Edits a draft; nothing changes in the list until "Show n documents".
class InboxFilterSheet extends StatefulWidget {
  const InboxFilterSheet({
    required this.inbox,
    required this.initial,
    super.key,
  });

  final Inbox inbox;
  final InboxQuery initial;

  @override
  State<InboxFilterSheet> createState() => _InboxFilterSheetState();
}

class _InboxFilterSheetState extends State<InboxFilterSheet> {
  late InboxQuery _draft = widget.initial;

  void _update(InboxQuery q) => setState(() => _draft = q);

  void _toggleType(String code, bool on) => _update(
    _draft.copyWith(
      types: on ? {..._draft.types, code} : ({..._draft.types}..remove(code)),
    ),
  );

  Future<void> _pickDate({required bool isFrom}) async {
    final today = DateUtils.dateOnly(widget.inbox.fetchedAt);
    final last = isFrom ? _draft.to ?? today : today;
    final first =
        isFrom
            ? DateTime(today.year - 5)
            : _draft.from ?? DateTime(today.year - 5);
    final picked = await showDatePicker(
      context: context,
      initialDate: (isFrom ? _draft.from : _draft.to) ?? last,
      firstDate: first,
      lastDate: last,
    );
    if (picked == null || !mounted) return;
    _update(
      isFrom
          ? _draft.copyWith(from: () => picked)
          : _draft.copyWith(to: () => picked),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.colors;
    final l10n = context.l10n;
    final dates = DateFormat(
      'd MMM y',
      Localizations.localeOf(context).toString(),
    );
    final count = widget.inbox.apply(_draft).length;
    // Keep a chosen unit selectable even when nothing waits there any more.
    final units =
        {
            ...widget.inbox.units,
            if (_draft.operatingUnit != null) _draft.operatingUnit!,
          }.toList()
          ..sort();

    final caption = AppTextStyles.labelLarge.copyWith(color: s.onSurface);

    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.relaxed,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            l10n.inboxFilter,
                            style: AppTextStyles.titleLarge.copyWith(
                              color: s.onSurface,
                            ),
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed:
                            _draft.isDefault
                                ? null
                                : () => _update(const InboxQuery()),
                        child: Text(l10n.inboxReset),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.compact),
                  _SectionLabel(l10n.inboxDocumentType),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    children: [
                      for (final t in widget.inbox.types)
                        FilterChip(
                          label: Text(t.label),
                          selected: _draft.types.contains(t.code),
                          onSelected: (on) => _toggleType(t.code, on),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.inboxTypesHint,
                    style: AppTextStyles.labelSmall
                        .withWeight(FontWeight.w400)
                        .copyWith(color: context.appColors.muted),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(l10n.inboxOperatingUnit, style: caption),
                  const SizedBox(height: AppSpacing.sm),
                  DropdownButtonFormField<String?>(
                    // A new key applies "Reset" to the form field's own state.
                    key: ValueKey(_draft.operatingUnit),
                    initialValue: _draft.operatingUnit,
                    isExpanded: true,
                    icon: const Icon(AppIcons.chevronDown),
                    style: AppTextStyles.bodyLarge.copyWith(color: s.onSurface),
                    items: [
                      DropdownMenuItem(child: Text(l10n.homeAllUnits)),
                      for (final u in units)
                        DropdownMenuItem(value: u, child: Text(u)),
                    ],
                    onChanged:
                        (u) => _update(_draft.copyWith(operatingUnit: () => u)),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    spacing: AppSpacing.sm,
                    children: [
                      Expanded(
                        child: _DateField(
                          label: l10n.inboxSubmittedFrom,
                          value:
                              _draft.from == null
                                  ? l10n.inboxAnyDate
                                  : dates.format(_draft.from!),
                          onTap: () => unawaited(_pickDate(isFrom: true)),
                        ),
                      ),
                      Expanded(
                        child: _DateField(
                          label: l10n.inboxSubmittedTo,
                          value:
                              _draft.to == null
                                  ? l10n.inboxToday
                                  : dates.format(_draft.to!),
                          onTap: () => unawaited(_pickDate(isFrom: false)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _SectionLabel(l10n.inboxSort),
                  const SizedBox(height: AppSpacing.sm),
                  AppSegmentedControl<InboxSort>(
                    segments: [
                      AppSegment(
                        value: InboxSort.oldest,
                        label: l10n.inboxSortOldest,
                      ),
                      AppSegment(
                        value: InboxSort.newest,
                        label: l10n.inboxSortNewest,
                      ),
                      AppSegment(
                        value: InboxSort.highestAmount,
                        label: l10n.inboxSortAmount,
                      ),
                    ],
                    selected: _draft.sort,
                    onChanged: (v) => _update(_draft.copyWith(sort: v)),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.relaxed,
              AppSpacing.md,
              AppSpacing.relaxed,
              AppSpacing.lg,
            ),
            child: AppButton(
              label: l10n.inboxShow(count),
              gradient: context.appColors.primaryGradient,
              borderRadius: AppRadius.md,
              onPressed: () => Navigator.of(context).pop(_draft),
            ),
          ),
        ],
      ),
    );
  }
}

/// "DOCUMENT TYPE": 12 / 500 capitals.
class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    semanticsLabel: text,
    style: AppTextStyles.labelSmall.copyWith(
      color: context.colors.onSurfaceVariant,
    ),
  );
}

/// A labelled field that opens the date picker.
class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.colors;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              label,
              style: AppTextStyles.labelLarge.copyWith(color: s.onSurface),
            ),
            const SizedBox(height: AppSpacing.sm),
            InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: InputDecorator(
                decoration: const InputDecoration(),
                child: Text(
                  value,
                  style: AppTextStyles.bodyLarge.copyWith(color: s.onSurface),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
