import 'package:dio/dio.dart';
import 'package:mine_tags/api/api_exception.dart';
import 'package:mine_tags/api/constant.dart';
import 'package:mine_tags/api/dio_client.dart';
import '../model/location_model.dart';

class LocationService {
  final Dio _dio = DioClient().dio;

  Future<List<LocationModel>> getLocations() async {
    try {
      final response = await _dio.post(ApiConstants.location);

      if (response.statusCode == 200 || response.statusCode == 201) {
        List data = response.data;

        return data
            .map((json) => LocationModel.fromJson(json))
            .toList();
      } else {
        throw ApiException("Failed to load locations");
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