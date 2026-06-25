// ==========================================
// vehicle_registration_api_service.dart
// ==========================================

import 'package:dio/dio.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:mine_tags/core/network/api_exception.dart';
import 'package:mine_tags/core/constants/constant.dart';
import 'package:mine_tags/core/network/dio_client.dart';
import 'package:mine_tags/features/vehicle_registration/data/models/registration_model.dart';
import 'package:mine_tags/core/utils/log_file_manager.dart';

class VehicleRegistrationApiService {

  final Dio _dio = DioClient().dio;

  Future<VehicleRegistrationModel?> registerVehicle({

    required VehicleRegistrationModel model,

  }) async {

    try {

      final requestBody = model.toJson();

      // =====================================
      // SAFE IMAGE LOGGING
      // =====================================

      String doc1 =
          requestBody['DocumentID1'] ?? "";

      String doc2 =
          requestBody['DocumentID2'] ?? "";

      String doc3 =
          requestBody['DocumentID3'] ?? "";

      // =====================================
      // REQUEST LOGS
      // =====================================

      print(
          "================================");

      print("REGISTRATION API START");

      print(
          "================================");

      print(
          "REQUEST URL : "
              "${ApiConstants.baseUrl}"
              "${ApiConstants.vehicleRegistration}");

      // =====================================
      // NORMAL FIELDS
      // =====================================

      print("RegID : ${requestBody['RegID']}");

      print(
          "VehicleNo : "
              "${requestBody['VehicleNo']}");

      print(
          "MobileNo : "
              "${requestBody['MobileNo']}");

      print(
          "TagSerialNo : "
              "${requestBody['TagSerialNo']}");

      print(
          "RequestMode : "
              "${requestBody['RequestMode']}");

      print(
          "TransactionAmt : "
              "${requestBody['TransactionAmt']}");

      print(
          "TransactionID : "
              "${requestBody['TransactionID']}");

      print(
          "TransactionDate : "
              "${requestBody['TransactionDate']}");

      print(
          "Latitude : "
              "${requestBody['Latitude']}");

      print(
          "Longitude : "
              "${requestBody['Longitude']}");

      print(
          "Status : "
              "${requestBody['Status']}");

      print(
          "EntryBy : "
              "${requestBody['EntryBy']}");
      print("flag : "" ${requestBody['Flag']}");
      print("locationID : "" ${requestBody['LocationID']}");

      // =====================================
      // IMAGE DEBUGGING
      // =====================================

      print(
          "DOC1 LENGTH : ${doc1.length}");

      if (doc1.length > 100) {

        print(
            "DOC1 START : "
                "${doc1.substring(0, 100)}");

        print(
            "DOC1 END : "
                "${doc1.substring(doc1.length - 100)}");
      }

      // =====================================

      print(
          "DOC2 LENGTH : ${doc2.length}");

      if (doc2.length > 100) {

        print(
            "DOC2 START : "
                "${doc2.substring(0, 100)}");

        print(
            "DOC2 END : "
                "${doc2.substring(doc2.length - 100)}");
      }

      // =====================================

      if (doc3.isNotEmpty) {

        print(
            "DOC3 LENGTH : ${doc3.length}");

        if (doc3.length > 100) {

          print(
              "DOC3 START : "
                  "${doc3.substring(0, 100)}");

          print(
              "DOC3 END : "
                  "${doc3.substring(doc3.length - 100)}");
        }
      }

      print(
          "================================");

      // =====================================
      // API CALL
      // =====================================

      final response = await _dio.post(

        ApiConstants.vehicleRegistration,

        data: requestBody,
      );

      // =====================================
      // RESPONSE LOGS
      // =====================================

      print(
          "================================");

      print(
          "REGISTRATION STATUS : "
              "${response.statusCode}");

      print(
          "RESPONSE TYPE : "
              "${response.data.runtimeType}");

      print(
          "RESPONSE DATA : "
              "${response.data}");

      print(
          "RESPONSE HEADERS : "
              "${response.headers}");

      print(
          "================================");

      // =====================================
      // SUCCESS
      // =====================================

      if (response.statusCode == 201) {

        final data = response.data;

        // =================================
        // IF API RETURNS LIST
        // =================================
        LogFileManager.writeLog("registration success");

        if (data is List && data.isNotEmpty) {

          final firstItem = data[0];
          LogFileManager.writeLog("first item");

          print("FIRST ITEM : $firstItem");
          //Fluttertoast.showToast(msg: firstItem);

          return VehicleRegistrationModel(

            regID: model.regID,
            locationID: model.locationID,

            vehicleNo: model.vehicleNo,
              engineno: model.engineno,
              chassisno: model.chassisno,

            mobileNo: model.mobileNo,

            tagSerialNo: model.tagSerialNo,

            documentID1: model.documentID1,

            documentID2: model.documentID2,

            documentID3: model.documentID3,

            requestMode: model.requestMode,

            transactionAmt:
            model.transactionAmt,

            transactionID:
            model.transactionID,

            transactionDate:
            model.transactionDate,

            latitude: model.latitude,

            longitude: model.longitude,

            status: model.status,

            entryBy: model.entryBy,
            flag: model.flag,
            syncStatus: model.syncStatus,
            outMsg:
            firstItem['OutMsg']
                ?.toString(),
          );
        }

        // =================================
        // IF API RETURNS MAP
        // =================================

        if (data is Map<String, dynamic>) {

          return VehicleRegistrationModel(

            regID: model.regID,
            locationID: model.locationID,

            vehicleNo: model.vehicleNo,
            engineno: model.engineno,
            chassisno: model.chassisno,

            mobileNo: model.mobileNo,

            tagSerialNo: model.tagSerialNo,

            documentID1: model.documentID1,

            documentID2: model.documentID2,

            documentID3: model.documentID3,

            requestMode: model.requestMode,

            transactionAmt:
            model.transactionAmt,

            transactionID:
            model.transactionID,

            transactionDate:
            model.transactionDate,

            latitude: model.latitude,

            longitude: model.longitude,

            status: model.status,

            entryBy: model.entryBy,
            syncStatus: model.syncStatus,
            flag: model.flag,

            outMsg:
            data['OutMsg']?.toString(),
          );
        }
      }

      return null;

    } on DioException catch (e) {
      LogFileManager.writeLog("registration dioa $e");


      print(
          "================================");

      print("DIO EXCEPTION");

      print(
          "STATUS CODE : "
              "${e.response?.statusCode}");

      print(
          "ERROR MESSAGE : "
              "${e.message}");

      print(
          "SERVER RESPONSE BODY : "
              "${e.response?.data}");

      print(
          "ERROR HEADERS : "
              "${e.response?.headers}");

      print(
          "ERROR REQUEST : "
              "${e.requestOptions.data}");

      print(
          "================================");

      throw ApiException(e.response?.data.toString() ?? e.message ?? "Vehicle Registration Failed",);

    } catch (e) {
    LogFileManager.writeLog("registration catch $e");


    print("NORMAL EXCEPTION : $e");


      throw ApiException(e.toString(),
      );
    }
  }
}