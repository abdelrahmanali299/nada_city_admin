import 'package:dio/dio.dart';
import 'package:nada_city_admin/core/errors/exception.dart';

handleDioException(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
      throw ServerException(message: e.message!);

    case DioExceptionType.sendTimeout:
      throw ServerException(message: e.message!);

    case DioExceptionType.receiveTimeout:
      throw ServerException(message: e.message!);

    case DioExceptionType.badCertificate:
      throw ServerException(message: e.message!);

    case DioExceptionType.cancel:
      throw ServerException(message: e.message!);

    case DioExceptionType.connectionError:
      throw ServerException(message: e.message!);

    case DioExceptionType.unknown:
      throw ServerException(message: e.message!);

    case DioExceptionType.badResponse:
      switch (e.response!.statusCode) {
        case 400:
          throw ServerException(message: e.message!);
        case 401:
          throw ServerException(message: e.message!);
        case 403:
          throw ServerException(message: e.message!);
        case 404:
          throw ServerException(message: e.message!);
        case 409:
          throw ServerException(message: e.message!);
        case 500:
          throw ServerException(message: e.message!);
        default:
          throw ServerException(message: e.message!);
      }
  }
}
