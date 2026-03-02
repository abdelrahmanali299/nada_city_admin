import 'package:dio/dio.dart';
import 'package:reelstate/core/services/function/handle_dio_exception.dart';

class ApiServices {
  static late Dio dio;

  static void init() {
    dio = Dio(BaseOptions());
  }

  static Future<dynamic> get({required String path}) async {
    try {
      var res = await dio.get(path);
      return res.data;
    } on DioException catch (e) {
      handleDioException(e);
    }
  }

  static Future<dynamic> post({
    required String path,
    required dynamic body,
    Options? options,
  }) async {
    try {
      var res = await dio.post(path, data: body, options: options);
      return res.data;
    } on DioException catch (e) {
      handleDioException(e);
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  static Future<dynamic> delete({
    required String path,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      var res = await dio.delete(path, queryParameters: queryParameters);
      return res.data;
    } on DioException catch (e) {
      handleDioException(e);
    }
  }
}
