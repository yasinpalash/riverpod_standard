import 'package:neos_finance/core/typedefs/typedefs.dart';
import 'package:neos_finance/features/home/domain/entities/product_page.dart';

abstract class HomeRepository {
  ResultFuture<ProductPage> fetchProducts({
    required int skip,
    required int limit,
  });
  ResultFuture<ProductPage> searchProducts({
    required int skip,
    required int limit,
    required String query,
  });
}
