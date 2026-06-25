
import 'package:dio/dio.dart';
import 'package:mine_tags/core/network/api_exception.dart';
import 'package:mine_tags/core/network/dio_client.dart';
import 'package:mine_tags/features/dashboard/data/models/dashboard_model.dart';
import 'package:mine_tags/core/utils/log_file_manager.dart';

class DashboardService {

  final Dio _dio = DioClient().dio;

  Future<List<DashboardModel>> getDashboardDetails({
    required String username,
  }) async {

    try {

      final response = await _dio.post("RegistrationDetails",
        data: {
          "UserName": username,
        },
      );

      if (response.statusCode == 201) {

        List data = response.data;
        LogFileManager.writeLog("dashboard service");
        LogFileManager1.writeLogg("dashboard service");



        return data.map((json) => DashboardModel.fromJson(json)).toList();


      } else {
        LogFileManager.writeLog("dashboard else");
        LogFileManager1.writeLogg("dashboard else");


        throw ApiException("Failed to load dashboard details",);
      }

    } on DioException catch (e) {
      LogFileManager.writeLog("dashboard dioexception $e");
      LogFileManager1.writeLogg("dashboard dioexception $e");


      throw ApiException(e.response?.data.toString() ?? e.message ?? "Something went wrong",);

    } catch (e) {
      LogFileManager.writeLog("dashboard cache $e");
      LogFileManager1.writeLogg("dashboard cache $e");


      throw ApiException(e.toString());
    }
  }
}