import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:neos_finance/core/usecases/usecase.dart';
import 'package:neos_finance/features/approvals/di/approvals_di.dart';
import 'package:neos_finance/features/approvals/domain/entities/inbox.dart';
import 'package:neos_finance/features/approvals/domain/entities/inbox_query.dart';

/// The approval inbox (P01). An error is the `Failure` itself; after a failed
/// refresh `.value` still holds the last list.
final inboxProvider = FutureProvider.autoDispose<Inbox>((ref) async {
  final result = await ref.watch(getInboxProvider)(const NoParams());
  return result.fold((failure) => throw failure, (inbox) => inbox);
});

/// Current filter and sort. Home's type tiles set it before opening the tab.
final inboxQueryProvider =
    NotifierProvider.autoDispose<InboxQueryNotifier, InboxQuery>(
      InboxQueryNotifier.new,
    );

class InboxQueryNotifier extends Notifier<InboxQuery> {
  @override
  InboxQuery build() => const InboxQuery();

  void set(InboxQuery query) => state = query;

  void reset() => state = const InboxQuery();

  /// Chip tap: only [code], or every type when null. Keeps the rest.
  void showType(String? code) =>
      state = state.copyWith(types: code == null ? const {} : {code});
}
