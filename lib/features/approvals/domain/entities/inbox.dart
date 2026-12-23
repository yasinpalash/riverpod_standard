import 'package:equatable/equatable.dart';
import 'package:neos_finance/features/approvals/domain/entities/inbox_query.dart';

/// The approval inbox (P01): every document waiting for the user's decision.
class Inbox extends Equatable {
  const Inbox({
    required this.types,
    required this.items,
    required this.fetchedAt,
  });

  /// The types this user can approve, in display order.
  final List<InboxType> types;
  final List<InboxItem> items;
  final DateTime fetchedAt;

  /// Operating units that have something waiting, by name.
  List<String> get units =>
      {for (final i in items) i.operatingUnit}.toList()..sort();

  /// The items matching [query], in its order.
  List<InboxItem> apply(InboxQuery query) =>
      items.where(query.matches).toList()..sort(query.compare);

  /// Items per type code under [query], ignoring its type selection: the
  /// numbers on the type chips.
  Map<String, int> countsByType(InboxQuery query) {
    final all = query.copyWith(types: const {});
    final counts = <String, int>{};
    for (final i in items.where(all.matches)) {
      counts[i.typeCode] = (counts[i.typeCode] ?? 0) + 1;
    }
    return counts;
  }

  @override
  List<Object?> get props => [types, items, fetchedAt];
}

/// A document type; both names come from the backend.
class InboxType extends Equatable {
  const InboxType({
    required this.code,
    required this.label,
    required this.shortLabel,
  });

  final String code;

  /// "Purchase orders" (filter sheet).
  final String label;

  /// "POs" (chips above the list).
  final String shortLabel;

  @override
  List<Object?> get props => [code, label, shortLabel];
}

/// One row (AP-03): type and age, level, number, amount, requester, date.
class InboxItem extends Equatable {
  const InboxItem({
    required this.id,
    required this.typeCode,
    required this.typeLabel,
    required this.documentNo,
    required this.requester,
    required this.submittedAt,
    required this.operatingUnit,
    required this.level,
    required this.levelCount,
    this.amount,
    this.currency = 'BDT',
    this.lineCount,
    this.destinationUnit,
  });

  final String id;
  final String typeCode;

  /// Singular name ("Cash voucher"); can be finer than the type.
  final String typeLabel;
  final String documentNo;
  final String requester;
  final DateTime submittedAt;
  final String operatingUnit;

  /// Current approval level, "L2 of 3".
  final int level;
  final int levelCount;

  /// Null for documents without a value (stock transfers show lines).
  final num? amount;
  final String currency;
  final int? lineCount;

  /// Receiving unit of a stock transfer.
  final String? destinationUnit;

  /// Whole calendar days waiting at [now].
  int ageDays(DateTime now) =>
      DateTime.utc(now.year, now.month, now.day)
          .difference(
            DateTime.utc(submittedAt.year, submittedAt.month, submittedAt.day),
          )
          .inDays;

  @override
  List<Object?> get props => [
    id,
    typeCode,
    typeLabel,
    documentNo,
    requester,
    submittedAt,
    operatingUnit,
    level,
    levelCount,
    amount,
    currency,
    lineCount,
    destinationUnit,
  ];
}
