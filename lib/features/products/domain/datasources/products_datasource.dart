import '../entities/product.dart';

abstract class ProductsDataSource {
  Future<List<Product>> getProductsByPage({int limit = 10, int offset = 0});
  Future<Product> getProductById(String id);
  Future<List<Product>> searchProductByTerm(String term);
  Future<Product> createOrUpdateProduct(Map<String, dynamic> productLike);
  // Future<Product> createProduct(Map<String, dynamic> productLike);
  // Future<Product> updateProduct(String id, Map<String, dynamic> productLike);
  // Future<void> deleteProduct(String id);
}
