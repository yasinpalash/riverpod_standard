import 'package:neos_finance/features/approvals/domain/entities/inbox.dart';

/// Source of the approval inbox.
///
/// Only [InboxDemoDatasource] exists: the handoff names integration #1
/// (unified pending approvals with counts per type) but no endpoint or
/// payload yet. When the spec arrives, add a remote datasource with its own
/// DTO and swap it in `approvals_di.dart`. If the endpoint pages or filters on
/// the server, `InboxQuery` becomes its parameter.
abstract class InboxDatasource {
  Future<Inbox> fetchInbox();
}

/// Fixed demo data: the five rows drawn on P01 plus more of the same types,
/// so the counts agree with the Home demo (5 · 3 · 2 · 1 · 1 · 0).
class InboxDemoDatasource implements InboxDatasource {
  const InboxDemoDatasource({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  static const _dhaka = 'Dhaka Warehouse';
  static const _gulshan = 'Gulshan Outlet';
  static const _head = 'Head Office';

  @override
  Future<Inbox> fetchInbox() async {
    final now = _clock();

    InboxItem item(
      String type,
      String label,
      String no,
      String requester,
      int daysAgo,
      int level,
      int levels, {
      num? amount,
      String unit = _dhaka,
      int? lines,
      String? to,
    }) => InboxItem(
      id: no,
      typeCode: type,
      typeLabel: label,
      documentNo: no,
      requester: requester,
      submittedAt: DateTime(now.year, now.month, now.day - daysAgo),
      operatingUnit: unit,
      level: level,
      levelCount: levels,
      amount: amount,
      lineCount: lines,
      destinationUnit: to,
    );

    InboxItem bill(
      String no,
      String by,
      int days,
      int level,
      num amount, [
      String unit = _dhaka,
    ]) => item(
      'BILL',
      'Bill',
      no,
      by,
      days,
      level,
      3,
      amount: amount,
      unit: unit,
    );

    return Inbox(
      fetchedAt: now,
      types: const [
        InboxType(code: 'BILL', label: 'Bills', shortLabel: 'Bills'),
        InboxType(
          code: 'PR',
          label: 'Requisitions',
          shortLabel: 'Requisitions',
        ),
        InboxType(code: 'PO', label: 'Purchase orders', shortLabel: 'POs'),
        InboxType(code: 'VOUCHER', label: 'Vouchers', shortLabel: 'Vouchers'),
        InboxType(
          code: 'TRANSFER',
          label: 'Stock transfers',
          shortLabel: 'Transfers',
        ),
        InboxType(
          code: 'SUPPLIER',
          label: 'Suppliers',
          shortLabel: 'Suppliers',
        ),
      ],
      items: [
        bill('BR-2026-00921', 'Nusrat K.', 4, 2, 346200),
        item(
          'PR',
          'Requisition',
          'PR-2026-00412',
          'Imran H.',
          3,
          1,
          2,
          amount: 58900,
        ),
        item(
          'PO',
          'Purchase order',
          'PO-2026-00331',
          'Tanvir S.',
          2,
          2,
          2,
          amount: 712400,
        ),
        item(
          'VOUCHER',
          'Cash voucher',
          'CP-2026-00410',
          'Ayesha M.',
          2,
          1,
          1,
          amount: 12750,
        ),
        item(
          'TRANSFER',
          'Stock transfer',
          'ST-2026-00207',
          'Sajib R.',
          1,
          1,
          1,
          lines: 14,
          to: _gulshan,
        ),
        bill('BR-2026-00924', 'Nusrat K.', 2, 2, 84500, _head),
        bill('BR-2026-00927', 'Farhan A.', 1, 1, 128750.5, _gulshan),
        bill('BR-2026-00930', 'Farhan A.', 1, 2, 19300),
        bill('BR-2026-00934', 'Nusrat K.', 0, 1, 1240000, _head),
        item(
          'PR',
          'Requisition',
          'PR-2026-00415',
          'Rumana B.',
          1,
          1,
          2,
          amount: 23400,
          unit: _gulshan,
        ),
        item(
          'PR',
          'Requisition',
          'PR-2026-00418',
          'Imran H.',
          0,
          2,
          2,
          amount: 145000,
        ),
        item(
          'PO',
          'Purchase order',
          'PO-2026-00336',
          'Tanvir S.',
          1,
          1,
          2,
          amount: 267800,
          unit: _head,
        ),
      ],
    );
  }
}
