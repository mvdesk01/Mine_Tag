
import 'dart:io';

import 'package:fluttertoast/fluttertoast.dart';
import 'package:mine_tags/features/vehicle_registration/data/models/payment_model.dart';
import 'package:mine_tags/core/utils/log_file_manager.dart';
import '../../../../core/network/network_helper.dart';
import '../services/payment_service.dart';

class PaymentRepository {
  final PaymentService apiService = PaymentService();

  Future<BillDeskResponse?> createOrder( String vehicleNo,  String mobileNo,) async {

    bool hasInternet = await NetworkHelper.hasInternet();
    if (hasInternet) {
      try{
        final response = await apiService.createOrder( vehicleNo,  mobileNo,);

        if(response != null){
          BillDeskResponse billDeskResponse = response;
          return billDeskResponse;
        }
        return null;
      } on SocketException {
        Fluttertoast.showToast(msg: "Check Internet Connection");
      } catch (e) {
        print("Error in create order: $e");
        LogFileManager.writeLog("Error in create order: $e");
        Fluttertoast.showToast(msg: "Error: Try Again");
      }
    } else {
      Fluttertoast.showToast(msg: "No Internet Connection");
    }
    return null;
  }
}