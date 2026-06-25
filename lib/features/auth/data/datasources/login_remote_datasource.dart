import 'package:dio/dio.dart';
import 'package:mine_tags/core/network/api_exception.dart';
import 'package:mine_tags/core/network/dio_client.dart';
import 'package:mine_tags/features/auth/data/models/login_model.dart';
import 'package:mine_tags/core/utils/log_file_manager.dart';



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
      LogFileManager.writeLog("login ${response.statusCode}");


      if (response.statusCode == 201) {
        final data = response.data;

        if (data is List && data.isNotEmpty) {
          final firstItem = data[0];
          LogFileManager.writeLog("login success");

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
      LogFileManager.writeLog("login diao $e");


      throw ApiException(
        e.response?.data.toString() ??
            e.message ??
            "Login Failed",
      );
    }
  }
}