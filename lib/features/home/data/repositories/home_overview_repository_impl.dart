import 'package:neos_finance/core/errors/exception_mapper.dart';
import 'package:neos_finance/core/typedefs/typedefs.dart';
import 'package:neos_finance/features/home/data/datasources/home_overview_datasource.dart';
import 'package:neos_finance/features/home/domain/entities/home_overview.dart';
import 'package:neos_finance/features/home/domain/repositories/home_overview_repository.dart';

class HomeOverviewRepositoryImpl implements HomeOverviewRepository {
  const HomeOverviewRepositoryImpl(this._datasource);
  final HomeOverviewDatasource _datasource;

  @override
  ResultFuture<HomeOverview> fetchOverview() =>
      ExceptionMapper.guard(_datasource.fetchOverview);
}
