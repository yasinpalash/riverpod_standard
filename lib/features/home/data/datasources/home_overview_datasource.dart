import 'package:neos_finance/features/home/domain/entities/home_overview.dart';

/// Source of the home overview.
///
/// Only [HomeOverviewDemoDatasource] exists: the handoff names the data
/// (integration #1 pending summary, own-docs list, my decisions) but no
/// endpoint or payload yet. When the API spec arrives, add a remote
/// datasource with its own DTO and swap it in `home_di.dart`; nothing above
/// the repository changes.
abstract class HomeOverviewDatasource {
  Future<HomeOverview> fetchOverview();
}

/// Fixed demo data matching the handoff's H01 screen.
class HomeOverviewDemoDatasource implements HomeOverviewDatasource {
  const HomeOverviewDemoDatasource({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  @override
  Future<HomeOverview> fetchOverview() async {
    final now = _clock();
    final today = DateTime(now.year, now.month, now.day);
    return HomeOverview(
      companyName: 'Neos Trading Ltd.',
      pendingByType: const [
        PendingType(code: 'BILL', label: 'Bills', count: 5),
        PendingType(code: 'PR', label: 'Requisitions', count: 3),
        PendingType(code: 'PO', label: 'Purchase orders', count: 2),
        PendingType(code: 'VOUCHER', label: 'Vouchers', count: 1),
        PendingType(code: 'TRANSFER', label: 'Transfers', count: 1),
        PendingType(code: 'SUPPLIER', label: 'Suppliers', count: 0),
      ],
      oldestPending: const OldestPending(
        documentNo: 'BR-2026-00921',
        ageDays: 4,
      ),
      returned: const ReturnedSummary(
        count: 2,
        firstDocumentNo: 'PR-2026-00409',
      ),
      recentDecisions: [
        RecentDecision(
          documentNo: 'BR-2026-00932',
          typeLabel: 'Bill',
          status: 'APPROVED',
          decidedAt: today.add(const Duration(hours: 10, minutes: 12)),
        ),
        RecentDecision(
          documentNo: 'CP-2026-00405',
          typeLabel: 'Cash voucher',
          status: 'REJECTED',
          decidedAt: today.subtract(const Duration(hours: 7)),
        ),
      ],
      hasUnreadNotifications: true,
      quickLookupsEnabled: true,
    );
  }
}
