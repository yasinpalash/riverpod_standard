import 'package:neos_finance/core/typedefs/typedefs.dart';
import 'package:neos_finance/features/approvals/domain/entities/inbox.dart';

abstract class InboxRepository {
  ResultFuture<Inbox> fetchInbox();
}
