import 'package:neos_finance/core/typedefs/typedefs.dart';
import 'package:neos_finance/features/home/domain/entities/home_overview.dart';

abstract class HomeOverviewRepository {
  ResultFuture<HomeOverview> fetchOverview();
}
