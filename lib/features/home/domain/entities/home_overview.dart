import 'package:equatable/equatable.dart';

/// Everything the home screen (H01) shows, per the handoff's DATA list:
/// pending count by type and the oldest item, the returned-to-me count, the
/// last decisions by me, and whether quick lookups are available.
class HomeOverview extends Equatable {
  const HomeOverview({
    required this.companyName,
    required this.pendingByType,
    required this.recentDecisions,
    this.oldestPending,
    this.returned,
    this.hasUnreadNotifications = false,
    this.quickLookupsEnabled = false,
  });

  /// One company per user, detected at sign-in; shown as plain text.
  final String companyName;
  final List<PendingType> pendingByType;
  final OldestPending? oldestPending;

  /// Own documents sent back for changes; null when there are none.
  final ReturnedSummary? returned;

  /// Newest first, at most five.
  final List<RecentDecision> recentDecisions;
  final bool hasUnreadNotifications;

  /// Phase 1 hides the tiles until the inquiry endpoints exist.
  final bool quickLookupsEnabled;

  int get pendingTotal => pendingByType.fold(0, (sum, t) => sum + t.count);

  @override
  List<Object?> get props => [
    companyName,
    pendingByType,
    oldestPending,
    returned,
    recentDecisions,
    hasUnreadNotifications,
    quickLookupsEnabled,
  ];
}

/// Pending documents of one approvable type ("5 Bills").
class PendingType extends Equatable {
  const PendingType({
    required this.code,
    required this.label,
    required this.count,
  });

  /// Backend document-type code, used to filter the inbox.
  final String code;

  /// Plural type name from the backend ("Purchase orders").
  final String label;
  final int count;

  @override
  List<Object?> get props => [code, label, count];
}

class OldestPending extends Equatable {
  const OldestPending({required this.documentNo, required this.ageDays});

  final String documentNo;
  final int ageDays;

  @override
  List<Object?> get props => [documentNo, ageDays];
}

class ReturnedSummary extends Equatable {
  const ReturnedSummary({required this.count, required this.firstDocumentNo});

  final int count;

  /// The oldest returned document, named on the card.
  final String firstDocumentNo;

  @override
  List<Object?> get props => [count, firstDocumentNo];
}

/// A decision the user made; [status] is the backend state word
/// (`APPROVED`, `REJECTED`, `RETURNED`).
class RecentDecision extends Equatable {
  const RecentDecision({
    required this.documentNo,
    required this.typeLabel,
    required this.status,
    required this.decidedAt,
  });

  final String documentNo;

  /// Singular type name from the backend ("Bill", "Cash voucher").
  final String typeLabel;
  final String status;
  final DateTime decidedAt;

  @override
  List<Object?> get props => [documentNo, typeLabel, status, decidedAt];
}
