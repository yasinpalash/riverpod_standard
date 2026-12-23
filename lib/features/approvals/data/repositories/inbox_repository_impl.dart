import 'package:neos_finance/core/errors/exception_mapper.dart';
import 'package:neos_finance/core/typedefs/typedefs.dart';
import 'package:neos_finance/features/approvals/data/datasources/inbox_datasource.dart';
import 'package:neos_finance/features/approvals/domain/entities/inbox.dart';
import 'package:neos_finance/features/approvals/domain/repositories/inbox_repository.dart';

class InboxRepositoryImpl implements InboxRepository {
  const InboxRepositoryImpl(this._datasource);
  final InboxDatasource _datasource;

  @override
  ResultFuture<Inbox> fetchInbox() =>
      ExceptionMapper.guard(_datasource.fetchInbox);
}
