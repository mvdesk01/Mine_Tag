import 'package:dio/dio.dart';
import 'package:mine_tags/core/network/api_exception.dart';
import 'package:mine_tags/core/constants/constant.dart';
import 'package:mine_tags/core/network/dio_client.dart';
import 'package:mine_tags/core/utils/log_file_manager.dart';
import '../models/location_model.dart';

class LocationService {
  final Dio _dio = DioClient().dio;

  Future<List<LocationModel>> getLocations() async {
    try {
      final response = await _dio.post(ApiConstants.location);

      if (response.statusCode == 200 || response.statusCode == 201) {
        List data = response.data;
        LogFileManager.writeLog("location success");

        return data
            .map((json) => LocationModel.fromJson(json))
            .toList();
      } else {
        LogFileManager.writeLog("location else");

        throw ApiException("Failed to load locations");
      }
    } on DioException catch (e) {
      LogFileManager.writeLog("location dioa exception $e");

      throw ApiException(
        e.response?.data.toString() ??
            e.message ??
            "Something went wrong",
      );
    } catch (e) {
      LogFileManager.writeLog("location service $e");

      throw ApiException(e.toString());
    }
  }
}