import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:neos_finance/features/home/data/datasources/home_overview_datasource.dart';
import 'package:neos_finance/features/home/data/datasources/home_remote_data_source.dart';
import 'package:neos_finance/features/home/data/repositories/home_overview_repository_impl.dart';
import 'package:neos_finance/features/home/data/repositories/home_repository_impl.dart';
import 'package:neos_finance/features/home/domain/repositories/home_overview_repository.dart';
import 'package:neos_finance/features/home/domain/repositories/home_repository.dart';
import 'package:neos_finance/features/home/domain/usecases/get_home_overview.dart';
import 'package:neos_finance/features/home/domain/usecases/product_usecases.dart';
import 'package:neos_finance/shared/providers/network_providers.dart';

// Composition root for the home feature.
final homeDatasourceProvider = Provider<HomeDatasource>(
  (ref) => HomeRemoteDatasource(ref.watch(apiServiceProvider)),
);

final homeRepositoryProvider = Provider<HomeRepository>(
  (ref) => HomeRepositoryImpl(ref.watch(homeDatasourceProvider)),
);

final fetchProductsProvider = Provider(
  (ref) => FetchProducts(ref.watch(homeRepositoryProvider)),
);
final searchProductsProvider = Provider(
  (ref) => SearchProducts(ref.watch(homeRepositoryProvider)),
);

// Home overview (H01). Demo data until the API spec exists: swap the
// datasource here and nothing else changes.
final homeOverviewDatasourceProvider = Provider<HomeOverviewDatasource>(
  (ref) => const HomeOverviewDemoDatasource(),
);

final homeOverviewRepositoryProvider = Provider<HomeOverviewRepository>(
  (ref) =>
      HomeOverviewRepositoryImpl(ref.watch(homeOverviewDatasourceProvider)),
);

final getHomeOverviewProvider = Provider(
  (ref) => GetHomeOverview(ref.watch(homeOverviewRepositoryProvider)),
);
