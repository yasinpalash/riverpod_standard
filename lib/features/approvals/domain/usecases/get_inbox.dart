import 'package:neos_finance/core/typedefs/typedefs.dart';
import 'package:neos_finance/core/usecases/usecase.dart';
import 'package:neos_finance/features/approvals/domain/entities/inbox.dart';
import 'package:neos_finance/features/approvals/domain/repositories/inbox_repository.dart';

class GetInbox extends UseCase<Inbox, NoParams> {
  const GetInbox(this._repository);
  final InboxRepository _repository;

  @override
  ResultFuture<Inbox> call(NoParams params) => _repository.fetchInbox();
}
