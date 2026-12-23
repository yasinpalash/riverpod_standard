import 'package:equatable/equatable.dart';
import 'package:neos_finance/features/approvals/domain/entities/inbox.dart';

enum InboxSort { oldest, newest, highestAmount }

/// Filter and order of the inbox (P02, AP-01). The default shows everything,
/// oldest first.
class InboxQuery extends Equatable {
  const InboxQuery({
    this.types = const {},
    this.operatingUnit,
    this.from,
    this.to,
    this.sort = InboxSort.oldest,
  });

  /// Type codes; empty = all.
  final Set<String> types;

  /// Null = all units.
  final String? operatingUnit;

  /// Submitted range, both days included; null = open.
  final DateTime? from;
  final DateTime? to;
  final InboxSort sort;

  bool get isDefault => this == const InboxQuery();

  bool matches(InboxItem i) {
    final at = i.submittedAt;
    final day = DateTime(at.year, at.month, at.day);
    return (types.isEmpty || types.contains(i.typeCode)) &&
        (operatingUnit == null || operatingUnit == i.operatingUnit) &&
        (from == null || !day.isBefore(from!)) &&
        (to == null || !day.isAfter(to!));
  }

  /// Items without an amount go last under [InboxSort.highestAmount]; ties
  /// fall back to oldest first, then the number, so the order is stable.
  int compare(InboxItem a, InboxItem b) {
    final byDate = a.submittedAt.compareTo(b.submittedAt);
    final first = switch (sort) {
      InboxSort.oldest => byDate,
      InboxSort.newest => -byDate,
      InboxSort.highestAmount => (b.amount ?? -1).compareTo(a.amount ?? -1),
    };
    if (first != 0) return first;
    return byDate != 0 ? byDate : a.documentNo.compareTo(b.documentNo);
  }

  /// Nullable fields take a getter so they can be cleared: `from: () => null`.
  InboxQuery copyWith({
    Set<String>? types,
    String? Function()? operatingUnit,
    DateTime? Function()? from,
    DateTime? Function()? to,
    InboxSort? sort,
  }) => InboxQuery(
    types: types ?? this.types,
    operatingUnit: operatingUnit == null ? this.operatingUnit : operatingUnit(),
    from: from == null ? this.from : from(),
    to: to == null ? this.to : to(),
    sort: sort ?? this.sort,
  );

  @override
  List<Object?> get props => [types, operatingUnit, from, to, sort];
}
