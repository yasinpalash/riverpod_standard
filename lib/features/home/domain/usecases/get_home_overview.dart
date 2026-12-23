import 'package:neos_finance/core/typedefs/typedefs.dart';
import 'package:neos_finance/core/usecases/usecase.dart';
import 'package:neos_finance/features/home/domain/entities/home_overview.dart';
import 'package:neos_finance/features/home/domain/repositories/home_overview_repository.dart';

class GetHomeOverview extends UseCase<HomeOverview, NoParams> {
  const GetHomeOverview(this._repository);
  final HomeOverviewRepository _repository;

  @override
  ResultFuture<HomeOverview> call(NoParams params) =>
      _repository.fetchOverview();
}
