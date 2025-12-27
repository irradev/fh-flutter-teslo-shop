import 'package:dio/dio.dart';

import '../../../../config/constants/environment.dart';
import '../../domain/domain.dart';
import '../errors/product_errors.dart';
import '../mappers/product_mapper.dart';

class ProductsDataSourceImpl implements ProductsDataSource {
  late final Dio dio;
  final String accessToken;

  ProductsDataSourceImpl({required this.accessToken})
      : dio = Dio(BaseOptions(baseUrl: Environment.apiUrl, headers: {
          'Authorization': 'Bearer $accessToken',
          'Content-Type': 'application/json'
        }));

  Future<String> _uploadImage(String path) async {
    try {
      final fileName = path.split('/').last;
      final FormData formData = FormData.fromMap({
        'file': MultipartFile.fromFileSync(path, filename: fileName),
      });

      final response = await dio.post('/files/product', data: formData);
      return response.data['image'];
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<List<String>> _uploadImages(List<String> images) async {
    final photosToUpload =
        images.where((image) => image.contains('/')).toList();
    final photosToIgnore =
        images.where((image) => !image.contains('/')).toList();

    if (photosToUpload.isEmpty) return images;

    final List<Future<String>> uploadJob =
        photosToUpload.map(_uploadImage).toList();

    final newImages = await Future.wait(uploadJob);

    return [...photosToIgnore, ...newImages];
  }

  @override
  Future<List<Product>> getProductsByPage(
      {int limit = 10, int offset = 0}) async {
    final response = await dio.get<List>('/products',
        queryParameters: {'limit': limit, 'offset': offset});

    final List<Product> products = [];

    for (final product in response.data ?? []) {
      products.add(ProductMapper.jsonToEntity(product));
    }

    return products;
  }

  @override
  Future<Product> getProductById(String id) async {
    try {
      final response = await dio.get('/products/$id');
      return ProductMapper.jsonToEntity(response.data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw ProductNotFound();
      }
      throw Exception(e);
    } catch (e) {
      throw Exception(e);
    }
  }

  @override
  Future<List<Product>> searchProductByTerm(String term) {
    throw UnimplementedError();
  }

  @override
  Future<Product> createOrUpdateProduct(
      Map<String, dynamic> productLike) async {
    try {
      final String? productId = productLike['id'];
      final String method = productId == null ? 'POST' : 'PATCH';
      final String url =
          productId == null ? '/products' : '/products/$productId';

      productLike.remove('id');
      productLike['images'] =
          await _uploadImages(productLike['images'] as List<String>);

      // throw Exception('Temporaly disabled');

      final response = await dio.request(
        url,
        data: productLike,
        options: Options(
          method: method,
        ),
      );

      return ProductMapper.jsonToEntity(response.data);
    } catch (e) {
      throw Exception(e);
    }
  }
}
