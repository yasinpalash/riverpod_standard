import 'package:riverpod_standard/core/network/api_response_parser.dart';
import 'package:riverpod_standard/core/network/api_service.dart';
import 'package:riverpod_standard/core/result/either.dart';
import 'package:riverpod_standard/features/home/data/models/product_model.dart';

abstract class HomeDatasource {
  /// Both methods throw an [AppException] on failure.
  Future<ProductPageModel> fetchPaginatedProducts({
    required int skip,
    required int limit,
  });
  Future<ProductPageModel> searchPaginatedProducts({
    required int skip,
    required int limit,
    required String query,
  });
}

class HomeRemoteDatasource extends HomeDatasource {
  HomeRemoteDatasource(this.networkService);
  static const _productsPath = '/products';
  static const _searchPath = '/products/search';
  static const _skipQuery = 'skip';
  static const _limitQuery = 'limit';
  static const _searchQuery = 'q';

  final ApiService networkService;

  @override
  Future<ProductPageModel> fetchPaginatedProducts({
    required int skip,
    required int limit,
  }) async {
    final result = await networkService.get<ProductPageModel>(
      _productsPath,
      queryParameters: {_skipQuery: skip, _limitQuery: limit},
      parser: _parse,
    );
    return result.getOrThrow();
  }

  @override
  Future<ProductPageModel> searchPaginatedProducts({
    required int skip,
    required int limit,
    required String query,
  }) async {
    final result = await networkService.get<ProductPageModel>(
      _searchPath,
      queryParameters: {
        _searchQuery: query,
        _skipQuery: skip,
        _limitQuery: limit,
      },
      parser: _parse,
    );
    return result.getOrThrow();
  }

  ProductPageModel _parse(dynamic json) =>
      ProductPageModel.fromJson(coerceJsonMap(json));
}
