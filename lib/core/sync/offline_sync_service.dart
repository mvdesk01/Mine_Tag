import 'package:mine_tags/features/vehicle_registration/data/datasources/registration_local_datasource.dart';
import 'package:mine_tags/features/vehicle_registration/data/services/registration_service.dart';
import 'package:mine_tags/core/services/sms_service.dart';

import '../network/network_helper.dart';

class OfflineSyncService {

  static Future<void> syncPendingData()
  async {

    print(
        "SYNC SERVICE STARTED");

    bool hasInternet = await NetworkHelper.hasInternet();

    print(
        "HAS INTERNET : $hasInternet");

    if (!hasInternet) {

      print(
          "NO INTERNET FOR SYNC");

      return;
    }

    final localService =
    VehicleRegistrationLocalService();

    final apiService =
    VehicleRegistrationApiService();

    final pendingList =
    await localService
        .getPendingRegistrations();

    print(
        "TOTAL PENDING : "
            "${pendingList.length}");

    for (var item in pendingList) {

      try {

        print(
            "SYNCING REG ID : "
                "${item.regID}");
        print("SYNCING ITEM : ${item.localId}");
        print("SYNC API CALLED1");
        final response =
        await apiService.registerVehicle(
          model: item,
        );

        if (response != null) {
          print("API RESPONSE : ${response?.outMsg}");

          print("SYNC SUCCESS");
          if (item.transactionID == "CASH") {

            // await SmsService.sendConfirmationSMS(
            //   mobileNo: item.mobileNo,
            //   vehicleNo: item.vehicleNo,
            // );
            // await WhatsAppService.sendWhatsAppMessage(
            //   mobileNo: item.mobileNo,
            //   vehicleNo: item.vehicleNo,
            // );
          }

          await localService.markAsSynced(
            //item.regID,
            item.localId!,
          );

        } else {

          print(
              "SYNC FAILED RESPONSE NULL");
        }

      }
      catch (e) {

        print(
            "SYNC FAILED : $e");

        await localService.markAsFailed(
          item.localId!,
        );

        continue;
      }



      // catch (e) {
      //
      //   print("SYNC FAILED : $e");
      // }
    }

    print(
        "SYNC SERVICE COMPLETED");
  }
}