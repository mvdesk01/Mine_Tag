import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:mine_tags/core/constants/constant.dart';

import '../../../../core/network/dio_client.dart';
import '../models/payment_model.dart';

class PaymentService {
  final Dio _dio = DioClient().dio;

  Future<BillDeskResponse?> createOrder(
      String vehicleNo,
      String mobileNo) async {

    try {

      final response = await _dio.post(
        ApiConstants.payment,
        data: {
          "VehicleNo": vehicleNo,
          "MobileNo": mobileNo,
          "Amount": "129.46",
          "UserId": " "
        },
      );

      print("STATUS : ${response.statusCode}",);
      print("DATA : ${response.data}",);

      if (response.statusCode! >= 200 && response.statusCode! < 300) {

        if (response.data is List && response.data.isNotEmpty) {
          return BillDeskResponse.fromJson(
            response.data.first,
          );
        }

        if (response.data is Map) {
          return BillDeskResponse.fromJson(
            response.data,
          );
        }
      }

      return null;
    } on DioException catch (e) {
      print("ERROR STATUS : ${e.response?.statusCode}",);
      print("ERROR DATA : ${e.response?.data}",);
      rethrow;
    }
  }}
