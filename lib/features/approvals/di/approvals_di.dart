import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:neos_finance/features/approvals/data/datasources/inbox_datasource.dart';
import 'package:neos_finance/features/approvals/data/repositories/inbox_repository_impl.dart';
import 'package:neos_finance/features/approvals/domain/repositories/inbox_repository.dart';
import 'package:neos_finance/features/approvals/domain/usecases/get_inbox.dart';

// Composition root for the approvals feature. Demo data until the API spec
// exists: swap the datasource here and nothing else changes.
final inboxDatasourceProvider = Provider<InboxDatasource>(
  (ref) => const InboxDemoDatasource(),
);

final inboxRepositoryProvider = Provider<InboxRepository>(
  (ref) => InboxRepositoryImpl(ref.watch(inboxDatasourceProvider)),
);

final getInboxProvider = Provider(
  (ref) => GetInbox(ref.watch(inboxRepositoryProvider)),
);
