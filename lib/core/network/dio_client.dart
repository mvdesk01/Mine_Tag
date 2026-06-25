import 'package:dio/dio.dart';
import 'package:mine_tags/core/constants/constant.dart';

class DioClient {
  static final DioClient _instance = DioClient._internal();

  factory DioClient() => _instance;

  late Dio dio;

  DioClient._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          print("REQUEST[${options.method}] => PATH: ${options.path}");
          print("Headers: ${options.headers}");
          print("Data: ${options.data}");

          return handler.next(options);
        },
        onResponse: (response, handler) {
          print(
              "RESPONSE[${response.statusCode}] => DATA: ${response.data}");

          return handler.next(response);
        },
        onError: (DioException e, handler) {
          print("ERROR[${e.response?.statusCode}] => ${e.message}");

          return handler.next(e);
        },
      ),
    );
  }
}