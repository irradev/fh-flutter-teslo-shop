import 'package:dio/dio.dart';

import '../../../../config/constants/environment.dart';
import '../../domain/domain.dart';
import '../infrastructure.dart';

class AuthDatasourceImpl implements AuthDatasource {
  final dio = Dio(BaseOptions(baseUrl: Environment.apiUrl));

  @override
  Future<User> checkAuthStatus(String token) async {
    try {
      final response = await dio.get('/auth/check-status',
          options: Options(headers: {'Authorization': 'Bearer $token'}));
      return UserMapper.jsonToEntity(response.data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw CustomException(e.response?.data['message'] ?? 'Token no válido');
      }
      throw Exception();
    } catch (e) {
      throw Exception();
    }
  }

  @override
  Future<User> login(String email, String password) async {
    try {
      final response = await dio.post('/auth/login', data: {
        'email': email,
        'password': password,
      });
      return UserMapper.jsonToEntity(response.data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        // throw WrongCredentialsException();
        throw CustomException(
            e.response?.data['message'] ?? 'Credenciales incorrectas');
      }
      if (e.type == DioExceptionType.connectionTimeout) {
        // throw ConnectionTimeoutException();
        throw CustomException('Revisar conexión a internet');
      }
      throw Exception();
    } catch (e) {
      throw Exception();
    }
  }

  @override
  Future<User> register(String email, String password, String fullName) {
    throw UnimplementedError();
  }
}
