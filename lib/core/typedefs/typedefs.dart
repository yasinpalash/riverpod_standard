import 'package:neos_finance/core/errors/failures.dart';
import 'package:neos_finance/core/result/either.dart';

/// Async result of a domain operation: a [Failure] or a value.
typedef ResultFuture<T> = Future<Either<Failure, T>>;

/// Sync result of a domain operation.
typedef Result<T> = Either<Failure, T>;

typedef DataMap = Map<String, dynamic>;
