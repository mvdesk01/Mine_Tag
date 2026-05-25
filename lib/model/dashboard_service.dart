
import 'package:dio/dio.dart';
import 'package:mine_tags/api/api_exception.dart';
import 'package:mine_tags/api/dio_client.dart';
import 'package:mine_tags/model/dashboard_model.dart';

class DashboardService {

  final Dio _dio = DioClient().dio;

  Future<List<DashboardModel>> getDashboardDetails({
    required String username,
  }) async {

    try {

      final response = await _dio.post(

        "RegistrationDetails",

        data: {
          "UserName": username,
        },
      );

      if (response.statusCode == 201) {

        List data = response.data;

        return data
            .map((json) => DashboardModel.fromJson(json))
            .toList();

      } else {

        throw ApiException(
          "Failed to load dashboard details",
        );
      }

    } on DioException catch (e) {

      throw ApiException(
        e.response?.data.toString() ??
            e.message ??
            "Something went wrong",
      );

    } catch (e) {

      throw ApiException(e.toString());
    }
  }
}