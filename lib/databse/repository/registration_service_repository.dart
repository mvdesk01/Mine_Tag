// ==========================================
// vehicle_registration_repository.dart
// ==========================================

import 'package:mine_tags/databse/qlite_service/registration_sqlite.dart';
import 'package:mine_tags/model/registration_model.dart';
import 'package:mine_tags/model/registration_service.dart';
import 'package:mine_tags/service/network_helper.dart';
import 'package:mine_tags/service/sms_service.dart';
import 'package:mine_tags/service/whatsapp_message_service.dart';



class VehicleRegistrationRepository {

  final VehicleRegistrationApiService
  apiService =
  VehicleRegistrationApiService();

  final VehicleRegistrationLocalService localService = VehicleRegistrationLocalService();

  Future<String> registerVehicle({

    required VehicleRegistrationModel model,

  }) async {

    bool hasInternet =
    await NetworkHelper.hasInternet();

    // ====================================
    // INTERNET AVAILABLE
    // ====================================

    if (hasInternet) {
      print("SYNC API CALLED2");

      try {

        final response =
        await apiService.registerVehicle(
          model: model,
        );

        if (response != null) {

          if (model.transactionID == "CASH") {

            // await SmsService.sendConfirmationSMS(
            //
            //   mobileNo: model.mobileNo,
            //
            //   vehicleNo: model.vehicleNo,
            // );
            await WhatsAppService.sendWhatsAppMessage(
              mobileNo: model.mobileNo,
              vehicleNo: model.vehicleNo,
            );
          }

          return response.outMsg ??
              "SUCCESS";
        }

        return "FAILED";

      } catch (e) {

        print(
            "API FAILED -> SAVING OFFLINE");

        // SAVE OFFLINE
        await localService.saveRegistration(
          model,
        );

        return
          "OFFLINE";
      }
    }

    // ====================================
    // NO INTERNET
    // ====================================

    print(
        "NO INTERNET -> SAVING SQLITE");

    // await localService.saveRegistration(
    //   model,
    // );
    await localService.saveRegistration(

      VehicleRegistrationModel(

        regID: model.regID,

        locationID: model.locationID,

        vehicleNo: model.vehicleNo,

        mobileNo: model.mobileNo,

        tagSerialNo: model.tagSerialNo,

        documentID1: model.documentID1,

        documentID2: model.documentID2,

        documentID3: model.documentID3,

        requestMode: model.requestMode,

        transactionAmt: model.transactionAmt,

        transactionID: model.transactionID,

        transactionDate: model.transactionDate,

        latitude: model.latitude,

        longitude: model.longitude,

        status: model.status,

        entryBy: model.entryBy,

        flag: model.flag,

        syncStatus: "P",

        outMsg: model.outMsg,
      ),
    );

    return "Saved Offline Successfully";
  }
}

