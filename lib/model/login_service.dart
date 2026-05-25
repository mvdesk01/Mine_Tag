import 'package:dio/dio.dart';
import 'package:mine_tags/api/api_exception.dart';
import 'package:mine_tags/api/dio_client.dart';
import 'package:mine_tags/model/login_model.dart';



class AuthApiService {

  final Dio _dio = DioClient().dio;

  Future<UserModel?> login({
    required String username,
    required String password,
  }) async {

    try {

      final response = await _dio.post(
        'UserAuthentication',
        data: {
          "UserName": username,
          "Password": password,
        },
      );

      print("LOGIN STATUS : ${response.statusCode}");
      print("LOGIN RESPONSE : ${response.data}");

      if (response.statusCode == 201) {
        final data = response.data;

        if (data is List && data.isNotEmpty) {
          final firstItem = data[0];

          print("FIRST ITEM : $firstItem");
          // ===================================
          // LOGIN FAILED
          // ===================================

          if (firstItem['OutMsg'] == null) {
            return null;
          }

          // ===================================
          // LOGIN SUCCESS
          // ===================================

          return UserModel(
            userName: username,
            password: password,
            outMsg:
            firstItem['OutMsg']
                .toString(),
          );
        }
      }

      return null;

    } on DioException catch (e) {

      throw ApiException(
        e.response?.data.toString() ??
            e.message ??
            "Login Failed",
      );
    }
  }
}